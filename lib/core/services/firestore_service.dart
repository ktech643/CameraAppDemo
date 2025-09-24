import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/snap.dart';

class FirestoreService {
	final FirebaseFirestore _db = FirebaseFirestore.instance;

	CollectionReference<Map<String, dynamic>> get snaps => _db.collection('snaps');

	Future<void> sendSnap(Snap snap) async {
		await snaps.doc(snap.id).set(snap.toJson());
	}

	Stream<List<Snap>> inboxForUser(String userId) {
		return snaps
			.where('toUserId', isEqualTo: userId)
			.orderBy('createdAt', descending: true)
			.snapshots()
			.map((snapshot) => snapshot.docs.map((d) => Snap.fromJson(d.data())).toList());
	}

	Future<void> markViewedAndDelete(String snapId) async {
		await snaps.doc(snapId).delete();
	}
}