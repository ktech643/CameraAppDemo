import 'package:flutter/material.dart';

class RoundIconButton extends StatelessWidget {
	final IconData icon;
	final VoidCallback onPressed;
	const RoundIconButton({super.key, required this.icon, required this.onPressed});

	@override
	Widget build(BuildContext context) {
		return InkResponse(
			onTap: onPressed,
			child: Container(
				width: 44,
				height: 44,
				decoration: BoxDecoration(
					color: Colors.black.withOpacity(0.3),
					shape: BoxShape.circle,
				),
				child: Icon(icon, color: Colors.white),
			),
		);
	}
}