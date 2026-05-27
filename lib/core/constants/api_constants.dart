import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static String get geminiApiKey {
    try {
      return dotenv.env['GEMINI_API_KEY'] ?? '';
    } catch (_) {
      return '';
    }
  }

  static String get rapidApiKey {
    try {
      return dotenv.env['RAPID_API_KEY'] ?? '';
    } catch (_) {
      return '';
    }
  }

  static const String rapidApiHost = 'real-time-amazon-data.p.rapidapi.com';
}
