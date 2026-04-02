import 'package:firebase_auth/firebase_auth.dart';

class AuthService {

  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  bool get isSignedIn => currentUser != null;
  // Expose the auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  DateTime? get lastSignInTime => currentUser?.metadata.lastSignInTime;

//this method is used to register a new user with email and password
  Future<User?> register(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (error) {
      throw Exception(_mapAuthError(error.code));
    } catch (_) {
      throw Exception('Authentication failed. Please try again.');
    }
  }
//this method is used to login a user with email and password 
 Future<User?> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (error) {
      throw Exception(_mapAuthError(error.code));
    } catch (_) {
      throw Exception('Authentication failed. Please try again.');
    }
  }
  Future<void> logout() async {
    await _auth.signOut();
  }

 Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw Exception(_mapAuthError(error.code));
    } catch (_) {
      throw Exception('Authentication failed. Please try again.');
    }
  }

    String _mapAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your network.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}