import 'dart:io';

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceDetectionService {
	final FaceDetector _detector = FaceDetector(
		options: FaceDetectorOptions(enableContours: true, enableLandmarks: true),
	);

	Future<List<Face>> detectFaces(File imageFile) async {
		final InputImage input = InputImage.fromFile(imageFile);
		return _detector.processImage(input);
	}

	Future<void> dispose() async {
		await _detector.close();
	}
}