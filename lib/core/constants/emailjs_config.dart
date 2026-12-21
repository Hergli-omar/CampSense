/// Configuration for EmailJS REST API (`https://api.emailjs.com/api/v1.0/email/send`).
///
/// Pour activer l'envoi réel d'e-mails :
/// 1. Créez un compte gratuit sur https://www.emailjs.com/
/// 2. Créez un service Email (ex: Gmail) et copiez votre `serviceId`.
/// 3. Créez un modèle d'e-mail (avec les variables `{{to_email}}`, `{{to_name}}`,
///    `{{subject}}`, `{{message}}`) et copiez `templateId` et `publicKey`.
class EmailJsConfig {
  EmailJsConfig._();

  static const String serviceId = 'YOUR_EMAILJS_SERVICE_ID';
  static const String templateId = 'YOUR_EMAILJS_TEMPLATE_ID';
  static const String publicKey = 'YOUR_EMAILJS_PUBLIC_KEY';

  static bool get isConfigured =>
      serviceId != 'YOUR_EMAILJS_SERVICE_ID' &&
      templateId != 'YOUR_EMAILJS_TEMPLATE_ID' &&
      publicKey != 'YOUR_EMAILJS_PUBLIC_KEY' &&
      serviceId.isNotEmpty &&
      templateId.isNotEmpty &&
      publicKey.isNotEmpty;
}
