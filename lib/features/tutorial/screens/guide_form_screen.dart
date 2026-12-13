import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/strings.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_chip.dart';
import '../../../core/widgets/cs_confirm_dialog.dart';
import '../../../core/widgets/cs_dropdown.dart';
import '../../../core/widgets/cs_screen_header.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../../user/user_api.dart';
import '../models/guide.dart';
import '../models/guide_options.dart';
import '../models/guide_step.dart';
import '../providers/tutorial_provider.dart';
import '../services/guide_validators.dart';
import '../tutorial_strings.dart';

/// Petit brouillon privé pour les contrôleurs d'une étape.
class _StepDraft {
  final TextEditingController titleController;
  final TextEditingController contentController;
  final FocusNode titleFocus;
  final FocusNode contentFocus;

  _StepDraft({required String title, required String content})
      : titleController = TextEditingController(text: title),
        contentController = TextEditingController(text: content),
        titleFocus = FocusNode(),
        contentFocus = FocusNode();

  void dispose() {
    titleController.dispose();
    contentController.dispose();
    titleFocus.dispose();
    contentFocus.dispose();
  }
}

/// Écran de création et d'édition d'un guide (formulaire).
///
/// [guide] est null en mode création, sinon préremplit le formulaire en mode
/// édition.
class GuideFormScreen extends StatefulWidget {
  final Guide? guide;

  const GuideFormScreen({super.key, this.guide});

  @override
  State<GuideFormScreen> createState() => _GuideFormScreenState();
}

