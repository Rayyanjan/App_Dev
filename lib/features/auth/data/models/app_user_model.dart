import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/app_user.dart';

import '../../../../core/utils/text_format.dart';

class AppUserModel extends AppUser {
  const AppUserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.role,
    super.phone,
    super.photoUrl,
  });

    factory AppUserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUserModel(
      id: doc.id,
      name: titleCase(data['name'] as String? ?? ''),
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String?,
      photoUrl: data['photoUrl'] as String?,
      role: data['role'] == 'owner' ? UserRole.owner : UserRole.player,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'photoUrl': photoUrl,
        'role': role.name,
      };
}