import 'package:flutter/material.dart';
import '../models/message.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _svc = ChatService();

  List<Conversation> _conversations = [];
  final Map<int, List<Message>> _messages = {}; // convId → messages
  bool _isLoading = false;
  String? _errorMessage;

  List<Conversation> get conversations => _conversations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalUnread => _conversations.fold(0, (sum, c) => sum + c.unreadCount);

  List<Message> messagesFor(int convId) => _messages[convId] ?? [];

  Future<void> fetchConversations(String token) async {
    _isLoading = true; notifyListeners();
    try {
      _conversations = await _svc.getConversations(token);
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false; notifyListeners();
    }
  }

  Future<Conversation?> startConversation(String token, int workerId) async {
    try {
      final conv = await _svc.startConversation(token, workerId);
      if (!_conversations.any((c) => c.id == conv.id)) {
        _conversations.insert(0, conv);
        notifyListeners();
      }
      return conv;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return null;
    }
  }

  Future<void> fetchMessages(String token, int convId) async {
    try {
      _messages[convId] = await _svc.getMessages(token, convId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<bool> sendMessage(String token, int convId, String content) async {
    try {
      final msg = await _svc.sendMessage(token, convId, content);
      _messages[convId] = [...(_messages[convId] ?? []), msg];
      // Update last message in conversation list
      final idx = _conversations.indexWhere((c) => c.id == convId);
      if (idx != -1) {
        final old = _conversations[idx];
        _conversations[idx] = Conversation(
          id: old.id, customerId: old.customerId, workerId: old.workerId,
          bookingId: old.bookingId, createdAt: old.createdAt,
          updatedAt: msg.createdAt, otherParty: old.otherParty,
          lastMessage: msg.content, lastMessageAt: msg.createdAt,
          unreadCount: old.unreadCount,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void clearError() { _errorMessage = null; notifyListeners(); }
}