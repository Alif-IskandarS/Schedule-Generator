import 'package:flutter_gemini/flutter_gemini.dart';

abstract class AISummaryClient {
  Future<String> generateSummary(String prompt);
}

class GeminiClient implements AISummaryClient {
  @override
  Future<String> generateSummary(String prompt) async {
    try {
      final response = await Gemini.instance
          .text(prompt)
          .timeout(const Duration(seconds: 20));
      return response?.output ?? 'Unable to generate summary.';
    } catch (e) {
      throw Exception('Gemini API error: $e');
    }
  }
}

class MockSummaryClient implements AISummaryClient {
  @override
  Future<String> generateSummary(String prompt) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return '''📝 **Daily Summary**\n\n✨ You've got a productive day ahead! Make sure to take short breaks between tasks to stay focused and energized.\n\n💡 **Pro Tip**: Prioritize your most important tasks early in the day when your energy is highest.''';
  }
}
