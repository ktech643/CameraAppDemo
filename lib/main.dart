import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/app_providers.dart';
import 'features/camera/camera_screen.dart';

void main() async {
	WidgetsFlutterBinding.ensureInitialized();
	// TODO: Initialize Firebase here when adding actual firebase options.
	runApp(const ProviderScope(child: SnapCamApp()));
}

class SnapCamApp extends ConsumerWidget {
	const SnapCamApp({super.key});

	@override
	Widget build(BuildContext context, WidgetRef ref) {
		return MaterialApp(
			title: 'Snap Cam',
			theme: ThemeData.dark().copyWith(
				scaffoldBackgroundColor: Colors.black,
				splashFactory: NoSplash.splashFactory,
				highlightColor: Colors.transparent,
			),
			debugShowCheckedModeBanner: false,
			home: const CameraScreen(),
		);
	}
}