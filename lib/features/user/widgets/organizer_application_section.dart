import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_dropdown.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../models/organizer_application.dart';

/// Additional registration section shown when the user selects 'Organisateur'.
/// Collects organizer type, structure name, experience years, presentation,
/// photo/PDF proof, optional social link, and safety charter commitment.
class OrganizerApplicationSection extends StatelessWidget {
  final String organizerType;
  final ValueChanged<String> onOrganizerTypeChanged;
  final TextEditingController organizationNameController;
  final TextEditingController yearsExperienceController;
  final TextEditingController presentationController;
  final TextEditingController socialLinkController;
  final String? proofPath;
  final ValueChanged<String?> onProofChanged;
  final bool proofError;
  final bool acceptedSafetyCharter;
  final ValueChanged<bool> onSafetyCharterChanged;
  final bool safetyCharterError;

  const OrganizerApplicationSection({
    super.key,
    required this.organizerType,
    required this.onOrganizerTypeChanged,
    required this.organizationNameController,
    required this.yearsExperienceController,
    required this.presentationController,
    required this.socialLinkController,
    required this.proofPath,
    required this.onProofChanged,
    required this.proofError,
    required this.acceptedSafetyCharter,
    required this.onSafetyCharterChanged,
    required this.safetyCharterError,
  });

  Future<void> _pickPhoto(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (picked != null) {
      onProofChanged(picked.path);
    }
  }

  Future<void> _pickPdf() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    final path = result.isNotEmpty ? result.first.path : null;
    if (path != null) {
      onProofChanged(path);
    }
  }

  void _showPhotoSourceSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(AppStrings.photoSourceGallery),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _pickPhoto(context, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text(AppStrings.photoSourceCamera),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _pickPhoto(context, ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final danger = isDark ? AppColors.darkDanger : AppColors.lightDanger;
    final showStructureName = organizerType != OrganizerTypes.individual;
    final hasProof = proofPath != null && proofPath!.trim().isNotEmpty;
    final proofFileName = hasProof
        ? proofPath!.split(Platform.pathSeparator).last.split('/').last
        : '';
    final isPdf = proofFileName.toLowerCase().endsWith('.pdf');

    return CsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.orgSectionTitle,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkTitle : AppColors.lightTitle,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkTile : AppColors.lightTile,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppStrings.orgSectionSubtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 1. Organizer type
          CsDropdown<String>(
            labelText: AppStrings.orgTypeLabel,
            value: organizerType,
            prefixIcon: const Icon(Icons.badge_outlined, size: 20),
            items: const [
              DropdownMenuItem(
                value: OrganizerTypes.individual,
                child: Text(AppStrings.orgTypeIndividual),
              ),
              DropdownMenuItem(
                value: OrganizerTypes.association,
                child: Text(AppStrings.orgTypeAssociation),
              ),
              DropdownMenuItem(
                value: OrganizerTypes.club,
                child: Text(AppStrings.orgTypeClub),
              ),
              DropdownMenuItem(
                value: OrganizerTypes.agency,
                child: Text(AppStrings.orgTypeAgency),
              ),
            ],
            onChanged: (val) {
              if (val != null) onOrganizerTypeChanged(val);
            },
          ),

          // 2. Structure name (required except for 'individual')
          if (showStructureName) ...[
            const SizedBox(height: 16),
            CsTextField(
              controller: organizationNameController,
              labelText: AppStrings.orgStructureNameLabel,
              hintText: AppStrings.orgStructureNameHint,
              prefixIcon: const Icon(Icons.apartment_outlined, size: 20),
              validator: Validators.validateLocationField,
            ),
          ],
          const SizedBox(height: 16),

          // 3. Years of camping experience
          CsTextField(
            controller: yearsExperienceController,
            labelText: AppStrings.orgYearsExpLabel,
            hintText: AppStrings.orgYearsExpHint,
            keyboardType: TextInputType.number,
            prefixIcon: const Icon(Icons.timeline_rounded, size: 20),
            validator: Validators.validateYearsExperience,
          ),
          const SizedBox(height: 16),

          // 4. Presentation
          CsTextField(
            controller: presentationController,
            labelText: AppStrings.orgPresentationLabel,
            hintText: AppStrings.orgPresentationHint,
            maxLines: 3,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            validator: Validators.validatePresentation,
          ),
          const SizedBox(height: 16),

          // 5. Proof (Photo or PDF)
          Text(
            AppStrings.orgProofLabel,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.orgProofHint,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => _showPhotoSourceSheet(context),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      isDark ? AppColors.darkTile : AppColors.lightTile,
                  foregroundColor: primary,
                ),
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: const Text(AppStrings.orgProofPickPhoto),
              ),
              FilledButton.tonalIcon(
                onPressed: _pickPdf,
                style: FilledButton.styleFrom(
                  backgroundColor:
                      isDark ? AppColors.darkTile : AppColors.lightTile,
                  foregroundColor: primary,
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text(AppStrings.orgProofPickPdf),
              ),
            ],
          ),
          if (hasProof) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkTile : AppColors.lightTile,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: primary.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isPdf ? Icons.picture_as_pdf_rounded : Icons.image_rounded,
                    color: primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      proofFileName,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, size: 18, color: danger),
                    onPressed: () => onProofChanged(null),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ],
          if (proofError) ...[
            const SizedBox(height: 6),
            Text(
              AppStrings.orgProofRequiredError,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: danger,
              ),
            ),
          ],
          const SizedBox(height: 16),

          // 6. Optional Facebook / Instagram link
          CsTextField(
            controller: socialLinkController,
            labelText: AppStrings.orgSocialLinkLabel,
            hintText: AppStrings.orgSocialLinkHint,
            keyboardType: TextInputType.url,
            prefixIcon: const Icon(Icons.link_rounded, size: 20),
            validator: Validators.validateSocialLink,
          ),
          const SizedBox(height: 14),

          // 7. Safety & Nature Charter Checkbox
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: acceptedSafetyCharter,
                activeColor: primary,
                onChanged: (val) => onSafetyCharterChanged(val ?? false),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => onSafetyCharterChanged(!acceptedSafetyCharter),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      AppStrings.orgSafetyCharterLabel,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (safetyCharterError) ...[
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 2),
              child: Text(
                AppStrings.orgSafetyCharterError,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: danger,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
