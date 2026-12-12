import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hair_salon_client/app/app.dart';

void main() {
  testWidgets('shows the branded splash while restoring the session',
      (tester) async {
    await tester.pumpWidget(const HairSalonClientApp());

    expect(find.text('Hair Salon Client'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
  });

  testWidgets('demo user can sign in and see salon discovery', (tester) async {
    await tester.pumpWidget(const HairSalonClientApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Encuentra tu peluquería'), findsOneWidget);
    expect(find.text('Luna Studio'), findsOneWidget);
  });

  testWidgets('invalid credentials show a useful error', (tester) async {
    await tester.pumpWidget(const HairSalonClientApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'unknown@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'invalid');
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Email o contraseña incorrectos.'), findsOneWidget);
  });

  testWidgets('English settings use the translated deletion confirmation',
      (tester) async {
    await tester.pumpWidget(const HairSalonClientApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Idioma'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    expect(find.text('Preferred city'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Delete demo account'), 300);
    await tester.tap(find.text('Delete demo account'));
    await tester.pumpAndSettle();
    expect(find.text('Type DELETE to confirm'), findsOneWidget);
    final deleteButton = find.widgetWithText(FilledButton, 'Delete account');
    expect(tester.widget<FilledButton>(deleteButton).onPressed, isNull);
    await tester.enterText(find.byType(TextField).last, 'DELETE');
    await tester.pump();
    expect(tester.widget<FilledButton>(deleteButton).onPressed, isNotNull);
  });
}
