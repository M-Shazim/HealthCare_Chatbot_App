import 'package:hive/hive.dart';
part 'user_profile.g.dart'; // Generated adapter

@HiveType(typeId: 0) // Unique ID for Hive type
class UserProfile {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String username;

  @HiveField(2)
  final String email;

  @HiveField(3)
  final String? firstName;

  @HiveField(4)
  final String? lastName;

  @HiveField(5)
  final String? bio;

  @HiveField(6)
  final int? age;

  @HiveField(7)
  final String? gender;

  @HiveField(8)
  final String? phone;

  @HiveField(9)
  final String? location;

  UserProfile({
    required this.id,
    required this.username,
    required this.email,
    this.firstName,
    this.lastName,
    this.bio,
    this.age,
    this.gender,
    this.phone,
    this.location,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      bio: json['bio'],
      age: json['age'] != null ? int.tryParse(json['age'].toString()) : null,
      gender: json['gender'],
      phone: json['phone'],
      location: json['location'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'bio': bio,
      'age': age,
      'gender': gender,
      'phone': phone,
      'location': location,
    };
  }
}



