import 'dart:async';

import 'package:connect_b/app/router/app_router.dart';
import 'package:connect_b/app/theme/app_theme.dart';
import 'package:connect_b/core/services/navigation_service.dart';
import 'package:connect_b/features/admin/presentation/pages/admin_dashboard_page.dart';
import 'package:connect_b/features/chat/presentation/pages/chat_list_page.dart';
import 'package:connect_b/features/home/data/models/alumni_profile.dart';
import 'package:connect_b/features/home/data/models/announcement_item.dart';
import 'package:connect_b/features/home/data/models/job_post.dart';
import 'package:connect_b/features/home/data/mvp_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MvpRepository _repository = MvpRepository();
  int _selectedIndex = 0;
  int _refreshSeed = 0;
  bool? _isAdmin;

  static const _baseTabTitles = ['Home', 'Directory', 'Jobs', 'Announcements', 'Chat'];
  static const _adminTabTitles = ['Home', 'Directory', 'Jobs', 'Announcements', 'Chat', 'Manage'];

  List<String> get _tabTitles => _isAdmin == true ? _adminTabTitles : _baseTabTitles;

  @override
  void initState() {
    super.initState();
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        NavigationService.instance.pushReplacementNamed(AppRoutes.login);
      });
      return;
    }
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role = await _repository.fetchCurrentUserRole();
    if (mounted) setState(() => _isAdmin = role == 'admin');
  }

  Future<void> _signOut() async {
    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;
    NavigationService.instance.pushReplacementNamed(AppRoutes.login);
  }

  Future<void> _openProfileEditor() async {
    try {
      final updated = await Navigator.of(context).pushNamed<bool>(
        AppRoutes.profileEdit,
      );
      if (updated == true && mounted) {
        setState(() => _refreshSeed++);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open profile editor.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 900;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(_tabTitles[_selectedIndex]),
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            onPressed: _openProfileEditor,
            icon: const Icon(Icons.person_outline),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => setState(() => _refreshSeed++),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(child: isDesktop ? _desktopLayout() : _tabBody()),
      bottomNavigationBar: isDesktop
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.group_outlined),
                  selectedIcon: Icon(Icons.group),
                  label: 'Directory',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.work_outline),
                  selectedIcon: Icon(Icons.work),
                  label: 'Jobs',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.campaign_outlined),
                  selectedIcon: Icon(Icons.campaign),
                  label: 'Notice',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.chat_outlined),
                  selectedIcon: Icon(Icons.chat),
                  label: 'Chat',
                ),
                if (_isAdmin == true)
                  const NavigationDestination(
                    icon: Icon(Icons.admin_panel_settings_outlined),
                    selectedIcon: Icon(Icons.admin_panel_settings),
                    label: 'Manage',
                  ),
              ],
            ),
    );
  }

  Widget _desktopLayout() {
    return Row(
      children: [
        NavigationRail(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          labelType: NavigationRailLabelType.all,
          destinations: [
            const NavigationRailDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: Text('Home'),
            ),
            const NavigationRailDestination(
              icon: Icon(Icons.group_outlined),
              selectedIcon: Icon(Icons.group),
              label: Text('Directory'),
            ),
            const NavigationRailDestination(
              icon: Icon(Icons.work_outline),
              selectedIcon: Icon(Icons.work),
              label: Text('Jobs'),
            ),
            const NavigationRailDestination(
              icon: Icon(Icons.campaign_outlined),
              selectedIcon: Icon(Icons.campaign),
              label: Text('Notice'),
            ),
            const NavigationRailDestination(
              icon: Icon(Icons.chat_outlined),
              selectedIcon: Icon(Icons.chat),
              label: Text('Chat'),
            ),
            if (_isAdmin == true)
              const NavigationRailDestination(
                icon: Icon(Icons.admin_panel_settings_outlined),
                selectedIcon: Icon(Icons.admin_panel_settings),
                label: Text('Manage'),
              ),
          ],
        ),
        const VerticalDivider(width: 1),
        Expanded(child: _tabBody()),
      ],
    );
  }

  Widget _tabBody() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: IndexedStack(
        index: _selectedIndex,
        children: [
          _HomeOverviewTab(repository: _repository, refreshSeed: _refreshSeed),
          _DirectoryTab(repository: _repository, refreshSeed: _refreshSeed),
          _JobsTab(repository: _repository, refreshSeed: _refreshSeed),
          _AnnouncementsTab(repository: _repository, refreshSeed: _refreshSeed),
          const ChatListPage(),
          if (_isAdmin == true) const AdminDashboardPage(),
        ],
      ),
    );
  }
}

