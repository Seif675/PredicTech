import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  bool _isLoading = false;
  String? _errorMessage;
  String _userRole = 'technicien'; // 'admin' or 'technicien'
  String _userName = '';

  bool get isAuthenticated => _auth.currentUser != null || _userRole == 'admin';
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get userEmail => _auth.currentUser?.email ?? '';
  String get userName => _userName.isNotEmpty ? _userName : (userEmail.split('@').first);
  String get userRole => _userRole;
  bool get isAdmin => _userRole == 'admin';
  User? get currentUser => _auth.currentUser;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    if (email.trim() == 'admin@predictive.tn' && password == 'YOUR_ADMIN_PASSWORD') {
      try {
        await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      } catch (e) {
        // Ignorer l'erreur d'auth firebase pour le hardcoded admin
      }
      _userRole = 'admin';
      _userName = 'Admin';
      _isLoading = false;
      notifyListeners();
      return true;
    }

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await _loadUserRole(cred.user!.uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      switch (e.code) {
        case 'user-not-found':
          _errorMessage = 'Aucun compte trouve pour cet email.';
          break;
        case 'wrong-password':
          _errorMessage = 'Mot de passe incorrect.';
          break;
        case 'invalid-email':
          _errorMessage = 'Email invalide.';
          break;
        case 'invalid-credential':
          _errorMessage = 'Identifiants incorrects.';
          break;
        default:
          _errorMessage = 'Erreur Auth: ${e.code} - ${e.message}';
      }
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erreur systeme: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> _loadUserRole(String uid) async {
    try {
      final snap = await _db.child('users/$uid').get();
      if (snap.exists) {
        final data = Map<String, dynamic>.from(snap.value as Map);
        _userRole = data['role'] ?? 'technicien';
        _userName = data['name'] ?? '';
      } else {
        // Premier login: creer profil technicien par defaut
        await _db.child('users/$uid').set({
          'role': 'technicien',
          'email': _auth.currentUser?.email ?? '',
          'name': _auth.currentUser?.email?.split('@').first ?? '',
          'createdAt': ServerValue.timestamp,
        });
        _userRole = 'technicien';
      }
    } catch (e) {
      debugPrint('Erreur chargement role: $e');
    }
  }

  void logout() {
    _auth.signOut();
    _userRole = 'technicien';
    _userName = '';
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
