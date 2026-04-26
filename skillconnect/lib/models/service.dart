// SkillConnect — Service Category Model

class ServiceCategory {
  final int id;
  final String name;
  final String? description;
  final String? iconUrl;
  final String createdAt;

  ServiceCategory({
    required this.id,
    required this.name,
    this.description,
    this.iconUrl,
    required this.createdAt,
  });

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    return ServiceCategory(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      iconUrl: json['icon_url'],
      createdAt: json['created_at'],
    );
  }
}
