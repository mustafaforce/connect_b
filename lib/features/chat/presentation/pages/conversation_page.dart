import 'dart:async';

import 'package:connect_b/app/theme/app_theme.dart';
import 'package:connect_b/features/chat/data/models/message.dart';
import 'package:connect_b/features/home/data/mvp_repository.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ConversationPage extends StatefulWidget {
  const ConversationPage({super.key});

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final _repo = MvpRepository();
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final _client = Supabase.instance.client;

  ChatPartner? _partner;
  String _currentUserId = '';
  List<Message> _messages = const [];
  bool _loading = true;
  RealtimeChannel? _channel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is ChatPartner && _partner == null) {
      _partner = arg;
      _currentUserId = _client.auth.currentUser?.id ?? '';
      _loadMessages();
      _subscribeRealtime();
    }
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    if (_partner == null) return;
    try {
      final messages = await _repo.fetchMessages(partnerId: _partner!.id);
      if (!mounted) return;
      setState(() {
        _messages = messages;
        _loading = false;
      });
      _scrollToBottom();
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _subscribeRealtime() {
    if (_partner == null || _currentUserId.isEmpty) return;

    _channel = _client.channel('chat_${_partner!.id}_$_currentUserId');
    _channel!.onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'messages',
      callback: (payload) {
        final data = payload.newRecord;
        if (data['sender_id'] == _partner!.id ||
            data['sender_id'] == _currentUserId) {
          final msg = Message(
            id: (data['id'] as num).toInt(),
            senderId: data['sender_id'] as String,
            receiverId: data['receiver_id'] as String,
            content: data['content'] as String,
            createdAt: DateTime.parse(data['created_at'] as String),
          );
          if (mounted) {
            setState(() => _messages = [..._messages, msg]);
            _scrollToBottom();
          }
        }
      },
    ).subscribe();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _partner == null) return;

    _messageController.clear();

    try {
      await _repo.sendMessage(
        receiverId: _partner!.id,
        content: content,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not send message.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.lightGray,
              radius: 16,
              child: Text(
                _initial(_partner?.fullName ?? '?'),
                style: const TextStyle(
                  color: AppColors.nearBlack,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _partner?.fullName ?? 'Chat',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  _partner?.email ?? '',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: _messages.isEmpty
                      ? Center(
                          child: Text(
                            'No messages yet.\nSay hello!',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.stone),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          itemCount: _messages.length,
                          itemBuilder: (context, index) =>
                              _buildBubble(_messages[index]),
                        ),
                ),
                _buildInput(),
              ],
            ),
    );
  }

  Widget _buildBubble(Message msg) {
    final isMine = msg.senderId == _currentUserId;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.72,
        ),
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMine ? AppColors.lightGray : AppColors.snow,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: isMine
                ? const Radius.circular(12)
                : Radius.zero,
            bottomRight: isMine
                ? Radius.zero
                : const Radius.circular(12),
          ),
          border: Border.all(color: AppColors.lightGray),
        ),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg.content,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(msg.createdAt),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.lightGray)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              style: Theme.of(context).textTheme.bodyMedium,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: 'Type a message...',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: _sendMessage,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                minimumSize: const Size(48, 48),
              ),
              child: const Icon(Icons.send_rounded, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

String _initial(String fullName) {
  final t = fullName.trim();
  return t.isEmpty ? '?' : t[0].toUpperCase();
}

String _formatTime(DateTime dt) {
  final local = dt.toLocal();
  final h = local.hour.toString().padLeft(2, '0');
  final m = local.minute.toString().padLeft(2, '0');
  return '$h:$m';
}
