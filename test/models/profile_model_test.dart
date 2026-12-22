import 'package:flutter_test/flutter_test.dart';
import 'package:scrudu/shared/models/profile_model.dart';

void main() {
  group('ProfileModel', () {
    final baseJson = {
      'id': 'uid-123',
      'name': 'Ananya Singh',
      'email': 'ananya@school.edu',
      'role': 'student',
      'avatar_url': null,
      'created_at': '2024-03-01T10:00:00.000Z',
    };

    test('fromJson parses all fields correctly', () {
      final model = ProfileModel.fromJson(baseJson);
      expect(model.id, 'uid-123');
      expect(model.name, 'Ananya Singh');
      expect(model.email, 'ananya@school.edu');
      expect(model.role, UserRole.student);
      expect(model.avatarUrl, isNull);
      expect(model.createdAt, DateTime.parse('2024-03-01T10:00:00.000Z'));
    });

    test('fromJson maps teacher role correctly', () {
      final model = ProfileModel.fromJson({...baseJson, 'role': 'teacher'});
      expect(model.role, UserRole.teacher);
    });

    test('fromJson maps admin role correctly', () {
      final model = ProfileModel.fromJson({...baseJson, 'role': 'admin'});
      expect(model.role, UserRole.admin);
    });

    test('fromJson defaults unknown role to student', () {
      final model = ProfileModel.fromJson({...baseJson, 'role': 'moderator'});
      expect(model.role, UserRole.student);
    });

    test('toJson round-trips all fields', () {
      final model = ProfileModel.fromJson(baseJson);
      final json = model.toJson();
      expect(json['id'], 'uid-123');
      expect(json['name'], 'Ananya Singh');
      expect(json['email'], 'ananya@school.edu');
      expect(json['role'], 'student');
      expect(json['avatar_url'], isNull);
      expect(json['created_at'], '2024-03-01T10:00:00.000Z');
    });

    test('round-trip fromJson → toJson → fromJson is stable', () {
      final original = ProfileModel.fromJson(baseJson);
      final copy = ProfileModel.fromJson(original.toJson());
      expect(copy.id, original.id);
      expect(copy.name, original.name);
      expect(copy.email, original.email);
      expect(copy.role, original.role);
      expect(copy.createdAt, original.createdAt);
    });

    test('copyWith changes only specified fields', () {
      final model = ProfileModel.fromJson(baseJson);
      final updated = model.copyWith(name: 'Priya Sharma', role: UserRole.teacher);
      expect(updated.name, 'Priya Sharma');
      expect(updated.role, UserRole.teacher);
      expect(updated.id, model.id);
      expect(updated.email, model.email);
    });

    test('toJson role field matches enum name', () {
      final teacher = ProfileModel.fromJson({...baseJson, 'role': 'teacher'});
      expect(teacher.toJson()['role'], 'teacher');
      final student = ProfileModel.fromJson(baseJson);
      expect(student.toJson()['role'], 'student');
    });
  });
}
