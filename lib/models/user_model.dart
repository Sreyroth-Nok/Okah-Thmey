class User {
  final int id;
  final String name;
  final String email;
  final String password;
  final String role;
  final String phone;
  final String profileImage;
  final String headline;
  final String location;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    required this.phone,
    required this.profileImage,
    this.headline = '',
    this.location = '',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      password: json['password'],
      role: json['role'],
      phone: json['phone'],
      profileImage: json['profile_image'],
      headline: json['headline'] ?? '',
      location: json['location'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'phone': phone,
      'profile_image': profileImage,
      'headline': headline,
      'location': location,
    };
  }
}
