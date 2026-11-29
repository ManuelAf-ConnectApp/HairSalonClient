import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hair_salon_client/l10n/app_localizations.dart';

void main() {
  test('provides English and Spanish navigation labels', () {
    expect(const AppLocalizations(Locale('es')).text('bookings'), 'Reservas');
    expect(const AppLocalizations(Locale('en')).text('bookings'), 'Bookings');
  });
}
