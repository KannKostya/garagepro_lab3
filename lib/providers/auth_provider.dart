import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:garagepro/repositories/auth_repository.dart';
import 'package:garagepro/repositories/storage_repository.dart';

class AppAuthProvider extends ChangeNotifier {
  final AuthRepository _authRepo;
  final StorageRepository? _storageRepo;
  final FirebaseFirestore _db;

  AppAuthProvider(
    this._authRepo, {
    StorageRepository? storageRepo,
    FirebaseFirestore? db,
  })  : _storageRepo = storageRepo,
        _db = db ?? FirebaseFirestore.instance;

  bool _isLoading = false;
  bool _isNameLoading = false;
  bool _isPasswordLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isNameLoading => _isNameLoading;
  bool get isPasswordLoading => _isPasswordLoading;
  String? get errorMessage => _errorMessage;

  User? get currentUser => FirebaseAuth.instance.currentUser;
  Stream<User?> get userChanges => FirebaseAuth.instance.userChanges();

  void _setLoading(bool value) {
    _isLoading = value;
    _errorMessage = null;
    notifyListeners();
  }

  // Логін
  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    try {
      await _authRepo.signIn(email: email, password: password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Реєстрація
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    _setLoading(true);
    try {
      await _authRepo.signUp(
        email: email,
        password: password,
        displayName: name,
      );

      final user = currentUser;
      if (user != null) {
        await _db.collection('users').doc(user.uid).set({
          'email': email,
          'name': name,
          'photoUrl': user.photoURL,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Оновлення імені профілю
  Future<bool> updateDisplayName(String newName) async {
    _isNameLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepo.updateDisplayName(newName);

      final uid = currentUser?.uid;
      if (uid != null) {
        await _db.collection('users').doc(uid).set(
          {'name': newName},
          SetOptions(merge: true),
        );
      }

      _isNameLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isNameLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Оновлення фото профілю за URL
  Future<bool> updatePhotoUrl(String newPhotoUrl) async {
    _setLoading(true);
    try {
      await _authRepo.updatePhotoUrl(newPhotoUrl);

      final uid = currentUser?.uid;
      if (uid != null) {
        await _db.collection('users').doc(uid).set(
          {'photoUrl': newPhotoUrl},
          SetOptions(merge: true),
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Перевірка поточного пароля та зміна на новий
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _isPasswordLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final bool isCorrect = await _authRepo.verifyCurrentPassword(currentPassword);
      if (!isCorrect) {
        _errorMessage = 'Incorrect password';
        _isPasswordLoading = false;
        notifyListeners();
        return false;
      }

      await _authRepo.updatePassword(newPassword);
      _isPasswordLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isPasswordLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Вихід із системи
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authRepo.signOut();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Завантаження файлу аватара у сховище
  Future<bool> uploadAvatar(XFile imageFile) async {
    final uid = currentUser?.uid;
    if (uid == null || _storageRepo == null) return false;

    _setLoading(true);
    try {
      final nameParts = imageFile.name.split('.');
      final ext = nameParts.length > 1 ? nameParts.last : 'jpg';
      final path = 'avatars/${uid}_${DateTime.now().millisecondsSinceEpoch}.$ext';

      final url = await _storageRepo.uploadFile(
        file: imageFile,
        path: path,
      );

      await _authRepo.updatePhotoUrl(url);
      await _db.collection('users').doc(uid).set(
        {'photoUrl': url},
        SetOptions(merge: true),
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}