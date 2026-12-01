class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? campus;
  final String? boardingArea;
  final String? photo;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.campus,
    this.boardingArea,
    this.photo,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      campus: json['campus'] as String?,
      boardingArea: json['boarding_area'] as String?,
      photo: json['photo'] as String?,
    );
  }
}