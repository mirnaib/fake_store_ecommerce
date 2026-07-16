class UserModel {
  final int? id;
  final String email;
  final String username;
  final String password;
  final String firstname;
  final String lastname;
  final String? phone;
  final String? token;

  UserModel({
    this.id,
    required this.email,
    required this.username,
    required this.password,
    this.firstname = '',
    this.lastname = '',
    this.phone,
    this.token,
  });

  String get fullName => '$firstname $lastname'.trim();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      email: json['email'] ?? '',
      username: json['username'] ?? '',
      password: json['password'] ?? '',
      firstname: json['name']?['firstname'] ?? '',
      lastname: json['name']?['lastname'] ?? '',
      phone: json['phone'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'password': password,
      'name': {
        'firstname': firstname,
        'lastname': lastname,
      },
      'phone': phone,
      'token': token,
    };
  }

  /// Returns a copy of this user with an attached session token.
  UserModel copyWithToken(String newToken) {
    return UserModel(
      id: id,
      email: email,
      username: username,
      password: password,
      firstname: firstname,
      lastname: lastname,
      phone: phone,
      token: newToken,
    );
  }

  /// Returns a copy of this user with the given fields overridden.
  /// Used by the Edit Profile screen to persist changes.
  UserModel copyWith({
    String? email,
    String? firstname,
    String? lastname,
    String? phone,
  }) {
    return UserModel(
      id: id,
      email: email ?? this.email,
      username: username,
      password: password,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      phone: phone ?? this.phone,
      token: token,
    );
  }
}