import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/leads/repositories/leads_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/follow_up_history.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/lead_details_model.dart';

abstract class LeadDetailsEvent extends Equatable {
  const LeadDetailsEvent();
  @override
  List<Object?> get props => [];
}

class FetchLeadDetailsEvent extends LeadDetailsEvent {
  final String customerId;
  const FetchLeadDetailsEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class FetchFollowUpHistoryEvent extends LeadDetailsEvent {
  final String customerId;
  const FetchFollowUpHistoryEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class LeadDetailsState extends Equatable {
  final bool isLoading;
  final bool isHistoryLoading;
  final LeadDetails? leadDetails;
  final List<FollowUpHistory> followUpHistory;
  final String? errorMessage;

  const LeadDetailsState({
    this.isLoading = false,
    this.isHistoryLoading = false,
    this.leadDetails,
    this.followUpHistory = const [],
    this.errorMessage,
  });

  LeadDetailsState copyWith({
    bool? isLoading,
    bool? isHistoryLoading,
    LeadDetails? leadDetails,
    List<FollowUpHistory>? followUpHistory,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LeadDetailsState(
      isLoading: isLoading ?? this.isLoading,
      isHistoryLoading: isHistoryLoading ?? this.isHistoryLoading,
      leadDetails: leadDetails ?? this.leadDetails,
      followUpHistory: followUpHistory ?? this.followUpHistory,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isHistoryLoading,
        leadDetails,
        followUpHistory,
        errorMessage,
      ];
}

class LeadDetailsBloc extends Bloc<LeadDetailsEvent, LeadDetailsState> {
  final LeadsRepository _repository;

  LeadDetailsBloc(this._repository) : super(const LeadDetailsState()) {
    on<FetchLeadDetailsEvent>(_onFetchLeadDetails);
    on<FetchFollowUpHistoryEvent>(_onFetchFollowUpHistory);
  }

  Future<void> _onFetchLeadDetails(
    FetchLeadDetailsEvent event,
    Emitter<LeadDetailsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final details = await _repository.fetchLeadDetails(event.customerId);
      emit(state.copyWith(isLoading: false, leadDetails: details));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onFetchFollowUpHistory(
    FetchFollowUpHistoryEvent event,
    Emitter<LeadDetailsState> emit,
  ) async {
    emit(state.copyWith(isHistoryLoading: true, clearError: true));
    try {
      final history = await _repository.fetchFollowUpHistory(event.customerId);
      emit(state.copyWith(isHistoryLoading: false, followUpHistory: history));
    } catch (e) {
      emit(state.copyWith(isHistoryLoading: false, errorMessage: e.toString()));
    }
  }
}
