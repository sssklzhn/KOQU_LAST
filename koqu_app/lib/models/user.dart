class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final Map<String, dynamic>? readingProgress;
  final int readingStats;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.readingProgress,
    this.readingStats = 0,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
      readingProgress: json['readingProgress'],
      readingStats: json['readingStats'] ?? 0,
    );
  }
}