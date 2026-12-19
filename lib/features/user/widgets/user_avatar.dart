import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

/// Displays a circular user avatar:
/// shows the local [photoPath] image if available on disk,
/// otherwise falls back to [initials] on a soft sage green background.
class UserAvatar extends StatelessWidget {
  final String initials;
  final String? photoPath;
  final double radius;
  final double fontSize;

  const UserAvatar({
    super.key,
    required this.initials,
    this.photoPath,
    this.radius = 24,
    this.fontSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasValidFile = photoPath != null &&
        photoPath!.trim().isNotEmpty &&
        File(photoPath!).existsSync();

    return CircleAvatar(
      radius: radius,
      backgroundColor: isDark ? AppColors.darkTile : AppColors.lightTile,
      backgroundImage: hasValidFile ? FileImage(File(photoPath!)) : null,
      child: hasValidFile
          ? null
          : Text(
              initials,
              style: GoogleFonts.inter(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTitle : AppColors.lightPrimary,
              ),
            ),
    );
  }
}
