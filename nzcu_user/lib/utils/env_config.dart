import 'package:flutter_dotenv/flutter_dotenv.dart';

/// ============================================================================
/// ENVIRONMENT CONFIGURATION
/// ============================================================================
///
/// Central configuration class for all environment-dependent values.
/// Values are loaded from the `.env` file at app startup via `flutter_dotenv`.
///
/// Setup:
/// 1. Create a `.env` file in the project root (see `.env.example`).
/// 2. Call `await dotenv.load()` in `main()` before using any values.
/// 3. Access values via `EnvConfig.baseUrl`, etc.
///
/// **Never commit your `.env` file with production keys.**
class EnvConfig {
  EnvConfig._();

  /// REST API base URL.
  static String get baseUrl =>
      dotenv.env['BASE_URL'] ?? 'https://api.nzcu.in/api/v1';

  /// Socket.IO server URL.
  static String get socketUrl =>
      dotenv.env['SOCKET_URL'] ?? 'https://api.nzcu.in';

  /// Google Maps Platform API key.
  static String get googleMapsApiKey => dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';

  /// Remote image asset base URL (DigitalOcean Spaces, S3, etc.).
  static String get baseImageUrl =>
      dotenv.env['BASE_IMAGE_URL'] ??
      'https://sgp1.digitaloceanspaces.com/satyakabir-bucket';

  /// Google Play Store link for the app.
  static const String androidAppLink =
      'https://play.google.com/store/apps/details?id=com.nzcu.user';
}
