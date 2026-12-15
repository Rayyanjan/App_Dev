import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/app_user.dart';
import '../models/app_user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AppUserModel> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  });
  Future<AppUserModel> logIn({required String email, required String password});
  Future<void> logOut();
  Future<AppUserModel?> getCurrentUser();
  Stream<AppUserModel?> watchAuthState();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  const AuthRemoteDataSourceImpl({required this.auth, required this.firestore});

  CollectionReference<Map<String, dynamic>> get _users =>
      firestore.collection('users');

  @override
  Future<AppUserModel> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    try {
      final cred = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = cred.user!.uid;
      final model = AppUserModel(id: uid, name: name, email: email, role: role);

      await _users.doc(uid).set({
        ...model.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      await cred.user!.updateDisplayName(name);
      return model;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not save your profile.');
    }
  }

  @override
  Future<AppUserModel> logIn({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = await _profileFor(cred.user!.uid);
      if (user == null) {
        throw const AuthException('Account profile not found.');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e);
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not load your profile.');
    }
  }

  @override
  Future<void> logOut() => auth.signOut();

  @override
  Future<AppUserModel?> getCurrentUser() async {
    final firebaseUser = auth.currentUser;
    if (firebaseUser == null) return null;
    try {
      return await _profileFor(firebaseUser.uid);
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not load your profile.');
    }
  }

  @override
  Stream<AppUserModel?> watchAuthState() {
    return auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      return _profileFor(firebaseUser.uid);
    });
  }

  /// Waits briefly for users/{uid} to exist. This covers the moment right
  /// after sign up, when the auth event fires before the profile is written.
  Future<AppUserModel?> _profileFor(String uid) async {
    try {
      final doc = await _users
          .doc(uid)
          .snapshots()
          .firstWhere((snap) => snap.exists)
          .timeout(const Duration(seconds: 5));
      return AppUserModel.fromFirestore(doc);
    } on TimeoutException {
      return null;
    }
  }

  Exception _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return const AuthException('An account already exists for this email.');
      case 'invalid-email':
        return const AuthException('Enter a valid email address.');
      case 'weak-password':
        return const AuthException('That password is too weak.');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthException('Incorrect email or password.');
      case 'user-disabled':
        return const AuthException('This account has been disabled.');
      case 'too-many-requests':
        return const AuthException('Too many attempts. Try again later.');
      case 'network-request-failed':
        return const NetworkException();
      default:
        return const AuthException('Authentication failed. Please try again.');
    }
  }
}