class UserResModel {
  final String? accessToken;
  final User? user;

  UserResModel({required this.accessToken, required this.user});

  factory UserResModel.fromJson(Map<String, dynamic> json) {
    return UserResModel(
      accessToken: json['access_token'] as String?,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'user': user?.toJson(),
  };
}

class User {
  final int? id;
  final String? username;
  final String? fullname;
  final String? email;
  final String? picture;
  final String? phoneNumber;
  final String? sex;
  final String? dob;
  final String? createdAt;
  final String? updatedAt;

  User({
    this.id,
    this.username,
    this.fullname,
    this.email,
    this.picture,
    this.phoneNumber,
    this.sex,
    this.dob,
    this.createdAt,
    this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int?,
      username: json['username'] as String?,
      fullname: json['fullname'] as String?,
      email: json['email'] as String?,
      picture: json['picture'] as String?,
      phoneNumber: json['phone_number'] as String?,
      sex: json['sex'] as String?,
      dob: json['dob'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'fullname': fullname,
    'email': email,
    'picture': picture,
    'phone_number': phoneNumber,
    'sex': sex,
    'dob': dob,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}
