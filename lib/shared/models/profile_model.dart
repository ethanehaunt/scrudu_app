enum UserRole { student, teacher, admin, superAdmin }

class ProfileModel {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? avatarUrl;
  final DateTime createdAt;
  final String themeMode;
  final bool mustChangePassword;
  final String? orgId;

  const ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
    required this.createdAt,
    this.themeMode = 'light',
    this.mustChangePassword = false,
    this.orgId,
  });

  factory ProfileModel.dummyStudent() => ProfileModel(
        id: 'student-001',
        name: 'Somen Das',
        email: 'somen.das@student.edu',
        role: UserRole.student,
        createdAt: DateTime(2024, 1, 15),
      );

  factory ProfileModel.dummyTeacher() => ProfileModel(
        id: 'teacher-001',
        name: 'Dr. Rajesh Kumar',
        email: 'rajesh.kumar@school.edu',
        role: UserRole.teacher,
        createdAt: DateTime(2023, 8, 1),
      );

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
        id: json['id'] as String,
        name: (json['name'] as String?) ?? '',
        email: (json['email'] as String?) ?? '',
        role: json['role'] == 'super_admin'
            ? UserRole.superAdmin
            : json['role'] == 'admin'
                ? UserRole.admin
                : json['role'] == 'teacher'
                    ? UserRole.teacher
                    : UserRole.student,
        avatarUrl: json['avatar_url'] as String?,
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime(2024),
        themeMode: json['theme_mode'] as String? ?? 'light',
        mustChangePassword: json['must_change_password'] as bool? ?? false,
        orgId: json['org_id'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role == UserRole.superAdmin ? 'super_admin' : role.name,
        'avatar_url': avatarUrl,
        'created_at': createdAt.toIso8601String(),
        'theme_mode': themeMode,
        'must_change_password': mustChangePassword,
        'org_id': orgId,
      };

  ProfileModel copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? avatarUrl,
    DateTime? createdAt,
    String? themeMode,
    bool? mustChangePassword,
    String? orgId,
  }) =>
      ProfileModel(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        role: role ?? this.role,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        createdAt: createdAt ?? this.createdAt,
        themeMode: themeMode ?? this.themeMode,
        mustChangePassword: mustChangePassword ?? this.mustChangePassword,
        orgId: orgId ?? this.orgId,
      );
}
