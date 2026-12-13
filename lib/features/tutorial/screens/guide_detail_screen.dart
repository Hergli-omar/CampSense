import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_chip.dart';
import '../../../core/widgets/cs_confirm_dialog.dart';
import '../../../core/widgets/cs_icon_tile.dart';
import '../../user/user_api.dart';
import '../models/guide.dart';
import '../models/guide_options.dart';
import '../providers/tutorial_provider.dart';
import '../services/tutorial_permissions.dart';
import '../tutorial_routes.dart';
import '../tutorial_strings.dart';

/// Écran de détail d'un guide (lecture seule pour cette phase).
///
/// Reçoit l'identifiant du guide par les arguments de route et affiche son
/// titre, ses métadonnées, ses étapes ordonnées, et les actions selon les
/// droits de l'utilisateur connecté.
class GuideDetailScreen extends StatefulWidget {
  final int guideId;

  const GuideDetailScreen({super.key, required this.guideId});

  @override
  State<GuideDetailScreen> createState() => _GuideDetailScreenState();
}

class _GuideDetailScreenState extends State<GuideDetailScreen> {
  late Future<Guide?> _guideFuture;

  @override
  void initState() {
    super.initState();
    _reloadGuide();
  }

  void _reloadGuide() {
    setState(() {
      _guideFuture = context.read<TutorialProvider>().getGuide(widget.guideId);
    });
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(CommonStrings.featureComingSoon),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openEditForm(Guide guide) async {
    final updated = await Navigator.of(context).pushNamed(
      TutorialRoutes.form,
      arguments: guide,
    );
    if (updated == true && mounted) {
      _reloadGuide();
    }
  }

  Future<void> _confirmDelete(Guide guide, int? currentUserId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => CsConfirmDialog(
        icon: Icons.delete_rounded,
        tileVariant: CsTileVariant.danger,
        title: TutorialStrings.deleteConfirmTitle,
        message: TutorialStrings.deleteConfirmMessage(guide.title, guide.stepCount),
        confirmLabel: TutorialStrings.deleteConfirmButton,
        cancelLabel: CommonStrings.cancel,
        isDanger: true,
        onConfirm: () => Navigator.of(context).pop(true),
      ),
    );

    if (confirmed == true && mounted) {
      final success = await context
          .read<TutorialProvider>()
          .deleteGuide(currentUserId: currentUserId, guideId: guide.id!);
      if (success && mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(TutorialStrings.snackbarGuideDeleted),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.currentUserId;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FutureBuilder<Guide?>(
      future: _guideFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _scaffold(
            context,
            title: TutorialStrings.guideNotFound,
            body: const Center(child: CircularProgressIndicator()),
            isDark: isDark,
          );
        }

        if (snapshot.hasError || snapshot.data == null) {
          return _scaffold(
            context,
            title: TutorialStrings.guideNotFound,
            body: Center(
              child: Text(
                TutorialStrings.guideNotFound,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ),
            isDark: isDark,
          );
        }

        final guide = snapshot.data!;
        final canModify =
            TutorialPermissions.canModify(guide, currentUserId);

        return _scaffold(
          context,
          title: guide.title,
          body: _buildBody(context, guide, canModify, currentUserId, isDark),
          isDark: isDark,
        );
      },
    );
  }

  Scaffold _scaffold(BuildContext context,
      {required String title, required Widget body, required bool isDark}) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkTitle : AppColors.lightTitle,
          ),
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor:
            isDark ? AppColors.darkBackground : AppColors.lightBackground,
      ),
      body: SafeArea(child: body),
    );
  }

  Widget _buildBody(BuildContext context, Guide guide, bool canModify,
      int? currentUserId, bool isDark) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      children: [
        // Métadonnées : difficulté, durée, nombre d'étapes
        Row(
          children: [
            Expanded(
              child: CsChip(
                label: TutorialStrings.difficultyLabel(guide.difficulty),
                isSelected: false,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CsChip(
                label: TutorialStrings.durationMinutes(
                    guide.durationMinutes),
                isSelected: false,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CsChip(
                label: TutorialStrings.stepsCount(guide.stepCount),
                isSelected: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Auteur et catégorie
        Text(
          TutorialStrings.authorLine(guide.authorName),
          style: GoogleFonts.inter(
            fontSize: 14,
            fontStyle: FontStyle.italic,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          TutorialStrings.categoryLabel(guide.category),
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 24),
        // Étapes ordonnées par position
        ..._buildStepsWidgets(guide, isDark),
        const SizedBox(height: 24),
        // Niveau à bulle
        if (guide.linkedTool == GuideTool.bubbleLevel) ...[
          CsButtonPrimary(
            label: TutorialStrings.buttonVerifyBubbleLevel,
            onPressed: _showComingSoon,
          ),
          const SizedBox(height: 16),
        ],
        // Modification / suppression (propriétaire uniquement, jamais officiel)
        if (canModify) ...[
          CsButtonSecondary(
            label: CommonStrings.edit,
            onPressed: () => _openEditForm(guide),
          ),
          const SizedBox(height: 10),
          CsButtonSecondary(
            label: CommonStrings.delete,
            isDanger: true,
            onPressed: () => _confirmDelete(guide, currentUserId),
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }

  List<Widget> _buildStepsWidgets(Guide guide, bool isDark) {
    return guide.steps.asMap().entries.map((entry) {
      final index = entry.key;
      final step = entry.value;
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: CsCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkTile
                      : AppColors.lightTile,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkPrimaryText
                        : AppColors.lightPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      step.content,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }
}
