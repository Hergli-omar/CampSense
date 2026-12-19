import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/cs_card.dart';
import 'circular_photo_cropper_dialog.dart';
import 'user_avatar.dart';

/// Optional profile photo picker used during registration and profile editing.
/// Supports selecting from gallery or camera, and removing the selected photo.
class ProfilePhotoPicker extends StatelessWidget {
  final String initials;
  final String? photoPath;
  final ValueChanged<String?> onPhotoChanged;

  const ProfilePhotoPicker({
    super.key,
    required this.initials,
    required this.photoPath,
    required this.onPhotoChanged,
  });

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 90,
    );
    if (picked == null || !context.mounted) return;

    final croppedPath = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CircularPhotoCropperDialog(sourcePath: picked.path),
    );

    if (croppedPath != null) {
      onPhotoChanged(croppedPath);
    }
  }

  void _showSourceSheet(BuildContext context) {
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
                _pickImage(context, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text(AppStrings.photoSourceCamera),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _pickImage(context, ImageSource.camera);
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
    final hasPhoto = photoPath != null && photoPath!.trim().isNotEmpty;

    return CsCard(
      child: Row(
        children: [
          UserAvatar(
            initials: initials,
            photoPath: photoPath,
            radius: 30,
            fontSize: 20,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.profilePhotoSection,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => _showSourceSheet(context),
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            isDark ? AppColors.darkTile : AppColors.lightTile,
                        foregroundColor: isDark
                            ? AppColors.darkPrimary
                            : AppColors.lightPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                      label: Text(
                        hasPhoto
                            ? AppStrings.changePhotoButton
                            : AppStrings.choosePhotoButton,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (hasPhoto)
                      TextButton(
                        onPressed: () => onPhotoChanged(null),
                        style: TextButton.styleFrom(
                          foregroundColor: isDark
                              ? AppColors.darkDanger
                              : AppColors.lightDanger,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          AppStrings.removePhotoButton,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
