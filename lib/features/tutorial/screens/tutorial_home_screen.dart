import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_chip.dart';
import '../../../core/widgets/cs_icon_tile.dart';
import '../../../core/widgets/cs_screen_header.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../../user/user_api.dart';
import '../models/guide.dart';
import '../models/guide_options.dart';
import '../providers/tutorial_provider.dart';
import '../tutorial_routes.dart';
import '../tutorial_strings.dart';

/// Écran racine de l'onglet "Guides" (module Tutorial).
///
/// Affiche la liste des guides avec recherche (debounce 300 ms), filtres par
/// catégorie et "Mes guides", une fiche vedette, puis les autres guides sous
/// forme de tuiles ouvrant le détail.
class TutorialHomeScreen extends StatefulWidget {
  const TutorialHomeScreen({super.key});

  @override
  State<TutorialHomeScreen> createState() => _TutorialHomeScreenState();
}

class _TutorialHomeScreenState extends State<TutorialHomeScreen> {
  final _searchController = TextEditingController();
  Timer? _debounceTimer;
  int? _lastLoadedUserId;
  int? _currentUserId; // Lu dans build(), jamais dans un callback
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  /// Charge les guides pour l'utilisateur connecté.
  ///
  /// Utilise [_currentUserId] (lu dans build) plutôt que
  /// context.currentUserId, qui ne fonctionne que dans build().
  Future<void> _load() async {
    if (!mounted) return;
    final userId = _currentUserId;
    _lastLoadedUserId = userId;
    _hasLoaded = true;
    await context.read<TutorialProvider>().loadGuides(currentUserId: userId);
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        context.read<TutorialProvider>().setSearchQuery(query);
      }
    });
  }

  void _openDetail(int? guideId) {
    if (guideId == null) return;
    Navigator.of(context).pushNamed(TutorialRoutes.detail, arguments: guideId);
  }

  Future<void> _openCreateForm() async {
    final created = await Navigator.of(context).pushNamed(TutorialRoutes.form);
    if (created == true && mounted) {
      _load();
    }
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(CommonStrings.featureComingSoon),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TutorialProvider>();
    _currentUserId = context.currentUserId; // Lu ici, dans build()
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Recharge quand l'utilisateur connecté change (connexion / déconnexion).
    if (_currentUserId != _lastLoadedUserId && _hasLoaded) {
      _lastLoadedUserId = _currentUserId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<TutorialProvider>()
              .loadGuides(currentUserId: _currentUserId);
        }
      });
    }

    final guides = provider.guides;
    final isLoading = provider.isLoading;
    final error = provider.errorMessage;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CsScreenHeader(
              overtitle: TutorialStrings.tutorialHomeOvertitle,
              title: TutorialStrings.tutorialHomeTitle,
              showBrand: false,
            ),
            const SizedBox(height: 20),
            // Champ de recherche
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: CsTextField(
                controller: _searchController,
                hint: TutorialStrings.searchHint,
                prefixIcon: Icons.search_rounded,
                onChanged: _onSearchChanged,
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          provider.setSearchQuery('');
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            // Filtres : catégories + "Mes guides"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final category in GuideCategory.values)
                      ...[
                        CsChip(
                          label: TutorialStrings.categoryLabel(category),
                          isSelected: provider.selectedCategory == category,
                          onTap: () {
                            provider.toggleCategory(category);
                          },
                        ),
                        const SizedBox(width: 8),
                      ],
                    CsChip(
                      label: TutorialStrings.mineOnlyLabel,
                      isSelected: provider.mineOnly,
                      onTap: () {
                        provider.setMineOnly(!provider.mineOnly);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Contenu défilable
            Expanded(
              child: _buildContent(context, guides, isLoading, error, isDark),
            ),
            const SizedBox(height: 16),
            // Boutons d'actions à venir
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  CsButtonPrimary(
                    label: TutorialStrings.buttonOpenBubbleLevel,
                    onPressed: _showComingSoon,
                  ),
                  const SizedBox(height: 10),
                  CsButtonSecondary(
                    label: TutorialStrings.buttonCreateGuide,
                    onPressed: _openCreateForm,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context,
      List<Guide> guides, bool isLoading, String? error, bool isDark) {
    if (isLoading && guides.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              error,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            CsButtonSecondary(
              label: CommonStrings.retry,
              onPressed: _load,
            ),
          ],
        ),
      );
    }

    if (guides.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CsIconTile(
              icon: Icons.menu_book_rounded,
              size: 64,
              iconSize: 32,
            ),
            const SizedBox(height: 16),
            Text(
              TutorialStrings.emptyState,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final first = guides.first;
    final others = guides.skip(1).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        // Fiche vedette : premier guide de la liste
        _buildFeaturedCard(first, isDark),
        const SizedBox(height: 24),
        // Section des autres guides
        if (others.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              TutorialStrings.sectionLearn,
              style: context.text.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: context.colors.title,
              ),
            ),
          ),
          ...others.map((guide) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildGuideTile(guide, isDark),
              )),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildFeaturedCard(Guide guide, bool isDark) {
    return CsCard(
      onTap: () => _openDetail(guide.id),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  guide.title,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTitle : AppColors.lightTitle,
                  ),
                ),
              ),
              if (guide.linkedTool == GuideTool.bubbleLevel)
                const CsChip(
                  label: TutorialStrings.tagBubbleLevel,
                  isSelected: false,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
              '${TutorialStrings.stepsCount(guide.stepCount)} · '
              '${TutorialStrings.durationMinutes(guide.durationMinutes)} · '
              '${TutorialStrings.difficultyLabel(guide.difficulty)}',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuideTile(Guide guide, bool isDark) {
    return CsCard(
      onTap: () => _openDetail(guide.id),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          const CsIconTile(
            icon: Icons.menu_book_rounded,
            size: 44,
            iconSize: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  guide.title,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${TutorialStrings.stepsCount(guide.stepCount)} · '
                  '${TutorialStrings.durationMinutes(guide.durationMinutes)} · '
                  '${TutorialStrings.difficultyLabel(guide.difficulty)}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            size: 20,
          ),
        ],
      ),
    );
  }
}
