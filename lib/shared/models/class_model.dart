import 'profile_model.dart';

class ClassModel {
  final String id;
  final String name;
  final String createdBy;
  final DateTime createdAt;
  final List<ProfileModel> teachers;
  final List<ProfileModel> students;

  const ClassModel({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.createdAt,
    this.teachers = const [],
    this.students = const [],
  });

  int get memberCount => teachers.length + students.length;

  factory ClassModel.fromJson(Map<String, dynamic> json,
      {List<ProfileModel> teachers = const [],
      List<ProfileModel> students = const []}) =>
      ClassModel(
        id: json['id'] as String,
        name: json['name'] as String,
        createdBy: json['created_by'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
        teachers: teachers,
        students: students,
      );

  ClassModel copyWith({
    String? name,
    List<ProfileModel>? teachers,
    List<ProfileModel>? students,
  }) =>
      ClassModel(
        id: id,
        name: name ?? this.name,
        createdBy: createdBy,
        createdAt: createdAt,
        teachers: teachers ?? this.teachers,
        students: students ?? this.students,
      );
}
