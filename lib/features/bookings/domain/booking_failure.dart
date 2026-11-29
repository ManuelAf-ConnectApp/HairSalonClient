sealed class BookingFailure implements Exception {
  const BookingFailure(this.message);

  final String message;
}

class BookingConflict extends BookingFailure {
  const BookingConflict()
      : super('La hora ya no está disponible. Elige otro horario.');
}

class CancellationNotAllowed extends BookingFailure {
  const CancellationNotAllowed()
      : super('Solo puedes cancelar con más de 24 horas de antelación.');
}

class InvalidBookingSlot extends BookingFailure {
  const InvalidBookingSlot()
      : super('El horario seleccionado ya no es válido. Recarga los horarios.');
}
