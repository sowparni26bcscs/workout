import 'package:flutter_test/flutter_test.dart';

import 'package:fit_time/app.dart';

void main() {
  testWidgets('Fit time app renders navigation', (tester) async {
    await tester.pumpWidget(const FitTimeApp());
    expect(find.text('Fit time'), findsOneWidget);
    expect(find.text('Good morning, Alex'), findsOneWidget);
    expect(find.text('Start workout'), findsOneWidget);
    expect(find.text('Workout categories'), findsOneWidget);
    expect(find.text('Today’s summary'), findsOneWidget);
    expect(find.text('Timer'), findsOneWidget);
    expect(find.text('Workouts'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
  });
}
