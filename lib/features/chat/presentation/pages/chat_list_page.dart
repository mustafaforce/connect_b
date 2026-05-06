import 'dart:async';

import 'package:connect_b/app/theme/app_theme.dart';
import 'package:connect_b/features/chat/data/models/message.dart';
import 'package:connect_b/features/home/data/mvp_repository.dart';
import 'package:flutter/material.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  final _repo = MvpRepository();
  final _searchController = TextEditingController();
  Timer? _debounce;

  bool _loading = true;
  String? _error;
  bool _searchMode = false;
  List<({ChatPartner partner, Message lastMessage, int messageCount})>
      _conversations = const [];
  List<ChatPartner> _searchResults = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final conversations = await _repo.fetchConversations();
      if (!mounted) return;
      setState(() {
        _conversations = conversations;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load conversations.';
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 280), () async {
      final q = value.trim();
      if (q.isEmpty) {
        setState(() {
          _searchMode = false;
          _searchResults = const [];
        });
        return;
      }
      try {
        final results = await _repo.searchUsers(query: q);
        if (!mounted) return;
        setState(() {
          _searchMode = true;
          _searchResults = results;
        });
      } catch (_) {}
    });
  }

  Future<void> _openConversation(ChatPartner partner) async {
    await Navigator.of(context).pushNamed(
      '/chat/conversation',
      arguments: partner,
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 8),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search by email or name',
              prefixIcon: const Icon(Icons.search, color: AppColors.stone),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: AppColors.stone),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchMode = false;
                          _searchResults = const [];
                        });
                      },
                    )
                  : null,
            ),
          ),
        ),
        Expanded(
          child: _searchMode ? _buildSearchResults() : _buildConversations(),
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    if (_searchResults.isEmpty) {
      return Center(
        child: Text(
          'No users found.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.stone,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final user = _searchResults[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.lightGray,
              child: Text(
                _initial(user.fullName),
                style: const TextStyle(
                  color: AppColors.nearBlack,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            title: Text(user.fullName, style: Theme.of(context).textTheme.bodyMedium),
            subtitle: Text(user.email, style: Theme.of(context).textTheme.bodySmall),
            trailing: const Icon(Icons.chevron_right, color: AppColors.stone),
            onTap: () => _openConversation(user),
          ),
        );
      },
    );
  }

  Widget _buildConversations() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_conversations.isEmpty) {
      return Center(
        child: Text(
          'No conversations yet.\nSearch above to start chatting.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.stone,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _conversations.length,
      itemBuilder: (context, index) {
        final conv = _conversations[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.lightGray,
              child: Text(
                _initial(conv.partner.fullName),
                style: const TextStyle(
                  color: AppColors.nearBlack,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            title: Text(
              conv.partner.fullName,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              conv.lastMessage.content,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(
              _timeAgo(conv.lastMessage.createdAt),
              style: Theme.of(context).textTheme.labelSmall,
            ),
            onTap: () => _openConversation(conv.partner),
          ),
        );
      },
    );
  }
}

String _initial(String fullName) {
  final t = fullName.trim();
  return t.isEmpty ? '?' : t[0].toUpperCase();
}

String _timeAgo(DateTime dt) {
  final diff = DateTime.now().difference(dt);
  if (diff.inDays > 0) return '${diff.inDays}d';
  if (diff.inHours > 0) return '${diff.inHours}h';
  if (diff.inMinutes > 0) return '${diff.inMinutes}m';
  return 'now';
}