class _HomeOverviewTab extends StatefulWidget {
  const _HomeOverviewTab({required this.repository, required this.refreshSeed});

  final MvpRepository repository;
  final int refreshSeed;

  @override
  State<_HomeOverviewTab> createState() => _HomeOverviewTabState();
}

class _HomeOverviewTabState extends State<_HomeOverviewTab> {
  late Future<_OverviewData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant _HomeOverviewTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSeed != widget.refreshSeed) {
      _future = _load();
    }
  }

  Future<_OverviewData> _load() async {
    final results = await Future.wait<dynamic>([
      widget.repository.fetchCurrentUserName(),
      widget.repository.fetchCounts(),
      widget.repository.fetchJobs(limit: 3),
      widget.repository.fetchAnnouncements(limit: 3),
    ]);

    final counts = results[1] as ({
      int totalUsers,
      int alumni,
      int jobs,
      int announcements,
    });
    return _OverviewData(
      userName: results[0] as String?,
      alumniCount: counts.alumni,
      jobsCount: counts.jobs,
      announcementCount: counts.announcements,
      jobs: results[2] as List<JobPost>,
      announcements: results[3] as List<AnnouncementItem>,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_OverviewData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _ErrorState(message: 'Could not load dashboard data.');
        }

        final data = snapshot.data!;
        return ListView(
          children: [
            _HeroCard(
              name: data.userName,
              alumniCount: data.alumniCount,
              jobsCount: data.jobsCount,
              announcementCount: data.announcementCount,
            ),
            const SizedBox(height: 16),
            _SectionHeader(title: 'Latest Jobs'),
            const SizedBox(height: 8),
            if (data.jobs.isEmpty)
              const _EmptyState(message: 'No jobs yet.')
            else
              ...data.jobs.map((job) => _JobTile(job: job)),
            const SizedBox(height: 12),
            _SectionHeader(title: 'Latest Announcements'),
            const SizedBox(height: 8),
            if (data.announcements.isEmpty)
              const _EmptyState(message: 'No announcements yet.')
            else
              ...data.announcements.map(
                (item) => _AnnouncementTile(item: item),
              ),
          ],
        );
      },
    );
  }
}

class _DirectoryTab extends StatefulWidget {
  const _DirectoryTab({required this.repository, required this.refreshSeed});

  final MvpRepository repository;
  final int refreshSeed;

  @override
  State<_DirectoryTab> createState() => _DirectoryTabState();
}

