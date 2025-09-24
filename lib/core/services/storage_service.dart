import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
	final FirebaseStorage _storage = FirebaseStorage.instance;

	Future<String> uploadFile(File file, String path) async {
		final Reference ref = _storage.ref().child(path);
		final UploadTask task = ref.putFile(file);
		final TaskSnapshot snap = await task;
		return snap.ref.getDownloadURL();
	}
}