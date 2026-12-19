import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_button_secondary.dart';

/// Interactive circular photo cropper dialog.
/// Lets the user pan and zoom the selected/captured image inside a circle
/// and exports the cropped square PNG file for circular avatar display.
class CircularPhotoCropperDialog extends StatefulWidget {
  final String sourcePath;

  const CircularPhotoCropperDialog({
    super.key,
    required this.sourcePath,
  });

  @override
  State<CircularPhotoCropperDialog> createState() =>
      _CircularPhotoCropperDialogState();
}

class _CircularPhotoCropperDialogState
    extends State<CircularPhotoCropperDialog> {
  final GlobalKey _cropKey = GlobalKey();
  bool _isExporting = false;

  Future<void> _exportCroppedImage() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      final boundary =
          _cropKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        if (mounted) Navigator.of(context).pop(widget.sourcePath);
        return;
      }

      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        if (mounted) Navigator.of(context).pop(widget.sourcePath);
        return;
      }

      final sourceFile = File(widget.sourcePath);
      final outPath =
          '${sourceFile.parent.path}${Platform.pathSeparator}avatar_${DateTime.now().millisecondsSinceEpoch}.png';
      final outFile = File(outPath);
      await outFile.writeAsBytes(byteData.buffer.asUint8List());

      if (mounted) {
        Navigator.of(context).pop(outFile.path);
      }
    } catch (_) {
      if (mounted) {
        Navigator.of(context).pop(widget.sourcePath);
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    const double cropSize = 250;

    return Dialog(
      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
        ),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.cropPhotoTitle,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTitle : AppColors.lightTitle,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.cropPhotoHint,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: cropSize,
              height: cropSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  RepaintBoundary(
                    key: _cropKey,
                    child: ClipOval(
                      child: SizedBox(
                        width: cropSize,
                        height: cropSize,
                        child: InteractiveViewer(
                          minScale: 1.0,
                          maxScale: 4.0,
                          boundaryMargin: const EdgeInsets.all(80),
                          child: Image.file(
                            File(widget.sourcePath),
                            width: cropSize,
                            height: cropSize,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: Container(
                      width: cropSize,
                      height: cropSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: primary,
                          width: 2.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CsButtonPrimary(
              label: AppStrings.cropPhotoConfirm,
              isLoading: _isExporting,
              onPressed: _exportCroppedImage,
            ),
            const SizedBox(height: 10),
            CsButtonSecondary(
              label: AppStrings.cancelButton,
              onPressed: _isExporting
                  ? null
                  : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
