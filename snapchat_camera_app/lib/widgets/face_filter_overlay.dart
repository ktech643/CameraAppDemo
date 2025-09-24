import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'dart:math' as math;

class FaceFilterOverlay extends StatelessWidget {
  final List<Face> faces;
  final Size imageSize;
  final String? selectedFilter;

  const FaceFilterOverlay({
    super.key,
    required this.faces,
    required this.imageSize,
    this.selectedFilter,
  });

  @override
  Widget build(BuildContext context) {
    if (faces.isEmpty || selectedFilter == null) {
      return const SizedBox.shrink();
    }

    return CustomPaint(
      painter: FaceFilterPainter(
        faces: faces,
        imageSize: imageSize,
        filter: selectedFilter!,
      ),
      child: Container(),
    );
  }
}

class FaceFilterPainter extends CustomPainter {
  final List<Face> faces;
  final Size imageSize;
  final String filter;

  FaceFilterPainter({
    required this.faces,
    required this.imageSize,
    required this.filter,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / imageSize.width;
    final scaleY = size.height / imageSize.height;

    for (final face in faces) {
      final boundingBox = Rect.fromLTRB(
        face.boundingBox.left * scaleX,
        face.boundingBox.top * scaleY,
        face.boundingBox.right * scaleX,
        face.boundingBox.bottom * scaleY,
      );

      switch (filter) {
        case 'dog_ears':
          _drawDogEars(canvas, face, scaleX, scaleY);
          break;
        case 'sunglasses':
          _drawSunglasses(canvas, face, scaleX, scaleY);
          break;
        case 'mustache':
          _drawMustache(canvas, face, scaleX, scaleY);
          break;
        case 'crown':
          _drawCrown(canvas, face, scaleX, scaleY);
          break;
        case 'heart_eyes':
          _drawHeartEyes(canvas, face, scaleX, scaleY);
          break;
        default:
          _drawFaceOutline(canvas, boundingBox);
      }
    }
  }

  void _drawDogEars(Canvas canvas, Face face, double scaleX, double scaleY) {
    final paint = Paint()
      ..color = Colors.brown
      ..style = PaintingStyle.fill;

    final faceWidth = face.boundingBox.width * scaleX;
    final faceHeight = face.boundingBox.height * scaleY;
    final centerX = face.boundingBox.center.dx * scaleX;
    final centerY = face.boundingBox.center.dy * scaleY;

    // Left ear
    final leftEarPath = Path();
    leftEarPath.addOval(Rect.fromCenter(
      center: Offset(centerX - faceWidth * 0.3, centerY - faceHeight * 0.4),
      width: faceWidth * 0.2,
      height: faceHeight * 0.3,
    ));

    // Right ear
    final rightEarPath = Path();
    rightEarPath.addOval(Rect.fromCenter(
      center: Offset(centerX + faceWidth * 0.3, centerY - faceHeight * 0.4),
      width: faceWidth * 0.2,
      height: faceHeight * 0.3,
    ));

    canvas.drawPath(leftEarPath, paint);
    canvas.drawPath(rightEarPath, paint);

    // Inner ear
    paint.color = Colors.pink;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX - faceWidth * 0.3, centerY - faceHeight * 0.4),
        width: faceWidth * 0.1,
        height: faceHeight * 0.15,
      ),
      paint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX + faceWidth * 0.3, centerY - faceHeight * 0.4),
        width: faceWidth * 0.1,
        height: faceHeight * 0.15,
      ),
      paint,
    );
  }

  void _drawSunglasses(Canvas canvas, Face face, double scaleX, double scaleY) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    final faceWidth = face.boundingBox.width * scaleX;
    final centerX = face.boundingBox.center.dx * scaleX;
    final centerY = face.boundingBox.center.dy * scaleY;

    // Left lens
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX - faceWidth * 0.15, centerY - faceWidth * 0.05),
        width: faceWidth * 0.25,
        height: faceWidth * 0.2,
      ),
      paint,
    );

    // Right lens
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX + faceWidth * 0.15, centerY - faceWidth * 0.05),
        width: faceWidth * 0.25,
        height: faceWidth * 0.2,
      ),
      paint,
    );

    // Bridge
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(centerX, centerY - faceWidth * 0.05),
        width: faceWidth * 0.05,
        height: faceWidth * 0.03,
      ),
      paint,
    );
  }

  void _drawMustache(Canvas canvas, Face face, double scaleX, double scaleY) {
    final paint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    final faceWidth = face.boundingBox.width * scaleX;
    final centerX = face.boundingBox.center.dx * scaleX;
    final centerY = face.boundingBox.center.dy * scaleY;

    // Mustache path
    final mustachePath = Path();
    mustachePath.moveTo(centerX - faceWidth * 0.15, centerY + faceWidth * 0.1);
    mustachePath.quadraticBezierTo(
      centerX - faceWidth * 0.1,
      centerY + faceWidth * 0.05,
      centerX,
      centerY + faceWidth * 0.08,
    );
    mustachePath.quadraticBezierTo(
      centerX + faceWidth * 0.1,
      centerY + faceWidth * 0.05,
      centerX + faceWidth * 0.15,
      centerY + faceWidth * 0.1,
    );
    mustachePath.quadraticBezierTo(
      centerX + faceWidth * 0.1,
      centerY + faceWidth * 0.15,
      centerX,
      centerY + faceWidth * 0.12,
    );
    mustachePath.quadraticBezierTo(
      centerX - faceWidth * 0.1,
      centerY + faceWidth * 0.15,
      centerX - faceWidth * 0.15,
      centerY + faceWidth * 0.1,
    );

    canvas.drawPath(mustachePath, paint);
  }

  void _drawCrown(Canvas canvas, Face face, double scaleX, double scaleY) {
    final paint = Paint()
      ..color = Colors.amber
      ..style = PaintingStyle.fill;

    final faceWidth = face.boundingBox.width * scaleX;
    final faceHeight = face.boundingBox.height * scaleY;
    final centerX = face.boundingBox.center.dx * scaleX;
    final topY = face.boundingBox.top * scaleY;

    // Crown base
    canvas.drawRect(
      Rect.fromLTWH(
        centerX - faceWidth * 0.4,
        topY - faceHeight * 0.2,
        faceWidth * 0.8,
        faceHeight * 0.1,
      ),
      paint,
    );

    // Crown spikes
    for (int i = 0; i < 5; i++) {
      final spikeX = centerX - faceWidth * 0.4 + (faceWidth * 0.8 / 4) * i;
      final spikeHeight = (i == 2) ? faceHeight * 0.15 : faceHeight * 0.1;
      
      final spikePath = Path();
      spikePath.moveTo(spikeX, topY - faceHeight * 0.2);
      spikePath.lineTo(spikeX + faceWidth * 0.1, topY - faceHeight * 0.2);
      spikePath.lineTo(spikeX + faceWidth * 0.05, topY - faceHeight * 0.2 - spikeHeight);
      spikePath.close();
      
      canvas.drawPath(spikePath, paint);
    }

    // Crown jewels
    paint.color = Colors.red;
    for (int i = 0; i < 3; i++) {
      final jewelX = centerX - faceWidth * 0.2 + (faceWidth * 0.2) * i;
      canvas.drawCircle(
        Offset(jewelX, topY - faceHeight * 0.15),
        faceWidth * 0.02,
        paint,
      );
    }
  }

  void _drawHeartEyes(Canvas canvas, Face face, double scaleX, double scaleY) {
    final paint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    final faceWidth = face.boundingBox.width * scaleX;
    final centerX = face.boundingBox.center.dx * scaleX;
    final centerY = face.boundingBox.center.dy * scaleY;

    // Draw hearts over eyes
    _drawHeart(canvas, Offset(centerX - faceWidth * 0.15, centerY - faceWidth * 0.05), faceWidth * 0.08, paint);
    _drawHeart(canvas, Offset(centerX + faceWidth * 0.15, centerY - faceWidth * 0.05), faceWidth * 0.08, paint);
  }

  void _drawHeart(Canvas canvas, Offset center, double size, Paint paint) {
    final heartPath = Path();
    
    heartPath.moveTo(center.dx, center.dy + size * 0.3);
    heartPath.cubicTo(
      center.dx - size * 0.5, center.dy - size * 0.2,
      center.dx - size * 0.5, center.dy - size * 0.6,
      center.dx, center.dy - size * 0.3,
    );
    heartPath.cubicTo(
      center.dx + size * 0.5, center.dy - size * 0.6,
      center.dx + size * 0.5, center.dy - size * 0.2,
      center.dx, center.dy + size * 0.3,
    );
    
    canvas.drawPath(heartPath, paint);
  }

  void _drawFaceOutline(Canvas canvas, Rect boundingBox) {
    final paint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawRect(boundingBox, paint);
  }

  @override
  bool shouldRepaint(FaceFilterPainter oldDelegate) {
    return oldDelegate.faces != faces || 
           oldDelegate.imageSize != imageSize ||
           oldDelegate.filter != filter;
  }
}