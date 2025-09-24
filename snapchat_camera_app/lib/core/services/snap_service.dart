import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../models/snap_model.dart';
import 'storage_service.dart';

class SnapService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Send a snap
  static Future<bool> sendSnap({
    required String receiverId,
    required String mediaPath,
    required SnapType type,
    String? caption,
    bool hasFilter = false,
    String? filterType,
    int durationSeconds = 10,
  }) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      // Upload media to Firebase Storage
      String? mediaUrl;
      if (type == SnapType.photo) {
        mediaUrl = await StorageService.uploadImage(mediaPath);
      } else {
        mediaUrl = await StorageService.uploadVideo(mediaPath);
      }

      if (mediaUrl == null) return false;

      // Create snap document
      final snap = SnapModel(
        id: '', // Will be set by Firestore
        senderId: currentUser.uid,
        receiverId: receiverId,
        mediaUrl: mediaUrl,
        type: type,
        status: SnapStatus.sent,
        createdAt: DateTime.now(),
        durationSeconds: durationSeconds,
        caption: caption,
        hasFilter: hasFilter,
        filterType: filterType,
      );

      // Save to Firestore
      await _firestore.collection('snaps').add(snap.toFirestore());
      
      return true;
    } catch (e) {
      print('Error sending snap: $e');
      return false;
    }
  }

  // Get received snaps
  static Stream<List<SnapModel>> getReceivedSnaps() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('snaps')
        .where('receiverId', isEqualTo: currentUser.uid)
        .where('status', whereIn: [
          SnapStatus.sent.toString().split('.').last,
          SnapStatus.delivered.toString().split('.').last,
        ])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SnapModel.fromFirestore(doc))
            .where((snap) => !snap.isExpired)
            .toList());
  }

  // Get sent snaps
  static Stream<List<SnapModel>> getSentSnaps() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('snaps')
        .where('senderId', isEqualTo: currentUser.uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SnapModel.fromFirestore(doc))
            .toList());
  }

  // Mark snap as viewed
  static Future<void> markSnapAsViewed(String snapId) async {
    try {
      final now = DateTime.now();
      await _firestore.collection('snaps').doc(snapId).update({
        'status': SnapStatus.viewed.toString().split('.').last,
        'viewedAt': Timestamp.fromDate(now),
        'expiresAt': Timestamp.fromDate(now.add(const Duration(seconds: 1))),
      });
    } catch (e) {
      print('Error marking snap as viewed: $e');
    }
  }

  // Delete expired snaps
  static Future<void> deleteExpiredSnaps() async {
    try {
      final now = DateTime.now();
      final expiredSnaps = await _firestore
          .collection('snaps')
          .where('expiresAt', isLessThan: Timestamp.fromDate(now))
          .get();

      final batch = _firestore.batch();
      
      for (final doc in expiredSnaps.docs) {
        final snap = SnapModel.fromFirestore(doc);
        
        // Delete media from storage
        await StorageService.deleteFile(snap.mediaUrl);
        
        // Delete document
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      print('Error deleting expired snaps: $e');
    }
  }

  // Get snap by ID
  static Future<SnapModel?> getSnapById(String snapId) async {
    try {
      final doc = await _firestore.collection('snaps').doc(snapId).get();
      if (doc.exists) {
        return SnapModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting snap: $e');
      return null;
    }
  }

  // Update snap status
  static Future<void> updateSnapStatus(String snapId, SnapStatus status) async {
    try {
      await _firestore.collection('snaps').doc(snapId).update({
        'status': status.toString().split('.').last,
      });
    } catch (e) {
      print('Error updating snap status: $e');
    }
  }

  // Get snaps between two users
  static Stream<List<SnapModel>> getSnapsBetweenUsers(String otherUserId) {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return Stream.value([]);

    return _firestore
        .collection('snaps')
        .where('senderId', whereIn: [currentUser.uid, otherUserId])
        .where('receiverId', whereIn: [currentUser.uid, otherUserId])
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SnapModel.fromFirestore(doc))
            .toList());
  }
}