# Face Detection App

A small Flutter app that finds faces in a photo. Pick a picture from the camera
or the gallery, and the app draws a box around each face, shows a smile
percentage next to it, and reports how many faces it found.

Detection uses Google ML Kit through the
[google_mlkit_face_detection](https://pub.dev/packages/google_mlkit_face_detection)
package. The model runs on the device: no photo is uploaded and no internet
connection is needed.

This is face **detection** ("there is a face here"), not face **recognition**
("this is a particular person").

## Run it

```sh
flutter pub get
flutter run
```

Use a real phone. ML Kit does not run on iOS simulators on Apple Silicon Macs,
and the camera needs a real device.

Requirements:

- Flutter 3.41 or later (Dart 3.11)
- iOS 15.5 or later (required by ML Kit)
- Android: the Flutter default minimum SDK is enough

## How it works

| Step | What happens | Where |
| --- | --- | --- |
| 1 | `ImagePicker.pickImage` returns the photo file | `lib/face_detection_page.dart` |
| 2 | `InputImage.fromFilePath` wraps the file for ML Kit | `lib/face_detection_page.dart` |
| 3 | `FaceDetector.processImage` returns a `List<Face>` | `lib/face_detection_page.dart` |
| 4 | A `CustomPainter` draws the photo and a box for each face | `lib/face_painter.dart` |
| 5 | `FaceDetector.close()` in `dispose` frees the native detector | `lib/face_detection_page.dart` |

The painter sits inside a `FittedBox` sized to the photo's own pixels, so the
face boxes can be drawn with the coordinates ML Kit returns, with no scaling
maths.

## Project structure

```
lib/
  main.dart                  App entry point and theme
  face_detection_page.dart   The screen: pick a photo, run detection, show result
  face_painter.dart          Draws the photo, face boxes and smile labels
test/
  widget_test.dart           Checks the start screen
```

## What ML Kit returns

Each detected face is a `Face` object:

| Field | Meaning | Available |
| --- | --- | --- |
| `boundingBox` | Position of the face, in image pixels | Always |
| `headEulerAngleX` / `Y` / `Z` | Head rotation, in degrees | Always |
| `smilingProbability` | 0.0 to 1.0 | With `enableClassification` |
| `leftEyeOpenProbability`, `rightEyeOpenProbability` | 0.0 to 1.0 | With `enableClassification` |
| `landmarks` | Points for eyes, ears, nose, mouth, cheeks | With `enableLandmarks` |
| `contours` | Outline points of the face, eyes, lips and more | With `enableContours` |
| `trackingId` | Keeps the same id for a face across video frames | With `enableTracking` |

This app turns on only `enableClassification`, which is what provides the smile
percentage. If no face is found, the list is empty.

## Platform setup already done

- **iOS:** deployment target set to 15.5 in `ios/Podfile` and the Xcode project;
  `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` added to
  `ios/Runner/Info.plist`.
- **Android:** no extra setup.

## Test

```sh
flutter test
```
