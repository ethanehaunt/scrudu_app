class OrganisationModel {
  final String id;
  final String name;
  final String joinCode;
  final DateTime createdAt;

  const OrganisationModel({
    required this.id,
    required this.name,
    required this.joinCode,
    required this.createdAt,
  });

  factory OrganisationModel.fromJson(Map<String, dynamic> json) =>
      OrganisationModel(
        id: json['id'] as String,
        name: json['name'] as String,
        joinCode: json['join_code'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  OrganisationModel copyWith({String? name, String? joinCode}) =>
      OrganisationModel(
        id: id,
        name: name ?? this.name,
        joinCode: joinCode ?? this.joinCode,
        createdAt: createdAt,
      );
}
