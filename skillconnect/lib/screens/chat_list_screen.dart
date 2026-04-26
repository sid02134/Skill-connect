import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../models/message.dart';
import '../utils/constants.dart';

// ── Chat List Screen ──────────────────────────────────────────────────────────

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});
  @override State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().token;
      if (token != null) context.read<ChatProvider>().fetchConversations(token);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Messages'), elevation: 0),
      body: Consumer<ChatProvider>(builder: (_, chat, __) {
        if (chat.isLoading && chat.conversations.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (chat.conversations.isEmpty) {
          return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.chat_bubble_outline, size: 72, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text('No conversations yet', style: TextStyle(fontSize: 18,
                fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text('Book a worker — messaging opens automatically when they accept.',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                textAlign: TextAlign.center),
          ]));
        }
        return RefreshIndicator(
          onRefresh: () async {
            final token = context.read<AuthProvider>().token;
            if (token != null) await context.read<ChatProvider>().fetchConversations(token);
          },
          child: ListView.separated(
            itemCount: chat.conversations.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
            itemBuilder: (_, i) => _ConvTile(conv: chat.conversations[i]),
          ),
        );
      }),
    );
  }
}

class _ConvTile extends StatelessWidget {
  final Conversation conv;
  const _ConvTile({required this.conv});

  @override
  Widget build(BuildContext context) {
    final other = conv.otherParty;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        radius: 26,
        backgroundImage: other?.imageUrl != null ? NetworkImage(other!.imageUrl!) : null,
        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
        child: other?.imageUrl == null ? const Icon(Icons.person, color: AppColors.primary) : null,
      ),
      title: Row(children: [
        Expanded(child: Text(other?.name ?? 'Worker',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
        if (conv.lastMessageAt != null)
          Text(_timeAgo(conv.lastMessageAt!),
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
      ]),
      subtitle: Row(children: [
        Expanded(child: Text(conv.lastMessage ?? 'Start the conversation…',
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13))),
        if (conv.unreadCount > 0)
          Container(
            margin: const EdgeInsets.only(left: 8),
            padding: const EdgeInsets.all(5),
            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            child: Text('${conv.unreadCount}',
                style: const TextStyle(color: Colors.white, fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ),
      ]),
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => ChatScreen(conversation: conv),
      )),
    );
  }

  String _timeAgo(String dt) {
    try {
      final d = DateTime.parse(dt);
      final diff = DateTime.now().difference(d);
      if (diff.inMinutes < 1) return 'now';
      if (diff.inHours < 1) return '${diff.inMinutes}m';
      if (diff.inDays < 1) return '${diff.inHours}h';
      return '${diff.inDays}d';
    } catch (_) { return ''; }
  }
}

// ── Chat Screen ───────────────────────────────────────────────────────────────

class ChatScreen extends StatefulWidget {
  final Conversation conversation;
  const ChatScreen({super.key, required this.conversation});
  @override State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadMessages());
  }

  @override
  void dispose() { _input.dispose(); _scroll.dispose(); super.dispose(); }

  void _loadMessages() {
    final token = context.read<AuthProvider>().token;
    if (token != null) {
      context.read<ChatProvider>().fetchMessages(token, widget.conversation.id);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    await context.read<ChatProvider>().sendMessage(token, widget.conversation.id, text);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final myId = context.read<AuthProvider>().user?.id;
    final other = widget.conversation.otherParty;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        titleSpacing: 0,
        title: Row(children: [
          CircleAvatar(
            radius: 18,
            backgroundImage: other?.imageUrl != null ? NetworkImage(other!.imageUrl!) : null,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: other?.imageUrl == null ? const Icon(Icons.person, size: 18) : null,
          ),
          const SizedBox(width: 10),
          Text(other?.name ?? 'Worker',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
        ]),
      ),
      body: Column(children: [
        Expanded(
          child: Consumer<ChatProvider>(builder: (_, chat, __) {
            final msgs = chat.messagesFor(widget.conversation.id);
            if (msgs.isNotEmpty) _scrollToBottom();
            if (msgs.isEmpty) {
              return const Center(child: Text('Say hello 👋',
                  style: TextStyle(color: Colors.grey)));
            }
            return ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              itemCount: msgs.length,
              itemBuilder: (_, i) => _Bubble(msg: msgs[i], isMe: msgs[i].senderId == myId),
            );
          }),
        ),
        // Input bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: SafeArea(
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  maxLines: 4,
                  minLines: 1,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Message…',
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              Consumer<ChatProvider>(builder: (_, chat, __) => GestureDetector(
                onTap: _send,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                      color: AppColors.primary, shape: BoxShape.circle),
                  child: const Icon(Icons.send, color: Colors.white, size: 20),
                ),
              )),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Bubble extends StatelessWidget {
  final Message msg;
  final bool isMe;
  const _Bubble({required this.msg, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(msg.content, style: TextStyle(
              color: isMe ? Colors.white : Colors.black87, fontSize: 14, height: 1.3)),
          const SizedBox(height: 3),
          Text(_time(msg.createdAt), style: TextStyle(
              fontSize: 10, color: isMe ? Colors.white60 : Colors.grey.shade400)),
        ]),
      ),
    );
  }

  String _time(String dt) {
    try {
      final d = DateTime.parse(dt).toLocal();
      final h = d.hour.toString().padLeft(2, '0');
      final m = d.minute.toString().padLeft(2, '0');
      return '$h:$m';
    } catch (_) { return ''; }
  }
}