import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/message.dart';
import '../utils/helpers.dart';

class ChatService {
  Future<List<Conversation>> getConversations(String token) async {
    final res = await http.get(
      Uri.parse(ApiConfig.conversations),
      headers: Helpers.getAuthHeaders(token),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).map((j) => Conversation.fromJson(j)).toList();
    }
    throw Exception('Failed to load conversations');
  }

  Future<Conversation> startConversation(String token, int workerId) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.conversations}/start/$workerId'),
      headers: Helpers.getAuthHeaders(token),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 201 || res.statusCode == 200) {
      return Conversation.fromJson(jsonDecode(res.body));
    }
    throw Exception('Failed to start conversation');
  }

  Future<List<Message>> getMessages(String token, int convId) async {
    final res = await http.get(
      Uri.parse('${ApiConfig.conversations}/$convId/messages'),
      headers: Helpers.getAuthHeaders(token),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).map((j) => Message.fromJson(j)).toList();
    }
    throw Exception('Failed to load messages');
  }

  Future<Message> sendMessage(String token, int convId, String content) async {
    final res = await http.post(
      Uri.parse('${ApiConfig.conversations}/$convId/messages'),
      headers: Helpers.getAuthHeaders(token),
      body: jsonEncode({'content': content}),
    ).timeout(const Duration(seconds: 10));
    if (res.statusCode == 201) return Message.fromJson(jsonDecode(res.body));
    throw Exception('Failed to send message');
  }
}