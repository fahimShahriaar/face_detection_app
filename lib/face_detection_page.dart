import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image_picker/image_picker.dart';

import 'face_painter.dart';

class FaceDetectionPage extends StatefulWidget {
  const FaceDetectionPage({super.key});

  @override
  State<FaceDetectionPage> createState() => _FaceDetectionPageState();
}

class _FaceDetectionPageState extends State<FaceDetectionPage> {
  final _picker = ImagePicker();

  // The ML Kit detector. Classification gives us the smiling probability.
  final _faceDetector = FaceDetector(
    options: FaceDetectorOptions(enableClassification: true),
  );

  ui.Image? _image; // decoded picture, so we know its size and can paint it
  List<Face> _faces = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _faceDetector.close(); // release the native detector
    super.dispose();
  }

  Future<void> _pickAndDetect(ImageSource source) async {
    // 1. Pick a picture from the camera or gallery.
    final file = await _picker.pickImage(source: source);
    if (file == null) return; // user cancelled

    setState(() => _isLoading = true);

    try {
      // 2. Give the picture to ML Kit and get the faces back.
      final inputImage = InputImage.fromFilePath(file.path);
      final faces = await _faceDetector.processImage(inputImage);

      // 3. Decode the picture so we can draw it with boxes on top.
      final bytes = await File(file.path).readAsBytes();
      final image = await decodeImageFromList(bytes);

      setState(() {
        _image = image;
        _faces = faces;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Detection failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;

    return Scaffold(
      appBar: AppBar(title: const Text('Face Detection')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : image == null
                  ? const Text('Pick a photo to detect faces')
                  // FittedBox scales the full-size painting down to the screen,
                  // so the painter can use the image's own pixel coordinates.
                  : FittedBox(
                      child: SizedBox(
                        width: image.width.toDouble(),
                        height: image.height.toDouble(),
                        child: CustomPaint(painter: FacePainter(image, _faces)),
                      ),
                    ),
            ),
          ),
          if (image != null && !_isLoading)
            Text(
              'Faces found: ${_faces.length}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                FilledButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _pickAndDetect(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Camera'),
                ),
                FilledButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _pickAndDetect(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Gallery'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
