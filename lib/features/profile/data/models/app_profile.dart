class AppProfile {
  const AppProfile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.department,
    this.batch,
    this.company,
    this.country,
    this.expertise,
    this.avatarUrl,
  });

  final String id;
  final String email;
  final String fullName;
  final String role;
  final String? department;
  final String? batch;
  final String? company;
  final String? country;
  final String? expertise;
  final String? avatarUrl;

  factory AppProfile.fromMap(Map<String, dynamic> map) {
    return AppProfile(
      id: map['id'] as String,
      email: (map['email'] ?? '').toString(),
      fullName: (map['full_name'] ?? '').toString(),
      role: (map['role'] ?? '').toString(),
      department: map['department']?.toString(),
      batch: map['batch']?.toString(),
      company: map['company']?.toString(),
      country: map['country']?.toString(),
      expertise: map['expertise']?.toString(),
      avatarUrl: map['avatar_url']?.toString(),
    );
  }
}
