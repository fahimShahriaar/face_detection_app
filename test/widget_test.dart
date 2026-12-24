import 'package:flutter_test/flutter_test.dart';

import 'package:face_detection_app/main.dart';

void main() {
  testWidgets('shows the pick buttons on start', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Pick a photo to detect faces'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
  });
}
