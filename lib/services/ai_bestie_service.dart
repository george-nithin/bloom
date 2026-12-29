import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
  static Future<String> sendMessage(List<ChatMessage> conversationHistory) async {
    final SupabaseClient supabase;
    try {
      supabase = Supabase.instance.client;
    } catch (_) {
      return "AI Bestie isn't configured yet on this build. Please try again later. 🌷";
    }
    if (supabase.auth.currentSession == null) {
      return 'Please sign in to chat with AI Bestie. 🌷';
    }

    final messages = conversationHistory
        .where((m) => m.role == 'user' || m.role == 'assistant')
        .map((m) => m.toJson())
        .toList();

    try {
      final response = await supabase.functions
          .invoke(
            'ai-bestie-chat',
            body: {'messages': messages},
          )
          .timeout(const Duration(seconds: 30));

      if (response.status == 200 && response.data is Map) {
        final reply = response.data['reply'];
        if (reply is String && reply.isNotEmpty) {
          return reply;
        }
      }
      return "Sorry, I couldn't understand that.";
    } on FunctionException catch (e) {
      debugPrint('AI Bestie FunctionException (${e.status})');
      if (e.status == 500 || e.status == 404) {
        return "AI Bestie isn't configured yet on this server. Please try again later. 🌷";
      }
      return "Oops, my connection is a bit fuzzy right now! Please try again later. 🥺";
    } on TimeoutException {
      return "That took a bit too long! Please try asking again. ⏳";
    } catch (e) {
      debugPrint('AI Exception: $e');
      return "Something went wrong! Make sure you are connected to the internet. 🌐";
    }
  }
}
