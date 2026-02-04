class Service {
  final int id;
  final String name;
  final String prefix;
  final int digitCount;
  final bool isActive;
  final String? iconPath;
  final DateTime createdAt;

  Service({
    required this.id,
    required this.name,
    required this.prefix,
    required this.digitCount,
    required this.isActive,
    this.iconPath,
    required this.createdAt,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'],
      prefix: json['prefix'],
      digitCount: json['digit_count'],
      isActive: json['is_active'],
      iconPath: json['icon_path'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'prefix': prefix,
      'digit_count': digitCount,
      'is_active': isActive,
      'icon_path': iconPath,
      'created_at': createdAt.toIso8601String(),
    };
  }
}