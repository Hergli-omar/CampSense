import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/theme_x.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import 'circular_photo_cropper_dialog.dart';
import 'user_avatar.dart';

/// Shared Facebook-style cover photo banner with overlapping circular avatar,
/// camera action buttons (view / camera / gallery / delete), and optional
/// overlay navigation actions on the top corners.
class ProfileCoverHeader extends StatelessWidget {
  final User user;
  final Widget? topLeftAction;
  final List<Widget> topRightActions;
  final double coverHeight;
  final double avatarRadius;

  const ProfileCoverHeader({
    super.key,
    required this.user,
    this.topLeftAction,
    this.topRightActions = const [],
    this.coverHeight = 176,
    this.avatarRadius = 52,
  });

  bool _fileExists(String? path) {
    if (path == null || path.trim().isEmpty) return false;
    return File(path).existsSync();
  }

  Future<void> _showCoverOptionsSheet(BuildContext context) async {
    final hasCover = _fileExists(user.coverPhotoPath);
    final dangerColor = Theme.of(context).colorScheme.error;

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasCover)
              ListTile(
                leading: const Icon(Icons.visibility_outlined),
                title: const Text(AppStrings.viewPhotoOption),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _openFullScreenPhoto(context, user.coverPhotoPath!);
                },
              ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text(AppStrings.photoSourceCamera),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _pickAndUpdateCoverPhoto(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(AppStrings.chooseFromGalleryOption),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _pickAndUpdateCoverPhoto(context, ImageSource.gallery);
              },
            ),
            if (hasCover)
              ListTile(
                leading: Icon(Icons.delete_outline_rounded, color: dangerColor),
                title: Text(
                  AppStrings.deleteCoverPhotoOption,
                  style: TextStyle(color: dangerColor),
                ),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _saveCoverPhoto(context, clear: true);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPhotoOptionsSheet(BuildContext context) async {
    final hasPhoto = _fileExists(user.profilePhotoPath);
    final dangerColor = Theme.of(context).colorScheme.error;

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasPhoto)
              ListTile(
                leading: const Icon(Icons.visibility_outlined),
                title: const Text(AppStrings.viewPhotoOption),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _openFullScreenPhoto(context, user.profilePhotoPath!);
                },
              ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text(AppStrings.photoSourceCamera),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _pickAndUpdateProfilePhoto(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(AppStrings.chooseFromGalleryOption),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _pickAndUpdateProfilePhoto(context, ImageSource.gallery);
              },
            ),
            if (hasPhoto)
              ListTile(
                leading: Icon(Icons.delete_outline_rounded, color: dangerColor),
                title: Text(
                  AppStrings.deletePhotoOption,
                  style: TextStyle(color: dangerColor),
                ),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _saveProfilePhoto(context, clear: true);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _openFullScreenPhoto(BuildContext context, String path) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (viewerCtx) {
          final colors = viewerCtx.colors;
          return Scaffold(
            backgroundColor: colors.background,
            appBar: AppBar(
              backgroundColor: colors.background,
              foregroundColor: colors.title,
              elevation: 0,
              leading: IconButton(
                tooltip: CommonStrings.close,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(viewerCtx).pop(),
              ),
            ),
            body: Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 5.0,
                child: Image.file(
                  File(path),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickAndUpdateProfilePhoto(
    BuildContext context,
    ImageSource source,
  ) async {
    try {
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
      if (croppedPath == null || !context.mounted) return;

      await _saveProfilePhoto(context, photoPath: croppedPath);
    } catch (_) {
      if (context.mounted) {
        _showError(context);
      }
    }
  }

  Future<void> _saveProfilePhoto(
    BuildContext context, {
    String? photoPath,
    bool clear = false,
  }) async {
    try {
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();

      final updated = await userProvider.updateProfile(
        currentUser: user,
        fullName: user.fullName,
        email: user.email,
        role: user.role,
        experienceLevel: user.experienceLevel,
        profilePhotoPath: photoPath,
        clearProfilePhoto: clear,
      );
      authProvider.refreshCurrentUser(updated);
    } catch (_) {
      if (context.mounted) {
        _showError(context);
      }
    }
  }

  Future<void> _pickAndUpdateCoverPhoto(
    BuildContext context,
    ImageSource source,
  ) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 900,
        imageQuality: 90,
      );
      if (picked == null || !context.mounted) return;

      await _saveCoverPhoto(context, coverPath: picked.path);
    } catch (_) {
      if (context.mounted) {
        _showError(context);
      }
    }
  }

  Future<void> _saveCoverPhoto(
    BuildContext context, {
    String? coverPath,
    bool clear = false,
  }) async {
    try {
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();

      final updated = await userProvider.updateProfile(
        currentUser: user,
        fullName: user.fullName,
        email: user.email,
        role: user.role,
        experienceLevel: user.experienceLevel,
        coverPhotoPath: coverPath,
        clearCoverPhoto: clear,
      );
      authProvider.refreshCurrentUser(updated);
    } catch (_) {
      if (context.mounted) {
        _showError(context);
      }
    }
  }

  void _showError(BuildContext context) {
    final colors = context.colors;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(CommonStrings.errorGeneric),
        backgroundColor: colors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasCover = _fileExists(user.coverPhotoPath);
    final avatarOverlap = avatarRadius + 4;

    return SizedBox(
      height: coverHeight + avatarOverlap,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // Edge-to-edge Cover Banner
          GestureDetector(
            onTap: () => _showCoverOptionsSheet(context),
            child: SizedBox(
              height: coverHeight,
              width: double.infinity,
              child: hasCover
                  ? Image.file(
                      File(user.coverPhotoPath!),
                      fit: BoxFit.cover,
                    )
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colors.primary.withValues(alpha: 0.35),
                            colors.tile,
                          ],
                        ),
                      ),
                    ),
            ),
          ),

          // Optional Top-Left Overlay Button (e.g. Back '<')
          if (topLeftAction != null)
            Positioned(
              left: 12,
              top: 12,
              child: topLeftAction!,
            ),

          // Optional Top-Right Overlay Buttons (e.g. Edit pencil + '...' menu)
          if (topRightActions.isNotEmpty)
            Positioned(
              right: 12,
              top: 12,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < topRightActions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    topRightActions[i],
                  ],
                ],
              ),
            ),

          // Camera Button in bottom-right corner of Cover Banner
          Positioned(
            right: 14,
            top: coverHeight - 46,
            child: Material(
              color: colors.card.withValues(alpha: 0.92),
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _showCoverOptionsSheet(context),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    size: 18,
                    color: colors.title,
                  ),
                ),
              ),
            ),
          ),

          // Overlapping Centered Circular Profile Avatar + Camera Button
          Positioned(
            bottom: 0,
            child: GestureDetector(
              onTap: () => _showPhotoOptionsSheet(context),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colors.background,
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    UserAvatar(
                      initials: user.initials,
                      photoPath: user.profilePhotoPath,
                      radius: avatarRadius,
                      fontSize: 32,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colors.background,
                            width: 2.5,
                          ),
                        ),
                        child: Icon(
                          Icons.camera_alt_rounded,
                          size: 16,
                          color: colors.primaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Semi-transparent circular overlay button placed on top of the cover banner.
class ProfileCoverOverlayButton extends StatelessWidget {
  final Widget icon;
  final String? tooltip;
  final VoidCallback? onPressed;

  const ProfileCoverOverlayButton({
    super.key,
    required this.icon,
    this.tooltip,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.card.withValues(alpha: 0.78),
      shape: const CircleBorder(),
      child: IconButton(
        icon: icon,
        tooltip: tooltip,
        color: colors.title,
        iconSize: 20,
        constraints: const BoxConstraints.tightFor(width: 40, height: 40),
        padding: EdgeInsets.zero,
        onPressed: onPressed,
      ),
    );
  }
}
