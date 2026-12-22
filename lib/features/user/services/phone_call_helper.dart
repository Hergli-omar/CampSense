import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_confirm_dialog.dart';

/// Offline helper that asks for a brief confirmation and then initiates
/// a direct phone call (`Intent.ACTION_CALL`) on Android via MethodChannel.
/// Falls back cleanly to opening the dialer (`ACTION_DIAL`) if permission
/// is denied or on non-Android platforms.
class PhoneCallHelper {
  PhoneCallHelper._();

  static const MethodChannel _channel =
      MethodChannel('com.example.campsense/phone_call');

  /// Displays a confirmation dialog and places the call if confirmed.
  static Future<void> confirmAndCall(
    BuildContext context, {
    required String label,
    required String phoneNumber,
  }) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => CsConfirmDialog(
        icon: Icons.phone_in_talk_rounded,
        title: AppStrings.confirmCallTitle,
        message: AppStrings.confirmCallMessage(label, phoneNumber),
        confirmLabel: AppStrings.callEmergencyButton,
        cancelLabel: CommonStrings.cancel,
        onConfirm: () => Navigator.of(ctx).pop(true),
      ),
    );

    if (confirmed == true && context.mounted) {
      await _placeCallWithFallback(context, cleaned);
    }
  }

  static Future<void> _placeCallWithFallback(
    BuildContext context,
    String cleanedNumber,
  ) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final outcome = await _channel.invokeMethod<String>(
          'placeDirectCall',
          {'number': cleanedNumber},
        );
        if (outcome == 'called') return;
        if (outcome == 'permission_denied' && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(AppStrings.callPermissionDeniedFallback),
              backgroundColor: context.colors.amberText,
            ),
          );
        }
      } on PlatformException {
        // Fallback to ACTION_DIAL below.
      } on MissingPluginException {
        // Fallback to ACTION_DIAL below.
      }
    }

    if (!context.mounted) return;
    await _openDialerFallback(context, cleanedNumber);
  }

  static Future<void> _openDialerFallback(
    BuildContext context,
    String cleanedNumber,
  ) async {
    try {
      final uri = Uri(scheme: 'tel', path: cleanedNumber);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(AppStrings.callEmergencyFailed),
            backgroundColor: context.colors.danger,
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(AppStrings.callEmergencyFailed),
            backgroundColor: context.colors.danger,
          ),
        );
      }
    }
  }
}
