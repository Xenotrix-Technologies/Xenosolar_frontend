import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/leads/repositories/leads_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/lead_check_in_model.dart';

abstract class LeadCheckInEvent extends Equatable {
  const LeadCheckInEvent();
  @override
  List<Object?> get props => [];
}

class InitLeadCheckInStatusEvent extends LeadCheckInEvent {
  final int customerId;
  const InitLeadCheckInStatusEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class FetchLeadCheckInReportsEvent extends LeadCheckInEvent {
  final String? fromDate;
  final String? toDate;
  final String userId;
  const FetchLeadCheckInReportsEvent({
    this.fromDate,
    this.toDate,
    required this.userId,
  });
  @override
  List<Object?> get props => [fromDate, toDate, userId];
}

class SaveLeadCheckInEvent extends LeadCheckInEvent {
  final Map<String, dynamic> payload;
  final int customerId;
  final bool isCheckIn;
  const SaveLeadCheckInEvent({
    required this.payload,
    required this.customerId,
    required this.isCheckIn,
  });
  @override
  List<Object?> get props => [payload, customerId, isCheckIn];
}

class LeadCheckInState extends Equatable {
  final bool isLoading;
  final bool isSaving;
  final bool isCheckedIn;
  final List<LeadCheckIn> reports;
  final bool? lastActionIsCheckIn;
  final String? errorMessage;

  const LeadCheckInState({
    this.isLoading = false,
    this.isSaving = false,
    this.isCheckedIn = false,
    this.reports = const [],
    this.lastActionIsCheckIn,
    this.errorMessage,
  });

  LeadCheckInState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? isCheckedIn,
    List<LeadCheckIn>? reports,
    bool? lastActionIsCheckIn,
    bool clearLastAction = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LeadCheckInState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
      reports: reports ?? this.reports,
      lastActionIsCheckIn: clearLastAction
          ? null
          : (lastActionIsCheckIn ?? this.lastActionIsCheckIn),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSaving,
        isCheckedIn,
        reports,
        lastActionIsCheckIn,
        errorMessage,
      ];
}

class LeadCheckInBloc extends Bloc<LeadCheckInEvent, LeadCheckInState> {
  final LeadsRepository _repository;
  final StorageService _storageService;

  LeadCheckInBloc(this._repository, this._storageService)
      : super(const LeadCheckInState()) {
    on<InitLeadCheckInStatusEvent>(_onInitLocalStatus);
    on<FetchLeadCheckInReportsEvent>(_onFetchReports);
    on<SaveLeadCheckInEvent>(_onSaveCheckIn);
  }

  void _onInitLocalStatus(
    InitLeadCheckInStatusEvent event,
    Emitter<LeadCheckInState> emit,
  ) {
    final userId = _storageService.userId;
    final checkedIn =
        _storageService.getBool('lead_checked_in_${userId}_${event.customerId}') ??
            false;
    emit(state.copyWith(isCheckedIn: checkedIn, clearLastAction: true));
  }

  Future<void> _onFetchReports(
    FetchLeadCheckInReportsEvent event,
    Emitter<LeadCheckInState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final list = await _repository.fetchLeadCheckInReports(
        fromDate: event.fromDate,
        toDate: event.toDate,
        userId: event.userId,
      );
      emit(state.copyWith(isLoading: false, reports: list));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onSaveCheckIn(
    SaveLeadCheckInEvent event,
    Emitter<LeadCheckInState> emit,
  ) async {
    emit(state.copyWith(isSaving: true, clearError: true, clearLastAction: true));
    try {
      final ok = await _repository.saveLeadCheckIn(event.payload);
      if (ok) {
        final userId = _storageService.userId;
        await _storageService.setBool(
          'lead_checked_in_${userId}_${event.customerId}',
          event.isCheckIn,
        );
        emit(state.copyWith(
          isSaving: false,
          isCheckedIn: event.isCheckIn,
          lastActionIsCheckIn: event.isCheckIn,
        ));
      } else {
        emit(state.copyWith(
          isSaving: false,
          errorMessage: 'Failed to save check-in',
        ));
      }
    } catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: e.toString()));
    }
  }
}
