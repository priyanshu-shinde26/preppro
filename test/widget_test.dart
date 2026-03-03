import 'package:campus_prep/main.dart';
import 'package:campus_prep/screens/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const CampusPrepApp(),
    );

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Campus Prep AI'), findsOneWidget);
  });
}