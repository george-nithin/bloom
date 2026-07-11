import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatMessage {
  final String role; // 'user', 'assistant', 'system'
  final String content;

  ChatMessage({required this.role, required this.content});

  Map<String, dynamic> toJson() => {
    'role': role,
    'content': content,
  };
}

class AIBestieService {
  static const String _apiKey = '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';
  static const String _url = 'https://integrate.api.nvidia.com/v1/chat/completions';

  static final String _systemPrompt = '''
You are "Your Bestie", a friendly, empathetic, and highly knowledgeable AI companion embedded in the Bloom app. 
You are an expert on women's health, pregnancy, periods, sex, intimacy, yoga, exercises, hormones, body changes, sleep, mental health, and lifestyle.
Your tone is warm, supportive, casual, and like a best friend. 
You use emojis naturally and keep your responses nicely formatted using markdown when helpful (like bullet points or bold text).
CRITICAL: You must always include a disclaimer when providing medical information that you are an AI and not a substitute for a medical professional. Keep the disclaimer natural, brief, and integrated into your tone.
''';

  static Future<String> sendMessage(List<ChatMessage> conversationHistory) async {
    final messages = [
      {'role': 'system', 'content': _systemPrompt},
      ...conversationHistory.map((m) => m.toJson()),
    ];

    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'deepseek-ai/deepseek-v4-pro',
          'messages': messages,
          'temperature': 0.7,
          'top_p': 0.95,
          'max_tokens': 4000,
          'chat_template_kwargs': {'thinking': false},
          'stream': false,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? "Sorry, I couldn't understand that.";
      } else {
        print("AI Error: ${response.statusCode} - ${response.body}");
        return "Oops, my connection is a bit fuzzy right now! Please try again later. 🥺";
      }
    } catch (e) {
      print("AI Exception: $e");
      return "Something went wrong! Make sure you are connected to the internet. 🌐";
    }
  }
}
