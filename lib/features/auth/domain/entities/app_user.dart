import 'package:equatable/equatable.dart';

enum UserRole { player, owner }

class AppUser extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? photoUrl;
  final UserRole role;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.photoUrl,
  });

  bool get isOwner => role == UserRole.owner;

  @override
  List<Object?> get props => [id, name, email, phone, photoUrl, role];
}