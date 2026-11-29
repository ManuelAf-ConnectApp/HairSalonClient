enum BookingStatus { pending, confirmed, cancelled, completed }

class Booking {
  const Booking({
    required this.id,
    required this.salonId,
    required this.salonName,
    required this.salonAddress,
    required this.serviceId,
    required this.serviceName,
    this.professionalName,
    required this.startAt,
    required this.endAt,
    required this.status,
    required this.createdAt,
    required this.cancellationDeadline,
  });

  final String id;
  final String salonId;
  final String salonName;
  final String salonAddress;
  final String serviceId;
  final String serviceName;
  final String? professionalName;
  final DateTime startAt;
  final DateTime endAt;
  final BookingStatus status;
  final DateTime createdAt;
  final DateTime cancellationDeadline;

  bool canCancel(DateTime now) =>
      status == BookingStatus.confirmed && now.isBefore(cancellationDeadline);

  Booking copyWith({BookingStatus? status}) => Booking(
        id: id,
        salonId: salonId,
        salonName: salonName,
        salonAddress: salonAddress,
        serviceId: serviceId,
        serviceName: serviceName,
        professionalName: professionalName,
        startAt: startAt,
        endAt: endAt,
        status: status ?? this.status,
        createdAt: createdAt,
        cancellationDeadline: cancellationDeadline,
      );
}
