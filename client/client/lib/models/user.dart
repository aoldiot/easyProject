class User {
  final String id;
  final String name;
  final String phone;
  final String password;
  final String? departmentId;
  final String? avatar;
  final String? email;
  final String? role;
  final bool isActive;
  final String defaultTenantId; // 用户默认租户ID，等于用户ID
  final String? currentOrganizationId; // 用户当前选择的组织ID
  final DateTime createTime;
  final DateTime updateTime;

  User({
    required this.id,
    required this.name,
    required this.phone,
    required this.password,
    this.departmentId,
    this.avatar,
    this.email,
    this.role,
    this.isActive = true,
    required this.defaultTenantId,
    this.currentOrganizationId,
    required this.createTime,
    required this.updateTime,
  });

  User copyWith({
    String? id,
    String? name,
    String? phone,
    String? password,
    String? departmentId,
    String? avatar,
    String? email,
    String? role,
    bool? isActive,
    String? defaultTenantId,
    String? currentOrganizationId,
    DateTime? createTime,
    DateTime? updateTime,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      departmentId: departmentId ?? this.departmentId,
      avatar: avatar ?? this.avatar,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      defaultTenantId: defaultTenantId ?? this.defaultTenantId,
      currentOrganizationId: currentOrganizationId ?? this.currentOrganizationId,
      createTime: createTime ?? this.createTime,
      updateTime: updateTime ?? this.updateTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'password': password,
      'departmentId': departmentId,
      'avatar': avatar,
      'email': email,
      'role': role,
      'isActive': isActive,
      'defaultTenantId': defaultTenantId,
      'currentOrganizationId': currentOrganizationId,
      'createTime': createTime.toIso8601String(),
      'updateTime': updateTime.toIso8601String(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      password: json['password'],
      departmentId: json['departmentId'],
      avatar: json['avatar'],
      email: json['email'],
      role: json['role'],
      isActive: json['isActive'] ?? true,
      defaultTenantId: json['defaultTenantId'] ?? json['id'], // 默认使用用户ID作为租户ID
      currentOrganizationId: json['currentOrganizationId'],
      createTime: DateTime.parse(json['createTime']),
      updateTime: DateTime.parse(json['updateTime']),
    );
  }
}
