import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hair_salon_client/app/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('demo customer completes a booking', (tester) async {
    await tester.pumpWidget(const HairSalonClientApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Luna Studio'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Corte y peinado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10:00'));
    await tester.tap(find.text('Revisar reserva'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar reserva'));
    await tester.pumpAndSettle();

    expect(find.text('Reserva confirmada'), findsOneWidget);
  });
}
