import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider for auth state
final authStateProvider = StateProvider<bool>((ref) {
  return FirebaseAuth.instance.currentUser != null;
});

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream to listen to auth state changes
  Stream<User?> get userStream => _auth.authStateChanges();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Check if user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // Login with Real Firebase
  Future<User?> login(String email, String password) async {
    try {
      UserCredential res = await _auth.signInWithEmailAndPassword(
        email: email.trim(), 
        password: password.trim(),
      );
      return res.user;
    } catch (e) {
      print("Login Error: $e");
      return null;
    }
  }

  // Register with Real Firebase + Save Name
  Future<User?> register(String name, String email, String password) async {
    try {
      UserCredential res = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), 
        password: password.trim(),
      );
      
      // Update display name inside Firebase User Profile
      if (res.user != null) {
        await res.user!.updateDisplayName(name.trim());
        await res.user!.reload();
      }
      
      return _auth.currentUser;
    } catch (e) {
      print("Registration Error: $e");
      return null;
    }
  }

  // Logout - Clears all sessions
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print("Logout Error: $e");
      rethrow;
    }
  }

  // Get user display name
  String getUserName() {
    final user = _auth.currentUser;
    if (user != null) {
      if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
        return user.displayName!.split(' ')[0];
      } else if (user.email != null) {
        return user.email!.split('@')[0];
      }
    }
    return "Guardian";
  }

  // Get user email
  String? getUserEmail() {
    return _auth.currentUser?.email;
  }

  // Get user phone number
  String? getUserPhone() {
    return _auth.currentUser?.phoneNumber;
  }

  // Get user UID
  String? getUserId() {
    return _auth.currentUser?.uid;
  }
}