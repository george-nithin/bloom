import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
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
  /// Injected at build time via `--dart-define=NVIDIA_API_KEY=...` (or proxy via
  /// Supabase Edge Function in production). Never hardcode secret keys in source.
  static const String _apiKey = String.fromEnvironment('NVIDIA_API_KEY');
  static const String _url = 'https://integrate.api.nvidia.com/v1/chat/completions';

  static final String _systemPrompt = '''
You are "Your Bestie", a friendly, empathetic, and highly knowledgeable AI companion embedded in the Bloom app. 
You are an expert on women's health, pregnancy, periods, sex, intimacy, yoga, exercises, hormones, body changes, sleep, mental health, and lifestyle.
Your tone is warm, supportive, casual, and like a best friend. 
You use emojis naturally and keep your responses nicely formatted using markdown when helpful (like bullet points or bold text).
CRITICAL: You must always include a disclaimer when providing medical information that you are an AI and not a substitute for a medical professional. Keep the disclaimer natural, brief, and integrated into your tone.
''';

  static Future<String> sendMessage(List<ChatMessage> conversationHistory) async {
    if (_apiKey.isEmpty) {
      debugPrint('AIBestieService: NVIDIA_API_KEY is not configured.');
      return "AI Bestie isn't configured yet on this build. Please contact support or try again later. 🌷";
    }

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
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final choices = data is Map<String, dynamic> ? data['choices'] : null;
        if (choices is List && choices.isNotEmpty) {
          final first = choices.first;
          final message = first is Map ? first['message'] : null;
          final content = message is Map ? message['content'] : null;
          if (content is String && content.isNotEmpty) {
            return content;
          }
        }
        return "Sorry, I couldn't understand that.";
      } else {
        debugPrint("AI Error: ${response.statusCode}");
        return "Oops, my connection is a bit fuzzy right now! Please try again later. 🥺";
      }
    } on TimeoutException {
      return "That took a bit too long! Please try asking again. ⏳";
    } catch (e) {
      debugPrint("AI Exception: $e");
      return "Something went wrong! Make sure you are connected to the internet. 🌐";
    }
  }
}
