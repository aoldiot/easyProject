class Organization {
  final String id;
  final String name;
  final String? description;
  final bool isActive;
  final String userId; // 创建者ID
  final DateTime createdAt;
  final DateTime updatedAt;

  const Organization({
    required this.id,
    required this.name,
    this.description,
    this.isActive = true,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
  });

  Organization copyWith({
    String? id,
    String? name,
    String? description,
    bool? isActive,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Organization(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Create Organization from Manifest API response
  factory Organization.fromMap(Map<String, dynamic> data) {
    return Organization(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      description: data['description'],
      isActive: data['isActive'] ?? true,
      userId: data['usersId'] ?? '',
      createdAt: DateTime.parse(data['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(data['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  // Convert Organization to Manifest API format
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'isActive': isActive,
      'userId': userId,
    };
  }

  @override
  String toString() {
    return 'Organization(id: $id, name: $name, description: $description)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Organization && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
