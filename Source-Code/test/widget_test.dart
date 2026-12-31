import 'package:flutter_test/flutter_test.dart';

import 'package:fit_time/app.dart';

void main() {
  testWidgets('Fit time app renders navigation', (tester) async {
    await tester.pumpWidget(const FitTimeApp());
    expect(find.text('Hello, Alex'), findsOneWidget);
    expect(find.text('Timer'), findsOneWidget);
    expect(find.text('Workouts'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
  });
}