class _DirectoryTabState extends State<_DirectoryTab> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  late Future<List<AlumniProfile>> _future;
  late Future<DirectoryFilterOptions> _filtersFuture;
  // ignore: prefer_final_fields — reassigned when search is re-enabled
  String _query = '';
  String? _selectedBatch;
  String? _selectedCompany;
  String? _selectedCountry;

  @override
  void initState() {
    super.initState();
    _filtersFuture = widget.repository.fetchDirectoryFilterOptions();
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant _DirectoryTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSeed != widget.refreshSeed) {
      _filtersFuture = widget.repository.fetchDirectoryFilterOptions();
      _future = _load(query: _query);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<List<AlumniProfile>> _load({String query = ''}) {
    return widget.repository.fetchAlumni(
      query: query,
      batch: _selectedBatch,
      company: _selectedCompany,
      country: _selectedCountry,
      limit: 120,
    );
  }

  // Search temporarily disabled
  // void _onSearchChanged(String value) {
  //   _debounce?.cancel();
  //   _debounce = Timer(const Duration(milliseconds: 320), () {
  //     if (!mounted) return;
  //     setState(() {
  //       _query = value.trim();
  //       _future = _load(query: _query);
  //     });
  //   });
  // }

  void _onBatchChanged(String? value) {
    setState(() {
      _selectedBatch = value;
      _future = _load(query: _query);
    });
  }

  void _onCompanyChanged(String? value) {
    setState(() {
      _selectedCompany = value;
      _future = _load(query: _query);
    });
  }

  void _onCountryChanged(String? value) {
    setState(() {
      _selectedCountry = value;
      _future = _load(query: _query);
    });
  }

  void _clearFilters() {
    setState(() {
      _selectedBatch = null;
      _selectedCompany = null;
      _selectedCountry = null;
      _future = _load(query: _query);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search bar temporarily disabled — text search needs PostgREST fix
        // TextField(
        //   controller: _searchController,
        //   onChanged: _onSearchChanged,
        //   decoration: InputDecoration(
        //     hintText: 'Search by name or department',
        //     prefixIcon: const Icon(Icons.search, color: AppColors.stone),
        //     suffixIcon: _query.isEmpty
        //         ? null
        //         : IconButton(
        //             icon: const Icon(Icons.clear, color: AppColors.stone),
        //             onPressed: () {
        //               _searchController.clear();
        //               setState(() {
        //                 _query = '';
        //                 _future = _load();
        //               });
        //             },
        //           ),
        //   ),
        // ),
        // const SizedBox(height: 12),
        FutureBuilder<DirectoryFilterOptions>(
          future: _filtersFuture,
          builder: (context, snapshot) {
            final options = snapshot.data;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterDropdown(
                  label: 'Batch',
                  value: _selectedBatch,
                  items: options?.batches ?? const [],
                  onChanged: _onBatchChanged,
                ),
                _FilterDropdown(
                  label: 'Company',
                  value: _selectedCompany,
                  items: options?.companies ?? const [],
                  onChanged: _onCompanyChanged,
                ),
                _FilterDropdown(
                  label: 'Country',
                  value: _selectedCountry,
                  items: options?.countries ?? const [],
                  onChanged: _onCountryChanged,
                ),
                TextButton.icon(
                  onPressed: _clearFilters,
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                  label: const Text('Clear'),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        Expanded(
          child: FutureBuilder<List<AlumniProfile>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return const _ErrorState(
                  message: 'Could not load alumni directory.',
                );
              }

              final items = snapshot.data ?? const [];
              if (items.isEmpty) {
                return const _EmptyState(
                  message: 'No alumni found for this search.',
                );
              }

              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final alumni = items[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.lightGray,
                            child: Text(
                              _initialOf(alumni.fullName),
                              style: const TextStyle(
                                color: AppColors.nearBlack,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  alumni.fullName,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  alumni.subtitle,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(text: alumni.email),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Email copied')),
                                    );
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        alumni.email,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(color: AppColors.stone),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.copy,
                                        size: 14,
                                        color: AppColors.stone,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _JobsTab extends StatefulWidget {
  const _JobsTab({required this.repository, required this.refreshSeed});

  final MvpRepository repository;
  final int refreshSeed;

  @override
  State<_JobsTab> createState() => _JobsTabState();
}

class _JobsTabState extends State<_JobsTab> {
  bool _loading = true;
  String? _error;
  List<JobPost> _jobs = const [];
  Set<int> _savedJobIds = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant _JobsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSeed != widget.refreshSeed) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<dynamic>([
        widget.repository.fetchJobs(limit: 100),
        widget.repository.fetchSavedJobIds(),
      ]);
      if (!mounted) return;
      setState(() {
        _jobs = results[0] as List<JobPost>;
        _savedJobIds = results[1] as Set<int>;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load jobs.';
      });
    }
  }

  Future<void> _openApplyLink(JobPost job) async {
    final rawUrl = job.applicationUrl?.trim();
    if (rawUrl == null || rawUrl.isEmpty) {
      _showMessage('No application link for this job.');
      return;
    }

    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      _showMessage('Invalid application link.');
      return;
    }

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      _showMessage('Could not open application link.');
    }
  }

  Future<void> _toggleSave(JobPost job) async {
    final isSaved = _savedJobIds.contains(job.id);
    setState(() {
      if (isSaved) {
        _savedJobIds = {..._savedJobIds}..remove(job.id);
      } else {
        _savedJobIds = {..._savedJobIds, job.id};
      }
    });

    try {
      if (isSaved) {
        await widget.repository.unsaveJob(job.id);
      } else {
        await widget.repository.saveJob(job.id);
      }
      if (!mounted) return;
      _showMessage(isSaved ? 'Removed from saved.' : 'Saved.');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (isSaved) {
          _savedJobIds = {..._savedJobIds, job.id};
        } else {
          _savedJobIds = {..._savedJobIds}..remove(job.id);
        }
      });
      _showMessage('Could not update saved jobs.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _ErrorState(message: _error!);
    }
    if (_jobs.isEmpty) {
      return const _EmptyState(message: 'No jobs posted yet.');
    }

    return ListView(
      children: _jobs
          .map(
            (job) => _JobTile(
              job: job,
              isSaved: _savedJobIds.contains(job.id),
              onApply: () => _openApplyLink(job),
              onToggleSave: () => _toggleSave(job),
            ),
          )
          .toList(),
    );
  }
}

class _AnnouncementsTab extends StatefulWidget {
  const _AnnouncementsTab({
    required this.repository,
    required this.refreshSeed,
  });

  final MvpRepository repository;
  final int refreshSeed;

  @override
  State<_AnnouncementsTab> createState() => _AnnouncementsTabState();
}

class _AnnouncementsTabState extends State<_AnnouncementsTab> {
  late Future<List<AnnouncementItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.fetchAnnouncements(limit: 100);
  }

  @override
  void didUpdateWidget(covariant _AnnouncementsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSeed != widget.refreshSeed) {
      _future = widget.repository.fetchAnnouncements(limit: 100);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<AnnouncementItem>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const _ErrorState(message: 'Could not load announcements.');
        }

        final announcements = snapshot.data ?? const [];
        if (announcements.isEmpty) {
          return const _EmptyState(message: 'No announcements yet.');
        }

        return ListView(
          children: announcements
              .map((item) => _AnnouncementTile(item: item))
              .toList(),
        );
      },
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    this.name,
    required this.alumniCount,
    required this.jobsCount,
    required this.announcementCount,
  });

  final String? name;
  final int alumniCount;
  final int jobsCount;
  final int announcementCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome${name?.trim().isNotEmpty == true ? ' $name' : ''}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'MVP running with live Supabase data.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.stone,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _StatChip(label: 'Alumni', value: alumniCount.toString()),
              _StatChip(label: 'Jobs', value: jobsCount.toString()),
              _StatChip(label: 'Notices', value: announcementCount.toString()),
            ],
          ),
        ],
      ),
    );
  }
}

