import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('Splash screen shows app name', (tester) async {
    await tester.pumpWidget(const PetCareApp());
    expect(find.text('Pet and Animal Care'), findsOneWidget);
    expect(find.text('Healthy paws. Happy homes.'), findsOneWidget);
  });
}
