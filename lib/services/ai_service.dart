import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  // 🔑 PASTE YOUR ANTHROPIC API KEY HERE
  static const String _apiKey = 'g260214182753Jh74703f4L1v5iu7yM8h';
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  static Future<String> callClaude(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': _apiKey,
          'anthropic-version': '2023-06-01',
        },
        body: jsonEncode({
          'model': 'claude-sonnet-4-20250514',
          'max_tokens': 3000,
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['content'];
        if (content != null && content is List && content.isNotEmpty) {
          return content[0]['text'] ?? '';
        }
        return '';
      } else {
        print('API Error: ${response.statusCode} - ${response.body}');
        return '';
      }
    } catch (e) {
      print('Network Error: $e');
      return '';
    }
  }

  // ✅ Strict prompt + robust JSON extractor
  static Future<List<Map<String, dynamic>>> generateQuestions(
      String topic, String type, int count) async {
    final prompt = '''You are a question generator. Generate exactly $count multiple choice questions about "$topic" for campus placement ($type test).

IMPORTANT: Reply with ONLY a JSON array. No explanation, no markdown, no code blocks, no extra text before or after.

The array must follow this exact format:
[
  {
    "question": "What is ...?",
    "options": ["Option A", "Option B", "Option C", "Option D"],
    "correct_index": 0,
    "explanation": "Because ..."
  }
]

Rules:
- "options" must always have exactly 4 items
- "correct_index" must be 0, 1, 2, or 3
- Generate exactly $count questions
- Output raw JSON only, nothing else''';

    final raw = await callClaude(prompt);

    if (raw.isEmpty) return [];

    return _parseQuestions(raw);
  }

  static List<Map<String, dynamic>> _parseQuestions(String raw) {
    try {
      // Try 1: direct parse
      final trimmed = raw.trim();
      if (trimmed.startsWith('[')) {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) {
          return _validateQuestions(decoded);
        }
      }
    } catch (_) {}

    try {
      // Try 2: extract between first [ and last ]
      final start = raw.indexOf('[');
      final end = raw.lastIndexOf(']');
      if (start != -1 && end != -1 && end > start) {
        final jsonStr = raw.substring(start, end + 1);
        final decoded = jsonDecode(jsonStr);
        if (decoded is List) {
          return _validateQuestions(decoded);
        }
      }
    } catch (_) {}

    try {
      // Try 3: strip markdown code blocks
      String cleaned = raw
          .replaceAll('```json', '')
          .replaceAll('```JSON', '')
          .replaceAll('```', '')
          .trim();
      final start = cleaned.indexOf('[');
      final end = cleaned.lastIndexOf(']');
      if (start != -1 && end != -1 && end > start) {
        final jsonStr = cleaned.substring(start, end + 1);
        final decoded = jsonDecode(jsonStr);
        if (decoded is List) {
          return _validateQuestions(decoded);
        }
      }
    } catch (_) {}

    print('Failed to parse questions from response: $raw');
    return [];
  }

  // ✅ Validate each question has correct structure
  static List<Map<String, dynamic>> _validateQuestions(List decoded) {
    final result = <Map<String, dynamic>>[];
    for (final item in decoded) {
      if (item is! Map) continue;
      final q = Map<String, dynamic>.from(item);

      // Must have question
      if (q['question'] == null || q['question'].toString().isEmpty) continue;

      // options must be a list of 4
      final opts = q['options'];
      if (opts == null || opts is! List || opts.length < 2) continue;

      // Ensure exactly 4 options (pad or trim)
      final options = List<String>.from(opts.map((o) => o.toString()));
      while (options.length < 4) options.add('N/A');

      // correct_index must be valid
      int correctIndex = 0;
      try {
        correctIndex = int.parse(q['correct_index'].toString());
      } catch (_) {
        correctIndex = 0;
      }
      if (correctIndex < 0 || correctIndex >= options.length) {
        correctIndex = 0;
      }

      result.add({
        'question': q['question'].toString(),
        'options': options,
        'correct_index': correctIndex,
        'explanation': q['explanation']?.toString() ?? 'No explanation provided.',
      });
    }
    return result;
  }

  static Future<String> generateResume(Map<String, String> data) async {
    final prompt = '''Create a professional resume using this information:
Name: ${data['name']}
Email: ${data['email']}
Phone: ${data['phone']}
Skills: ${data['skills']}
Education: ${data['education']}
Projects: ${data['projects']}
Experience: ${data['experience']}

Format with clear sections: SUMMARY, EDUCATION, SKILLS, PROJECTS, EXPERIENCE.
Use markdown formatting. Make it ATS-friendly and professional.''';
    return await callClaude(prompt);
  }

  static Future<String> generateInterviewQuestions(
      String role, String type) async {
    final prompt =
    '''Generate 10 $type interview questions for a "$role" campus placement interview.
Number each question 1-10. After each question, add a short "Tip:" on how to answer it.
Format clearly with each question on a new line.''';
    return await callClaude(prompt);
  }

  static Future<String> generateCompanyPrep(String company) async {
    final prompt =
    '''Give a campus placement preparation guide for $company. Include:
1. Company Overview (2-3 lines)
2. Recruitment Process (steps)
3. Common Topics Asked (list)
4. Sample Questions (3-4 questions)
5. Tips to Crack the Interview (bullet points)

Keep it concise, practical and student-friendly. Use markdown formatting.''';
    return await callClaude(prompt);
  }
}