import 'package:flutter/material.dart';

class FaceOverlay extends StatelessWidget {
	const FaceOverlay({super.key});

	@override
	Widget build(BuildContext context) {
		// Placeholder overlay; later draw landmarks/bounds.
		return IgnorePointer(
			child: Container(
				color: Colors.transparent,
			),
		);
	}
}