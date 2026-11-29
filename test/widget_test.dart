import 'package:flutter_test/flutter_test.dart';
import 'package:hair_salon_client/app/app.dart';

void main() {
  testWidgets('starts at the demo login', (tester) async {
    await tester.pumpWidget(const HairSalonClientApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('demo@hairsalon.app'), findsOneWidget);
  });
}
