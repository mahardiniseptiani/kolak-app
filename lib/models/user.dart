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

  /// Salinan user dengan sebagian data diganti (dipakai setelah edit profil).
  User copyWith({
    String? name,
    String? phone,
    String? campus,
    String? boardingArea,
    String? photo,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      campus: campus ?? this.campus,
      boardingArea: boardingArea ?? this.boardingArea,
      photo: photo ?? this.photo,
    );
  }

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