class _GuideFormScreenState extends State<GuideFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _durationController = TextEditingController();
  String? _category;
  String? _difficulty;
  String? _linkedTool; // null ou GuideTool.bubbleLevel
  final List<_StepDraft> _steps = [];
  bool _isSaving = false;
  bool _dirty = false;
  int? _currentUserId; // Lu dans build(), jamais dans un callback
  String _currentUserFullName = ''; // Lu dans build(), jamais dans un callback

  bool get isEditMode => widget.guide != null;

  @override
  void initState() {
    super.initState();

    if (isEditMode) {
      final guide = widget.guide!;
      _titleController.text = guide.title;
      _category = guide.category;
      _difficulty = guide.difficulty;
      _durationController.text = guide.durationMinutes.toString();
      _linkedTool = guide.linkedTool;
      for (final step in guide.steps) {
        _steps.add(_StepDraft(title: step.title, content: step.content));
      }
    } else {
      _steps.add(_StepDraft(title: '', content: ''));
      _category = GuideCategory.installation;
      _difficulty = GuideDifficulty.beginner;
    }

    // Suivi des modifications non sauvegardées
    _titleController.addListener(() => setState(() => _dirty = true));
    _durationController.addListener(() => setState(() => _dirty = true));
    for (final step in _steps) {
      step.titleController.addListener(() => setState(() => _dirty = true));
      step.contentController.addListener(() => setState(() => _dirty = true));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    for (final step in _steps) {
      step.dispose();
    }
    super.dispose();
  }

  void _addStep() {
    setState(() {
      _steps.add(_StepDraft(title: '', content: ''));
      _dirty = true;
    });
  }

  void _removeStep(int index) {
    if (_steps.length <= 1) return;
    setState(() {
      _steps.removeAt(index);
      _dirty = true;
    });
  }

  Future<void> _onCancel() async {
    if (!_dirty) {
      Navigator.of(context).pop();
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => CsConfirmDialog(
        icon: Icons.close_rounded,
        title: TutorialStrings.formCancelEditButton.isNotEmpty
            ? TutorialStrings.formCancelEditButton
            : CommonStrings.cancel,
        message: TutorialStrings.formCancelConfirmMessage,
        confirmLabel: CommonStrings.confirm,
        cancelLabel: CommonStrings.cancel,
        onConfirm: () => Navigator.of(context).pop(true),
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    // Valider chaque étape
    for (int i = 0; i < _steps.length; i++) {
      final step = _steps[i];
      final titleError = GuideValidators.stepTitle(step.titleController.text);
      final contentError = GuideValidators.stepContent(step.contentController.text);
      if (titleError != null || contentError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              titleError ?? contentError!,
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
            duration: const Duration(seconds: 3),
          ),
        );
        return;
      }
    }

    final stepsError = GuideValidators.stepsList(
      _steps.map((s) => GuideStep(
            position: 0,
            title: s.titleController.text.trim(),
            content: s.contentController.text.trim(),
          ))
          .toList(),
    );
    if (stepsError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            stepsError,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final provider = context.read<TutorialProvider>();

    final steps = _steps
        .map((s) => GuideStep(
              position: 0,
              title: s.titleController.text.trim(),
              content: s.contentController.text.trim(),
            ))
        .toList();

    bool success;
    if (isEditMode) {
      final existing = widget.guide!;
      success = await provider.updateGuide(
        currentUserId: _currentUserId,
        guide: existing.copyWith(
          title: _titleController.text.trim(),
          category: _category!,
          difficulty: _difficulty!,
          durationMinutes: int.parse(_durationController.text.trim()),
          linkedTool: _linkedTool,
          steps: steps,
        ),
      );
    } else {
      final created = await provider.createGuide(
        currentUserId: _currentUserId,
        authorName: _currentUserFullName,
        title: _titleController.text.trim(),
        category: _category!,
        difficulty: _difficulty!,
        durationMinutes: int.parse(_durationController.text.trim()),
        linkedTool: _linkedTool,
        steps: steps,
      );
      success = created != null;
    }

    setState(() => _isSaving = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditMode
                ? TutorialStrings.snackbarGuideSaved
                : TutorialStrings.snackbarGuidePublished,
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      Navigator.of(context).pop(true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? CommonStrings.errorGeneric),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = context.currentUser;
    // Lu ici, dans build() — jamais dans un callback
    _currentUserId = currentUser?.id;
    _currentUserFullName = currentUser?.fullName ?? '';
    final firstName = currentUser?.fullName.split(' ').first ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          _onCancel();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: const BackButton(),
          title: Text(
            isEditMode
                ? TutorialStrings.formTitleEdit
                : TutorialStrings.formTitleCreate,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor:
              isDark ? Theme.of(context).scaffoldBackgroundColor : null,
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CsScreenHeader(
                  overtitle: TutorialStrings.tutorialHomeOvertitle,
                  title: isEditMode
                      ? TutorialStrings.formTitleEdit
                      : TutorialStrings.formTitleCreate,
                  showBrand: false,
                  trailing: CsChip(
                    label: TutorialStrings.myGuideChip(firstName),
                    isSelected: false,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Titre du guide
                        CsTextField(
                          controller: _titleController,
                          label: TutorialStrings.formTitleLabel,
                          hint: TutorialStrings.formTitleHint,
                          prefixIcon: Icons.title_rounded,
                          validator: (value) =>
                              GuideValidators.title(value),
                          onChanged: (_) => setState(() => _dirty = true),
                        ),
                        const SizedBox(height: 16),

                        // Catégorie et difficulté (côte à côte)
                        Row(
                          children: [
                            Expanded(
                              child: CsDropdown<String>(
                                label: TutorialStrings.formCategoryLabel,
                                value: _category,
                                items: GuideCategory.values
                                    .map((c) => DropdownMenuItem<String>(
                                          value: c,
                                          child: Text(
                                            TutorialStrings
                                                .categoryLabel(c),
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  setState(() {
                                    _category = v;
                                    _dirty = true;
                                  });
                                },
                                validator: (v) => v == null
                                    ? TutorialStrings.errorRequired
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CsDropdown<String>(
                                label: TutorialStrings.formDifficultyLabel,
                                value: _difficulty,
                                items: GuideDifficulty.values
                                    .map((d) => DropdownMenuItem<String>(
                                          value: d,
                                          child: Text(
                                            TutorialStrings
                                                .difficultyLabel(d),
                                          ),
                                        ))
                                    .toList(),
                                onChanged: (v) {
                                  setState(() {
                                    _difficulty = v;
                                    _dirty = true;
                                  });
                                },
                                validator: (v) => v == null
                                    ? TutorialStrings.errorRequired
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Durée
                        CsTextField(
                          controller: _durationController,
                          label: TutorialStrings.formDurationLabel,
                          hint: TutorialStrings.formDurationHint,
                          prefixIcon: Icons.schedule_rounded,
                          keyboardType: TextInputType.number,
                          validator: (value) =>
                              GuideValidators.durationMinutes(value),
                          onChanged: (_) => setState(() => _dirty = true),
                        ),
                        const SizedBox(height: 16),

                        // Outil intégré
                        CsDropdown<String?>(
                          label: TutorialStrings.formToolLabel,
                          value: _linkedTool,
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text(TutorialStrings.formToolNone),
                            ),
                            const DropdownMenuItem<String?>(
                              value: GuideTool.bubbleLevel,
                              child: Text(TutorialStrings.toolBubbleLevel),
                            ),
                          ],
                          onChanged: (v) {
                            setState(() {
                              _linkedTool = v;
                              _dirty = true;
                            });
                          },
                        ),
                        const SizedBox(height: 24),

                        // Section étapes
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Expanded(
                              child: Text(
                                TutorialStrings.formStepsSection,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text(TutorialStrings.formAddStep),
                              onPressed: _addStep,
                              style: TextButton.styleFrom(
                                foregroundColor: context.colors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ..._steps.asMap().entries.map((entry) {
                          final index = entry.key;
                          final step = entry.value;
                          return Padding(
                            padding:
                                const EdgeInsets.only(bottom: 12),
                            child: CsCard(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF243A30)
                                              : const Color(0xFFE5ECE1),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          '${index + 1}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: CsTextField(
                                          controller:
                                              step.titleController,
                                          focusNode: step.titleFocus,
                                          label:
                                              TutorialStrings
                                                  .formStepTitleLabel,
                                          hint: TutorialStrings
                                              .formStepTitleHint,
                                          validator: (value) =>
                                              GuideValidators.stepTitle(
                                                  value),
                                          onChanged: (_) =>
                                              setState(() => _dirty = true),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if (_steps.length > 1)
                                        TextButton(
                                          onPressed: () =>
                                              _removeStep(index),
                                          style: TextButton.styleFrom(
                                            foregroundColor:
                                                context.colors.danger,
                                            padding: EdgeInsets.zero,
                                            tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                          ),
                                          child: const Text(
                                              TutorialStrings.formRemoveStep),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  CsTextField(
                                    controller: step.contentController,
                                    focusNode: step.contentFocus,
                                    label: TutorialStrings
                                        .formStepContentLabel,
                                    hint: TutorialStrings
                                        .formStepContentHint,
                                    maxLines: 3,
                                    validator: (value) =>
                                        GuideValidators.stepContent(value),
                                    onChanged: (_) =>
                                        setState(() => _dirty = true),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                // Boutons d'action en bas
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CsButtonPrimary(
                        label: isEditMode
                            ? TutorialStrings.formSaveButton
                            : TutorialStrings.formPublishButton,
                        onPressed: _isSaving ? null : _onSave,
                        isLoading: _isSaving,
                      ),
                      const SizedBox(height: 10),
                      CsButtonSecondary(
                        label: isEditMode
                            ? TutorialStrings.formCancelEditButton
                            : TutorialStrings.formCancelCreateButton,
                        onPressed: _isSaving ? null : _onCancel,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
