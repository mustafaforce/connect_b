import 'package:connect_b/features/home/data/models/alumni_profile.dart';
import 'package:connect_b/features/home/data/models/announcement_item.dart';
import 'package:connect_b/features/home/data/models/job_post.dart';
import 'package:connect_b/features/profile/data/models/app_profile.dart';

class MvpRepository {
  Future<void> _simulateLatency() {
    return Future<void>.delayed(const Duration(milliseconds: 220));
  }

  Future<String?> fetchCurrentUserName() async {
    await _simulateLatency();
    return _currentProfile.fullName;
  }

  Future<({int alumni, int jobs, int announcements})> fetchCounts() async {
    await _simulateLatency();
    return (
      alumni: _alumni.length,
      jobs: _jobs.length,
      announcements: _announcements.length,
    );
  }

  Future<List<AlumniProfile>> fetchAlumni({
    String query = '',
    String? batch,
    String? company,
    String? country,
    int limit = 80,
  }) async {
    await _simulateLatency();

    final cleanedQuery = query.trim().toLowerCase();

    final filtered = _alumni.where((item) {
      final queryMatch =
          cleanedQuery.isEmpty ||
          item.fullName.toLowerCase().contains(cleanedQuery) ||
          (item.department?.toLowerCase().contains(cleanedQuery) ?? false);
      final batchMatch =
          batch == null || batch.trim().isEmpty || item.batch == batch;
      final companyMatch =
          company == null || company.trim().isEmpty || item.company == company;
      final countryMatch =
          country == null || country.trim().isEmpty || item.country == country;

      return queryMatch && batchMatch && companyMatch && countryMatch;
    }).toList()..sort((a, b) => a.fullName.compareTo(b.fullName));

    return filtered.take(limit).toList();
  }

  Future<DirectoryFilterOptions> fetchDirectoryFilterOptions() async {
    await _simulateLatency();

    final batches = <String>{};
    final companies = <String>{};
    final countries = <String>{};

    for (final item in _alumni) {
      if (item.batch != null && item.batch!.trim().isNotEmpty) {
        batches.add(item.batch!.trim());
      }
      if (item.company != null && item.company!.trim().isNotEmpty) {
        companies.add(item.company!.trim());
      }
      if (item.country != null && item.country!.trim().isNotEmpty) {
        countries.add(item.country!.trim());
      }
    }

    final sortedBatches = batches.toList()..sort();
    final sortedCompanies = companies.toList()..sort();
    final sortedCountries = countries.toList()..sort();

    return DirectoryFilterOptions(
      batches: sortedBatches,
      companies: sortedCompanies,
      countries: sortedCountries,
    );
  }

  Future<List<JobPost>> fetchJobs({int limit = 40}) async {
    await _simulateLatency();
    final sorted = List<JobPost>.from(_jobs)
      ..sort((a, b) {
        final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return right.compareTo(left);
      });
    return sorted.take(limit).toList();
  }

  Future<Set<int>> fetchSavedJobIds() async {
    await _simulateLatency();
    return {..._savedJobIds};
  }

  Future<void> saveJob(int jobId) async {
    await _simulateLatency();
    _savedJobIds.add(jobId);
  }

  Future<void> unsaveJob(int jobId) async {
    await _simulateLatency();
    _savedJobIds.remove(jobId);
  }

  Future<AppProfile> fetchCurrentUserProfile() async {
    await _simulateLatency();
    return _currentProfile;
  }

  Future<void> updateCurrentUserProfile({
    required String fullName,
    required String department,
    required String batch,
    String? company,
    String? country,
    String? expertise,
  }) async {
    await _simulateLatency();
    _currentProfile = AppProfile(
      id: _currentProfile.id,
      email: _currentProfile.email,
      role: _currentProfile.role,
      avatarUrl: _currentProfile.avatarUrl,
      fullName: fullName.trim(),
      department: department.trim(),
      batch: batch.trim(),
      company: _toNullable(company),
      country: _toNullable(country),
      expertise: _toNullable(expertise),
    );
  }

  Future<List<AnnouncementItem>> fetchAnnouncements({int limit = 40}) async {
    await _simulateLatency();
    final sorted = List<AnnouncementItem>.from(_announcements)
      ..sort((a, b) {
        final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return right.compareTo(left);
      });
    return sorted.take(limit).toList();
  }

  String? _toNullable(String? value) {
    final cleaned = value?.trim();
    if (cleaned == null || cleaned.isEmpty) {
      return null;
    }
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

AppProfile _currentProfile = const AppProfile(
  id: 'demo-user-1',
  email: 'anika.demo@baust.edu.bd',
  fullName: 'Anika Afrose',
  role: 'student',
  department: 'CSE',
  batch: '2020',
  company: null,
  country: 'Bangladesh',
  expertise: 'Flutter, UI Engineering',
  avatarUrl: null,
);

final Set<int> _savedJobIds = <int>{2};

const List<AlumniProfile> _alumni = [
  AlumniProfile(
    id: 'a1',
    fullName: 'Nusrat Jahan',
    email: 'nusrat@alumni.baust.edu.bd',
    role: 'alumni',
    department: 'CSE',
    batch: '2016',
    company: 'Google',
    country: 'USA',
    expertise: 'Backend Systems',
  ),
  AlumniProfile(
    id: 'a2',
    fullName: 'Rafiul Islam',
    email: 'rafiul@alumni.baust.edu.bd',
    role: 'alumni',
    department: 'EEE',
    batch: '2015',
    company: 'Tesla',
    country: 'USA',
    expertise: 'Power Electronics',
  ),
];

final List<JobPost> _jobs = [
  JobPost(
    id: 1,
    title: 'Junior Flutter Developer',
    company: 'Brain Station 23',
    location: 'Dhaka, Bangladesh',
    deadline: DateTime(2026, 5, 15),
    applicationUrl: 'https://example.com/jobs/1',
    createdAt: DateTime(2026, 4, 19),
  ),
  JobPost(
    id: 2,
    title: 'Graduate Trainee Engineer',
    company: 'Robi Axiata',
    location: 'Dhaka, Bangladesh',
    deadline: DateTime(2026, 5, 10),
    applicationUrl: 'https://example.com/jobs/2',
    createdAt: DateTime(2026, 4, 18),
  ),
];

final List<AnnouncementItem> _announcements = [
  AnnouncementItem(
    id: 1,
    title: 'Alumni Meetup 2026 Registration Open',
    details: 'Register by April 30 to secure your seat.',
    eventLocation: 'BAUST Campus',
    eventDate: DateTime(2026, 6, 7),
    createdAt: DateTime(2026, 4, 19),
  ),
  AnnouncementItem(
    id: 2,
    title: 'Hackathon Team Matching',
    details: 'Find teammate from Directory tab.',
    eventLocation: 'Online',
    eventDate: DateTime(2026, 5, 12),
    createdAt: DateTime(2026, 4, 18),
  ),
];
