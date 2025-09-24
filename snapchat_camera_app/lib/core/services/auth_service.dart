import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<User?> signUpWithEmail(String email, String password, String displayName) async {
    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      final User? user = result.user;
      if (user != null) {
        // Update display name
        await user.updateDisplayName(displayName);
        
        // Create user document in Firestore
        final userModel = UserModel(
          id: user.uid,
          email: email,
          displayName: displayName,
          createdAt: DateTime.now(),
        );
        
        await _firestore
            .collection('users')
            .doc(user.uid)
            .set(userModel.toFirestore());
      }
      
      return user;
    } catch (e) {
      print('Error signing up: $e');
      rethrow;
    }
  }

  // Sign in with email and password
  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print('Error signing in: $e');
      rethrow;
    }
  }

  // Sign in anonymously
  Future<User?> signInAnonymously() async {
    try {
      final UserCredential result = await _auth.signInAnonymously();
      final User? user = result.user;
      
      if (user != null) {
        // Create anonymous user document in Firestore
        final userModel = UserModel(
          id: user.uid,
          email: 'anonymous@${user.uid}',
          displayName: 'Anonymous User',
          createdAt: DateTime.now(),
        );
        
        await _firestore
            .collection('users')
            .doc(user.uid)
            .set(userModel.toFirestore());
      }
      
      return user;
    } catch (e) {
      print('Error signing in anonymously: $e');
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      // Update user status to offline
      if (currentUser != null) {
        await _firestore
            .collection('users')
            .doc(currentUser!.uid)
            .update({'isOnline': false});
      }
      
      await _auth.signOut();
    } catch (e) {
      print('Error signing out: $e');
      rethrow;
    }
  }

  // Get user model from Firestore
  Future<UserModel?> getUserModel(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting user model: $e');
      return null;
    }
  }

  // Update user online status
  Future<void> updateOnlineStatus(bool isOnline) async {
    try {
      if (currentUser != null) {
        await _firestore
            .collection('users')
            .doc(currentUser!.uid)
            .update({'isOnline': isOnline});
      }
    } catch (e) {
      print('Error updating online status: $e');
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      if (currentUser != null) {
        // Update Firebase Auth profile
        if (displayName != null) {
          await currentUser!.updateDisplayName(displayName);
        }
        if (photoUrl != null) {
          await currentUser!.updatePhotoURL(photoUrl);
        }

        // Update Firestore document
        final updates = <String, dynamic>{};
        if (displayName != null) updates['displayName'] = displayName;
        if (photoUrl != null) updates['photoUrl'] = photoUrl;

        if (updates.isNotEmpty) {
          await _firestore
              .collection('users')
              .doc(currentUser!.uid)
              .update(updates);
        }
      }
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }

  // Add friend
  Future<void> addFriend(String friendId) async {
    try {
      if (currentUser != null) {
        await _firestore
            .collection('users')
            .doc(currentUser!.uid)
            .update({
          'friends': FieldValue.arrayUnion([friendId])
        });
        
        // Add current user to friend's friends list
        await _firestore
            .collection('users')
            .doc(friendId)
            .update({
          'friends': FieldValue.arrayUnion([currentUser!.uid])
        });
      }
    } catch (e) {
      print('Error adding friend: $e');
      rethrow;
    }
  }

  // Remove friend
  Future<void> removeFriend(String friendId) async {
    try {
      if (currentUser != null) {
        await _firestore
            .collection('users')
            .doc(currentUser!.uid)
            .update({
          'friends': FieldValue.arrayRemove([friendId])
        });
        
        // Remove current user from friend's friends list
        await _firestore
            .collection('users')
            .doc(friendId)
            .update({
          'friends': FieldValue.arrayRemove([currentUser!.uid])
        });
      }
    } catch (e) {
      print('Error removing friend: $e');
      rethrow;
    }
  }

  // Search users by email
  Future<List<UserModel>> searchUsersByEmail(String email) async {
    try {
      final query = await _firestore
          .collection('users')
          .where('email', isGreaterThanOrEqualTo: email)
          .where('email', isLessThanOrEqualTo: '$email\uf8ff')
          .limit(10)
          .get();

      return query.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .where((user) => user.id != currentUser?.uid)
          .toList();
    } catch (e) {
      print('Error searching users: $e');
      return [];
    }
  }
}