class _JobTile extends StatelessWidget {
  const _JobTile({
    required this.job,
    this.isSaved = false,
    this.onApply,
    this.onToggleSave,
  });

  final JobPost job;
  final bool isSaved;
  final VoidCallback? onApply;
  final VoidCallback? onToggleSave;

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      job.company,
      if (job.location != null && job.location!.trim().isNotEmpty)
        job.location!,
      if (job.deadline != null) 'Deadline: ${_formatDate(job.deadline!)}',
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.snow,
          child: const Icon(
            Icons.work_outline,
            color: AppColors.stone,
            size: 20,
          ),
        ),
        title: Text(
          job.title,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        subtitle: Text(
          subtitleParts.join(' • '),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: onApply == null && onToggleSave == null
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onApply != null)
                    IconButton(
                      tooltip: 'Apply',
                      onPressed: onApply,
                      icon: const Icon(Icons.open_in_new, size: 20),
                    ),
                  if (onToggleSave != null)
                    IconButton(
                      tooltip: isSaved ? 'Unsave' : 'Save',
                      onPressed: onToggleSave,
                      icon: Icon(
                        isSaved ? Icons.bookmark : Icons.bookmark_border,
                        size: 20,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _AnnouncementTile extends StatelessWidget {
  const _AnnouncementTile({required this.item});

  final AnnouncementItem item;

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      item.details,
      if (item.eventLocation != null && item.eventLocation!.trim().isNotEmpty)
        item.eventLocation!,
      if (item.eventDate != null) _formatDate(item.eventDate!),
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.snow,
          child: const Icon(
            Icons.campaign_outlined,
            color: AppColors.stone,
            size: 20,
          ),
        ),
        title: Text(
          item.title,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        subtitle: Text(
          subtitleParts.join(' • '),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge,
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        key: ValueKey<String?>('$label::$value'),
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
        ),
        items: [
          const DropdownMenuItem<String>(
            value: null,
            child: Text('All', style: TextStyle(color: AppColors.stone)),
          ),
          ...items.map(
            (item) => DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            ),
          ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.stone,
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: AppColors.stone,
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9999),
        color: AppColors.snow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.pureBlack,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: AppColors.stone),
          ),
        ],
      ),
    );
  }
}

class _OverviewData {
  const _OverviewData({
    required this.userName,
    required this.alumniCount,
    required this.jobsCount,
    required this.announcementCount,
    required this.jobs,
    required this.announcements,
  });

  final String? userName;
  final int alumniCount;
  final int jobsCount;
  final int announcementCount;
  final List<JobPost> jobs;
  final List<AnnouncementItem> announcements;
}

String _initialOf(String fullName) {
  final trimmed = fullName.trim();
  if (trimmed.isEmpty) return '?';
  return trimmed[0].toUpperCase();
}

String _formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final local = date.toLocal();
  return '${local.day} ${months[local.month - 1]} ${local.year}';
}
