import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

// Paints the picture, then a box (and smile %) for every detected face.
class FacePainter extends CustomPainter {
  FacePainter(this.image, this.faces);

  final ui.Image image;
  final List<Face> faces;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImage(image, Offset.zero, Paint());

    // Scale line and text size with the picture so they stay visible.
    final scale = image.width / 300;
    final boxPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * scale
      ..color = Colors.greenAccent;

    for (final face in faces) {
      canvas.drawRect(face.boundingBox, boxPaint);

      final smile = face.smilingProbability;
      if (smile == null) continue;

      final label = TextPainter(
        text: TextSpan(
          text: 'Smile ${(smile * 100).round()}%',
          style: TextStyle(
            color: Colors.greenAccent,
            fontSize: 12 * scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, face.boundingBox.bottomLeft);
    }
  }

  @override
  bool shouldRepaint(FacePainter oldDelegate) =>
      oldDelegate.image != image || oldDelegate.faces != faces;
}
