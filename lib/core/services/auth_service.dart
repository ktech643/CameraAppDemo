import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
	final FirebaseAuth _auth = FirebaseAuth.instance;

	User? get currentUser => _auth.currentUser;

	Stream<User?> authStateChanges() => _auth.authStateChanges();

	Future<UserCredential> signInAnonymously() async {
		return _auth.signInAnonymously();
	}

	Future<void> signOut() async {
		await _auth.signOut();
	}
}