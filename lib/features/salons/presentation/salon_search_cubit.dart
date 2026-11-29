import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/models.dart';
import '../domain/salon_repository.dart';

enum SalonSearchStatus { initial, loading, success, empty, failure }

class SalonSearchState {
  const SalonSearchState({
    this.status = SalonSearchStatus.initial,
    this.city = 'Madrid',
    this.query = '',
    this.onlyAvailable = false,
    this.sortByName = false,
    this.salons = const [],
    this.error,
  });

  final SalonSearchStatus status;
  final String city;
  final String query;
  final bool onlyAvailable;
  final bool sortByName;
  final List<Salon> salons;
  final Object? error;

  SalonSearchState copyWith({
    SalonSearchStatus? status,
    String? city,
    String? query,
    bool? onlyAvailable,
    bool? sortByName,
    List<Salon>? salons,
    Object? error,
  }) =>
      SalonSearchState(
        status: status ?? this.status,
        city: city ?? this.city,
        query: query ?? this.query,
        onlyAvailable: onlyAvailable ?? this.onlyAvailable,
        sortByName: sortByName ?? this.sortByName,
        salons: salons ?? this.salons,
        error: error,
      );
}

class SalonSearchCubit extends Cubit<SalonSearchState> {
  SalonSearchCubit(this._repository) : super(const SalonSearchState());

  static const debounceDuration = Duration(milliseconds: 300);
  final SalonRepository _repository;
  Timer? _debounce;
  var _requestId = 0;

  void updateCity(String city) {
    emit(state.copyWith(city: city));
    _scheduleSearch();
  }

  void updateQuery(String query) {
    emit(state.copyWith(query: query));
    _scheduleSearch();
  }

  void updateOnlyAvailable(bool value) {
    emit(state.copyWith(onlyAvailable: value));
    search();
  }

  void updateSortByName(bool value) {
    emit(state.copyWith(sortByName: value));
    search();
  }

  void useCity(String city) {
    _debounce?.cancel();
    emit(state.copyWith(city: city));
    search();
  }

  void _scheduleSearch() {
    _debounce?.cancel();
    _debounce = Timer(debounceDuration, search);
  }

  Future<void> search() async {
    final requestId = ++_requestId;
    emit(state.copyWith(status: SalonSearchStatus.loading));
    try {
      final salons = await _repository.searchSalons(
        city: state.city,
        query: state.query,
        onlyAvailable: state.onlyAvailable,
        sortByName: state.sortByName,
      );
      if (isClosed || requestId != _requestId) return;
      emit(state.copyWith(
        status: salons.isEmpty
            ? SalonSearchStatus.empty
            : SalonSearchStatus.success,
        salons: salons,
      ));
    } catch (error) {
      if (isClosed || requestId != _requestId) return;
      emit(state.copyWith(status: SalonSearchStatus.failure, error: error));
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
