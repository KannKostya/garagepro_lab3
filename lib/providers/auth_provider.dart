import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:garagepro/repositories/auth_repository.dart';

class AppAuthProvider extends ChangeNotifier {
  final AuthRepository _authRepo;

  AppAuthProvider(this._authRepo);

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

  // 3.1. Логін користувача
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

  // 3.1. Реєстрація користувача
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

  // 3.2. Оновлення імені профілю
  Future<bool> updateDisplayName(String newName) async {
    _isNameLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepo.updateDisplayName(newName);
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

  // 3.2. Оновлення фото профілю
  Future<bool> updatePhotoUrl(String newPhotoUrl) async {
    _setLoading(true);
    try {
      await _authRepo.updatePhotoUrl(newPhotoUrl);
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

  // 3.2. Перевірка поточного пароля та зміна на новий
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
    await _authRepo.signOut();
    notifyListeners();
  }
}