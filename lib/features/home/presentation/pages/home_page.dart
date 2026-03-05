import 'package:connect_b/app/theme/app_theme.dart';
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 840;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('BAUST Connect'),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 14),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.deepBlue,
              child: Text('A', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.softMint.withValues(alpha: 0.55), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: isDesktop ? _desktopLayout(context) : _mobileLayout(context),
        ),
      ),
      bottomNavigationBar: isDesktop
          ? null
          : NavigationBar(
              selectedIndex: 0,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.group_outlined),
                  label: 'Directory',
                ),
                NavigationDestination(
                  icon: Icon(Icons.work_outline),
                  label: 'Jobs',
                ),
                NavigationDestination(
                  icon: Icon(Icons.chat_bubble_outline),
                  label: 'Chat',
                ),
              ],
            ),
    );
  }

  Widget _desktopLayout(BuildContext context) {
    return Row(
      children: [
        NavigationRail(
          selectedIndex: 0,
          labelType: NavigationRailLabelType.all,
          destinations: const [
            NavigationRailDestination(
              icon: Icon(Icons.home_outlined),
              label: Text('Home'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.group_outlined),
              label: Text('Directory'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.work_outline),
              label: Text('Jobs'),
            ),
            NavigationRailDestination(
              icon: Icon(Icons.campaign_outlined),
              label: Text('Notice'),
            ),
          ],
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: _homeContent(context, twoColumn: true),
          ),
        ),
      ],
    );
  }

  Widget _mobileLayout(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
      child: _homeContent(context, twoColumn: false),
    );
  }

  Widget _homeContent(BuildContext context, {required bool twoColumn}) {
    if (!twoColumn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heroCard(context),
          const SizedBox(height: 16),
          _quickActions(context),
          const SizedBox(height: 16),
          _sectionTitle(context, 'Latest Announcements'),
          const SizedBox(height: 10),
          _announcementList(),
          const SizedBox(height: 16),
          _sectionTitle(context, 'Jobs & Internships'),
          const SizedBox(height: 10),
          _jobsList(),
          const SizedBox(height: 16),
          _sectionTitle(context, 'Suggested Alumni'),
          const SizedBox(height: 10),
          _alumniList(),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heroCard(context),
              const SizedBox(height: 16),
              _quickActions(context),
              const SizedBox(height: 16),
              _sectionTitle(context, 'Latest Announcements'),
              const SizedBox(height: 10),
              _announcementList(),
              const SizedBox(height: 16),
              _sectionTitle(context, 'Jobs & Internships'),
              const SizedBox(height: 10),
              _jobsList(),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle(context, 'Suggested Alumni'),
              const SizedBox(height: 10),
              _alumniList(),
              const SizedBox(height: 16),
              _sectionTitle(context, 'Connect Requests'),
              const SizedBox(height: 10),
              _requestCard(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _heroCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.deepBlue, AppColors.primaryGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome to BAUST Connect',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Connect with alumni, discover internships, and stay updated with campus announcements.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const [
              _StatChip(label: 'Alumni', value: '1.2k+'),
              _StatChip(label: 'Jobs', value: '86'),
              _StatChip(label: 'Announcements', value: '14'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickActions(BuildContext context) {
    final actions = [
      (Icons.group_outlined, 'Directory'),
      (Icons.send_outlined, 'Connect'),
      (Icons.work_outline, 'Internships'),
      (Icons.campaign_outlined, 'Announcements'),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.2,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final (icon, title) = actions[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.deepBlue.withValues(alpha: 0.12),
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {},
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: AppColors.deepBlue),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    );
  }

  Widget _announcementList() {
    final data = const [
      ('Scholarship Info Session', 'Engineering Auditorium • Tomorrow'),
      ('Alumni Meet 2026', 'Registration open now'),
      ('Workshop: CV Building', 'Department of CSE • Friday'),
    ];

    return Column(
      children: data
          .map(
            (item) => _listCard(
              icon: Icons.campaign_outlined,
              title: item.$1,
              subtitle: item.$2,
              action: 'View',
            ),
          )
          .toList(),
    );
  }

  Widget _jobsList() {
    final data = const [
      ('Software Engineer Intern', 'TechNova Ltd • Deadline: 12 Apr'),
      ('Graduate Trainee', 'FinEdge Solutions • Deadline: 18 Apr'),
    ];

    return Column(
      children: data
          .map(
            (item) => _listCard(
              icon: Icons.work_outline,
              title: item.$1,
              subtitle: item.$2,
              action: 'Save',
            ),
          )
          .toList(),
    );
  }

  Widget _alumniList() {
    final data = const [
      ('Sarah Ahmed', 'CSE 2019 • Product Designer, Pathao'),
      ('Rahim Hasan', 'EEE 2018 • Software Engineer, Samsung'),
      ('Nabila Noor', 'BBA 2020 • HR Specialist, Unilever'),
    ];

    return Column(
      children: data
          .map(
            (item) => _listCard(
              icon: Icons.person_outline,
              title: item.$1,
              subtitle: item.$2,
              action: 'Connect',
            ),
          )
          .toList(),
    );
  }

  Widget _requestCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('2 new requests', style: TextStyle(fontWeight: FontWeight.w700)),
          SizedBox(height: 6),
          Text('Review alumni connection requests and respond quickly.'),
        ],
      ),
    );
  }

  Widget _listCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String action,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.deepBlue.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.softMint,
            child: Icon(icon, color: AppColors.deepBlue, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
          TextButton(onPressed: () {}, child: Text(action)),
        ],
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
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withValues(alpha: 0.17),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}
