import 'package:connect_b/features/home/data/models/alumni_profile.dart';
import 'package:connect_b/features/home/data/models/announcement_item.dart';
import 'package:connect_b/features/home/data/models/job_post.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MvpRepository {
  MvpRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<String?> fetchCurrentUserName() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return null;
    }

    final profile = await _client
        .from('profiles')
        .select('full_name')
        .eq('id', user.id)
        .maybeSingle();

    return profile?['full_name']?.toString();
  }

  Future<({int alumni, int jobs, int announcements})> fetchCounts() async {
    final alumniCount = await _client
        .from('profiles')
        .count()
        .eq('role', 'alumni');
    final jobsCount = await _client.from('jobs').count();
    final announcementCount = await _client.from('announcements').count();

    return (
      alumni: alumniCount,
      jobs: jobsCount,
      announcements: announcementCount,
    );
  }

  Future<List<AlumniProfile>> fetchAlumni({
    String query = '',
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
      request = request.or('full_name.ilike.%$safe%,department.ilike.%$safe%');
    }

    final response = await request.order('full_name').limit(limit);
    return (response as List<dynamic>)
        .map((item) => AlumniProfile.fromMap(item as Map<String, dynamic>))
        .toList();
  }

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

  String _safePattern(String input) {
    return input
        .replaceAll(',', ' ')
        .replaceAll('(', '')
        .replaceAll(')', '')
        .replaceAll('%', '')
        .replaceAll('*', '');
  }
}
