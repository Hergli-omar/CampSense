import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../core/constants/emailjs_config.dart';

/// Result of an email dispatch attempt.
class EmailDispatchResult {
  final bool sent;
  final bool skippedNotConfigured;
  final String? errorMessage;

  const EmailDispatchResult({
    required this.sent,
    this.skippedNotConfigured = false,
    this.errorMessage,
  });
}

/// Abstract contract for transactional emails (account confirmation, organizer decisions).
abstract class EmailService {
  Future<EmailDispatchResult> sendAccountConfirmation({
    required String toEmail,
    required String toName,
    required bool requestedOrganizer,
  });

  Future<EmailDispatchResult> sendOrganizerApproved({
    required String toEmail,
    required String toName,
  });

  Future<EmailDispatchResult> sendOrganizerRejected({
    required String toEmail,
    required String toName,
    String? reason,
  });
}

/// EmailJS REST implementation of [EmailService].
/// Fails gracefully if offline or if [EmailJsConfig] keys are not set yet.
class EmailJsService implements EmailService {
  static final Uri _endpoint =
      Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

  final http.Client _client;

  EmailJsService({http.Client? client}) : _client = client ?? http.Client();

  @override
  Future<EmailDispatchResult> sendAccountConfirmation({
    required String toEmail,
    required String toName,
    required bool requestedOrganizer,
  }) {
    final subject = 'Bienvenue sur CampSense !';
    final message = requestedOrganizer
        ? 'Bonjour $toName,\n\nVotre compte CampSense a bien été créé.\n'
            'Votre demande pour devenir Organisateur est en cours de traitement '
            'et sera examinée prochainement par un administrateur.\n\n'
            'En attendant, vous pouvez utiliser votre compte Campeur normalement.\n\n'
            "L'équipe CampSense"
        : 'Bonjour $toName,\n\nVotre compte CampSense a bien été créé.\n'
            'Vous pouvez dès maintenant profiter de toutes les fonctionnalités Campeur.\n\n'
            "L'équipe CampSense";

    return _sendEmail(
      toEmail: toEmail,
      toName: toName,
      subject: subject,
      message: message,
    );
  }

  @override
  Future<EmailDispatchResult> sendOrganizerApproved({
    required String toEmail,
    required String toName,
  }) {
    return _sendEmail(
      toEmail: toEmail,
      toName: toName,
      subject: 'Votre demande Organisateur CampSense a été acceptée !',
      message: 'Bonjour $toName,\n\nBonne nouvelle ! '
          'Un administrateur a validé votre demande pour devenir Organisateur sur CampSense.\n'
          'Votre badge Organisateur est désormais actif sur votre profil et vous '
          'avez accès aux fonctionnalités réservées aux organisateurs.\n\n'
          "L'équipe CampSense",
    );
  }

  @override
  Future<EmailDispatchResult> sendOrganizerRejected({
    required String toEmail,
    required String toName,
    String? reason,
  }) {
    final reasonPart = (reason != null && reason.trim().isNotEmpty)
        ? '\nMotif indiqué : ${reason.trim()}\n'
        : '';
    return _sendEmail(
      toEmail: toEmail,
      toName: toName,
      subject: 'Mise à jour de votre demande Organisateur CampSense',
      message: 'Bonjour $toName,\n\nNous vous informons que votre demande pour '
          'obtenir le rôle Organisateur sur CampSense n’a pas été retenue.'
          '$reasonPart\nVotre compte standard Campeur reste actif normalement.\n\n'
          "L'équipe CampSense",
    );
  }

  Future<EmailDispatchResult> _sendEmail({
    required String toEmail,
    required String toName,
    required String subject,
    required String message,
  }) async {
    if (!EmailJsConfig.isConfigured) {
      if (kDebugMode) {
        debugPrint('[EmailJsService] EmailJS non configuré — envoi ignoré.');
      }
      return const EmailDispatchResult(
        sent: false,
        skippedNotConfigured: true,
      );
    }

    try {
      final response = await _client
          .post(
            _endpoint,
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'service_id': EmailJsConfig.serviceId,
              'template_id': EmailJsConfig.templateId,
              'user_id': EmailJsConfig.publicKey,
              'template_params': {
                'to_email': toEmail,
                'to_name': toName,
                'subject': subject,
                'message': message,
              },
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (kDebugMode) {
        debugPrint(
          '[EmailJsService] HTTP ${response.statusCode} | ${response.body}',
        );
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const EmailDispatchResult(sent: true);
      }
      return EmailDispatchResult(
        sent: false,
        errorMessage: 'HTTP ${response.statusCode}: ${response.body}',
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[EmailJsService] Exception: $e');
      }
      return EmailDispatchResult(
        sent: false,
        errorMessage: e.toString(),
      );
    }
  }
}
