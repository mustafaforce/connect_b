import 'dart:async';

import 'package:connect_b/app/theme/app_theme.dart';
import 'package:connect_b/features/home/data/models/announcement_item.dart';
import 'package:connect_b/features/home/data/models/job_post.dart';
import 'package:connect_b/features/home/data/mvp_repository.dart';
import 'package:flutter/material.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final _repo = MvpRepository();
  bool _loading = true;
  String? _error;

  int _totalUsers = 0;
  int _alumniCount = 0;
  int _jobsCount = 0;
  int _announcementCount = 0;
  List<JobPost> _jobs = const [];
  List<AnnouncementItem> _recentAnnouncements = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<dynamic>([
        _repo.fetchCounts(),
        _repo.fetchJobs(limit: 50),
        _repo.fetchAnnouncements(limit: 20),
      ]);

      final counts = results[0] as ({
        int totalUsers,
        int alumni,
        int jobs,
        int announcements
      });

      if (!mounted) return;

      _totalUsers = counts.totalUsers;
      _alumniCount = counts.alumni;
      _jobsCount = counts.jobs;
      _announcementCount = counts.announcements;
      _jobs = results[1] as List<JobPost>;
      _recentAnnouncements = results[2] as List<AnnouncementItem>;

      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load admin data.';
      });
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ── Announcement CRUD ──────────────────────────────────────────

  Future<void> _deleteAnnouncement(AnnouncementItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Delete announcement?'),
        content: Text('Delete "${item.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await _repo.deleteAnnouncement(item.id);
      if (!mounted) return;
      _showMessage('Deleted.');
      _load();
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not delete.');
    }
  }

  Future<void> _navigateToAnnouncementEdit(AnnouncementItem? item) async {
    final result = await Navigator.of(context).pushNamed<bool>(
      '/admin/announcement/edit',
      arguments: item,
    );
    if (result == true && mounted) _load();
  }

  // ── Job CRUD ──────────────────────────────────────────────────

  Future<void> _deleteJob(JobPost item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Delete job?'),
        content: Text('Delete "${item.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await _repo.deleteJob(item.id);
      if (!mounted) return;
      _showMessage('Deleted.');
      _load();
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not delete.');
    }
  }

  Future<void> _navigateToJobEdit(JobPost? item) async {
    final result = await Navigator.of(context).pushNamed<bool>(
      '/admin/job/edit',
      arguments: item,
    );
    if (result == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _load,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text('Overview', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _StatCard(
              label: 'Total Users',
              value: _totalUsers.toString(),
              icon: Icons.people_outline,
            ),
            _StatCard(
              label: 'Alumni',
              value: _alumniCount.toString(),
              icon: Icons.workspace_premium_outlined,
            ),
            _StatCard(
              label: 'Jobs',
              value: _jobsCount.toString(),
              icon: Icons.work_outline,
            ),
            _StatCard(
              label: 'Announcements',
              value: _announcementCount.toString(),
              icon: Icons.campaign_outlined,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Quick Actions', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        _ActionButton(
          icon: Icons.add_rounded,
          label: 'Create Announcement',
          onTap: () => _navigateToAnnouncementEdit(null),
        ),
        const SizedBox(height: 8),
        _ActionButton(
          icon: Icons.add_rounded,
          label: 'Create Job',
          onTap: () => _navigateToJobEdit(null),
        ),
        const SizedBox(height: 16),
        Text(
          'All Jobs (${_jobs.length})',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (_jobs.isEmpty)
          _emptyState('No jobs yet.')
        else
          ..._jobs.map(_buildJobCard),
        const SizedBox(height: 16),
        Text(
          'All Announcements (${_recentAnnouncements.length})',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (_recentAnnouncements.isEmpty)
          _emptyState('No announcements yet.')
        else
          ..._recentAnnouncements.map(_buildAnnouncementCard),
      ],
    );
  }

  Widget _emptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGray),
      ),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.stone,
        ),
      ),
    );
  }

  Widget _buildJobCard(JobPost item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGray),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  item.company,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.stone),
            onPressed: () => _navigateToJobEdit(item),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.stone),
            onPressed: () => _deleteJob(item),
          ),
        ],
      ),
    );
  }

  Widget _buildAnnouncementCard(AnnouncementItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGray),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  item.details,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.stone),
            onPressed: () => _navigateToAnnouncementEdit(item),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.stone),
            onPressed: () => _deleteAnnouncement(item),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width > 500 ? 160 : null,
      constraints: const BoxConstraints(minWidth: 150),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGray),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.snow,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: Icon(icon, size: 20, color: AppColors.nearBlack),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          alignment: Alignment.centerLeft,
        ),
      ),
    );
  }
}
