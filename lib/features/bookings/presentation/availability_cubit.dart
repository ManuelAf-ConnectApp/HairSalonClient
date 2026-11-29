import 'package:flutter_bloc/flutter_bloc.dart';

import '../../salons/domain/models.dart';
import '../../salons/domain/salon_repository.dart';

enum AvailabilityStatus { initial, loading, success, empty, failure }

class AvailabilityState {
  const AvailabilityState({
    this.status = AvailabilityStatus.initial,
    this.slots = const [],
    this.error,
  });

  final AvailabilityStatus status;
  final List<AvailabilitySlot> slots;
  final Object? error;
}

class AvailabilityCubit extends Cubit<AvailabilityState> {
  AvailabilityCubit(this._repository) : super(const AvailabilityState());

  final SalonRepository _repository;
  var _requestId = 0;

  Future<void> load({
    required String salonId,
    required String serviceId,
    required DateTime day,
    String? professionalId,
  }) async {
    final requestId = ++_requestId;
    emit(const AvailabilityState(status: AvailabilityStatus.loading));
    try {
      final slots = await _repository.getAvailableSlots(
        salonId: salonId,
        serviceId: serviceId,
        day: day,
        professionalId: professionalId,
      );
      if (isClosed || requestId != _requestId) return;
      emit(AvailabilityState(
        status: slots.isEmpty
            ? AvailabilityStatus.empty
            : AvailabilityStatus.success,
        slots: slots,
      ));
    } catch (error) {
      if (isClosed || requestId != _requestId) return;
      emit(AvailabilityState(status: AvailabilityStatus.failure, error: error));
    }
  }
}
