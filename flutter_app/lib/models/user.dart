class User {
  final String id;
  final String email;
  final String name;
  final bool isPremium;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.isPremium = false,
  });

  // Convert User to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'isPremium': isPremium,
    };
  }

  // Create User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      isPremium: json['isPremium'] ?? false,
    );
  }

  // Create a copy with modified fields
  User copyWith({
    String? id,
    String? email,
    String? name,
    bool? isPremium,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      isPremium: isPremium ?? this.isPremium,
    );
  }
}
