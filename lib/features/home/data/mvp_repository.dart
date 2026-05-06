import 'package:connect_b/features/chat/data/models/message.dart';
import 'package:connect_b/features/home/data/models/alumni_profile.dart';
import 'package:connect_b/features/home/data/models/announcement_item.dart';
import 'package:connect_b/features/home/data/models/job_post.dart';
import 'package:connect_b/features/profile/data/models/app_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MvpRepository {
  MvpRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String get _currentUserId {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw AuthException('No authenticated user.');
    }
    return user.id;
  }

  // ── Auth / Role ──────────────────────────────────────────────

  Future<String?> fetchCurrentUserRole() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    final profile = await _client
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();
    return profile?['role']?.toString();
  }

  Future<String?> fetchCurrentUserName() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    final profile = await _client
        .from('profiles')
        .select('full_name')
        .eq('id', user.id)
        .maybeSingle();
    return profile?['full_name']?.toString();
  }

  // ── Stats ────────────────────────────────────────────────────

  Future<({int totalUsers, int alumni, int jobs, int announcements})>
      fetchCounts() async {
    final totalUsers = await _client.from('profiles').count();
    final alumniCount = await _client
        .from('profiles')
        .count()
        .eq('role', 'alumni');
    final jobsCount = await _client.from('jobs').count();
    final announcementCount = await _client.from('announcements').count();

    return (
      totalUsers: totalUsers,
      alumni: alumniCount,
      jobs: jobsCount,
      announcements: announcementCount,
    );
  }

  // ── Alumni Directory ─────────────────────────────────────────

  Future<List<AlumniProfile>> fetchAlumni({
    String query = '',
    String? batch,
    String? company,
    String? country,
    int limit = 80,
  }) async {
    var request = _client
        .from('profiles')
        .select(
          'id, full_name, email, role, department, batch, company, country, expertise, avatar_url',
        )
        .eq('role', 'alumni');

    final cleanedQuery = query.trim();
    if (cleanedQuery.isNotEmpty) {
      final safe = _safePattern(cleanedQuery);
      request = request.or('full_name.ilike.*$safe*,department.ilike.*$safe*');
    }
    if (batch != null && batch.trim().isNotEmpty) {
      request = request.eq('batch', batch.trim());
    }
    if (company != null && company.trim().isNotEmpty) {
      request = request.eq('company', company.trim());
    }
    if (country != null && country.trim().isNotEmpty) {
      request = request.eq('country', country.trim());
    }

    final response = await request.order('full_name').limit(limit);
    return (response as List<dynamic>)
        .map((item) => AlumniProfile.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<DirectoryFilterOptions> fetchDirectoryFilterOptions() async {
    final response = await _client
        .from('profiles')
        .select('batch, company, country')
        .eq('role', 'alumni')
        .limit(600);

    final batches = <String>{};
    final companies = <String>{};
    final countries = <String>{};

    for (final item in response as List<dynamic>) {
      final map = item as Map<String, dynamic>;
      final batch = map['batch']?.toString().trim();
      final company = map['company']?.toString().trim();
      final country = map['country']?.toString().trim();
      if (batch != null && batch.isNotEmpty) batches.add(batch);
      if (company != null && company.isNotEmpty) companies.add(company);
      if (country != null && country.isNotEmpty) countries.add(country);
    }

    return DirectoryFilterOptions(
      batches: batches.toList()..sort(),
      companies: companies.toList()..sort(),
      countries: countries.toList()..sort(),
    );
  }

  // ── Jobs ─────────────────────────────────────────────────────

  Future<List<JobPost>> fetchJobs({int limit = 40}) async {
    final response = await _client
        .from('jobs')
        .select(
          'id, title, company, location, deadline, application_url, created_at',
        )
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List<dynamic>)
        .map((item) => JobPost.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<Set<int>> fetchSavedJobIds() async {
    final userId = _currentUserId;
    final response = await _client
        .from('saved_jobs')
        .select('job_id')
        .eq('user_id', userId);

    return (response as List<dynamic>)
        .map((item) => (item as Map<String, dynamic>)['job_id'] as num)
        .map((id) => id.toInt())
        .toSet();
  }

  Future<void> saveJob(int jobId) async {
    final userId = _currentUserId;
    await _client.from('saved_jobs').upsert({
      'user_id': userId,
      'job_id': jobId,
    });
  }

  Future<void> unsaveJob(int jobId) async {
    final userId = _currentUserId;
    await _client
        .from('saved_jobs')
        .delete()
        .eq('user_id', userId)
        .eq('job_id', jobId);
  }

  // ── Announcements (read) ─────────────────────────────────────

  Future<List<AnnouncementItem>> fetchAnnouncements({int limit = 40}) async {
    final response = await _client
        .from('announcements')
        .select('id, title, details, event_location, event_date, created_at')
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List<dynamic>)
        .map((item) => AnnouncementItem.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  // ── Jobs (admin CRUD) ────────────────────────────────────────

  Future<void> createJob({
    required String title,
    required String company,
    String? location,
    DateTime? deadline,
    String? applicationUrl,
  }) async {
    await _client.from('jobs').insert({
      'title': title.trim(),
      'company': company.trim(),
      'location': _toNullable(location),
      'deadline': deadline?.toIso8601String().split('T').first,
      'application_url': _toNullable(applicationUrl),
      'posted_by': _currentUserId,
    });
  }

  Future<void> updateJob({
    required int id,
    required String title,
    required String company,
    String? location,
    DateTime? deadline,
    String? applicationUrl,
  }) async {
    await _client.from('jobs').update({
      'title': title.trim(),
      'company': company.trim(),
      'location': _toNullable(location),
      'deadline': deadline?.toIso8601String().split('T').first,
      'application_url': _toNullable(applicationUrl),
    }).eq('id', id);
  }

  Future<void> deleteJob(int id) async {
    await _client.from('jobs').delete().eq('id', id);
  }

  // ── Announcements (admin CRUD) ───────────────────────────────

  Future<void> createAnnouncement({
    required String title,
    required String details,
    String? eventLocation,
    DateTime? eventDate,
  }) async {
    await _client.from('announcements').insert({
      'title': title.trim(),
      'details': details.trim(),
      'event_location': _toNullable(eventLocation),
      'event_date': eventDate?.toIso8601String().split('T').first,
      'created_by': _currentUserId,
    });
  }

  Future<void> updateAnnouncement({
    required int id,
    required String title,
    required String details,
    String? eventLocation,
    DateTime? eventDate,
  }) async {
    await _client.from('announcements').update({
      'title': title.trim(),
      'details': details.trim(),
      'event_location': _toNullable(eventLocation),
      'event_date': eventDate?.toIso8601String().split('T').first,
    }).eq('id', id);
  }

  Future<void> deleteAnnouncement(int id) async {
    await _client.from('announcements').delete().eq('id', id);
  }

  // ── Profile / User Management ────────────────────────────────

  Future<AppProfile> fetchCurrentUserProfile() async {
    final profile = await _client
        .from('profiles')
        .select(
          'id, email, full_name, role, department, batch, company, country, expertise, avatar_url',
        )
        .eq('id', _currentUserId)
        .single();

    return AppProfile.fromMap(profile);
  }

  Future<void> updateCurrentUserProfile({
    required String fullName,
    required String department,
    required String batch,
    String? company,
    String? country,
    String? expertise,
  }) async {
    await _client
        .from('profiles')
        .update({
          'full_name': fullName.trim(),
          'department': department.trim(),
          'batch': batch.trim(),
          'company': _toNullable(company),
          'country': _toNullable(country),
          'expertise': _toNullable(expertise),
        })
        .eq('id', _currentUserId);
  }

  // ── All Profiles (admin) ─────────────────────────────────────

  Future<List<AppProfile>> fetchAllProfiles() async {
    final response = await _client
        .from('profiles')
        .select(
          'id, email, full_name, role, department, batch, company, country, expertise, avatar_url',
        )
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((item) => AppProfile.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  // ── Chat ──────────────────────────────────────────────────────

  Future<List<ChatPartner>> searchUsers({
    String query = '',
    int limit = 30,
  }) async {
    final cleaned = query.trim().toLowerCase();
    var req = _client
        .from('profiles')
        .select('id, full_name, email')
        .neq('id', _currentUserId);

    if (cleaned.isNotEmpty) {
      final safe = _safePattern(cleaned);
      req = req.or('email.ilike.%$safe%,full_name.ilike.%$safe%');
    }

    final response = await req.order('full_name').limit(limit);
    return (response as List<dynamic>)
        .map((r) => ChatPartner.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  Future<List<Message>> fetchMessages({
    required String partnerId,
    int limit = 60,
  }) async {
    final myId = _currentUserId;
    final response = await _client
        .from('messages')
        .select('id, sender_id, receiver_id, content, created_at')
        .or(
          'sender_id.eq.$myId,receiver_id.eq.$myId',
        )
        .or(
          'sender_id.eq.$partnerId,receiver_id.eq.$partnerId',
        )
        .order('created_at', ascending: true)
        .limit(limit);

    return (response as List<dynamic>)
        .map((r) => Message.fromMap(r as Map<String, dynamic>))
        .toList();
  }

  Future<Message> sendMessage({
    required String receiverId,
    required String content,
  }) async {
    final data = await _client.from('messages').insert({
      'sender_id': _currentUserId,
      'receiver_id': receiverId,
      'content': content.trim(),
    }).select('id, sender_id, receiver_id, content, created_at').single();

    return Message.fromMap(data);
  }

  Future<List<({
    ChatPartner partner,
    Message lastMessage,
    int messageCount,
  })>> fetchConversations() async {
    final myId = _currentUserId;
    final response = await _client
        .from('messages')
        .select(
          'id, sender_id, receiver_id, content, created_at',
        )
        .or('sender_id.eq.$myId,receiver_id.eq.$myId')
        .order('created_at', ascending: false)
        .limit(200);

    final messages = (response as List<dynamic>)
        .map((r) => Message.fromMap(r as Map<String, dynamic>))
        .toList();

    if (messages.isEmpty) return const [];

    // Group by partner ID and find last message
    final Map<String, List<Message>> grouped = {};
    for (final msg in messages) {
      final partnerId = msg.senderId == myId ? msg.receiverId : msg.senderId;
      grouped.putIfAbsent(partnerId, () => []).add(msg);
    }

    // Fetch partner profiles
    final partnerIds = grouped.keys.toList();
    final profileResponse = await _client
        .from('profiles')
        .select('id, full_name, email')
        .inFilter('id', partnerIds);

    final profiles = (profileResponse as List<dynamic>)
        .map((r) => ChatPartner.fromMap(r as Map<String, dynamic>))
        .toList();

    final profileMap = {for (final p in profiles) p.id: p};

    final conversations = <({
      ChatPartner partner,
      Message lastMessage,
      int messageCount,
    })>[];

    for (final entry in grouped.entries) {
      final partner = profileMap[entry.key];
      if (partner == null) continue;
      final msgs = entry.value;
      conversations.add((
        partner: partner,
        lastMessage: msgs.first, // most recent (descending order)
        messageCount: msgs.length,
      ));
    }

    // Sort by most recent message
    conversations.sort(
      (a, b) => b.lastMessage.createdAt.compareTo(a.lastMessage.createdAt),
    );

    return conversations;
  }

  // ── Helpers ──────────────────────────────────────────────────

  String _safePattern(String input) {
    return input
        .replaceAll(',', ' ')
        .replaceAll('(', '')
        .replaceAll(')', '')
        .replaceAll('%', '')
        .replaceAll('*', '');
  }

  String? _toNullable(String? value) {
    final cleaned = value?.trim();
    if (cleaned == null || cleaned.isEmpty) return null;
    return cleaned;
  }
}

class DirectoryFilterOptions {
  const DirectoryFilterOptions({
    required this.batches,
    required this.companies,
    required this.countries,
  });

  final List<String> batches;
  final List<String> companies;
  final List<String> countries;
}
