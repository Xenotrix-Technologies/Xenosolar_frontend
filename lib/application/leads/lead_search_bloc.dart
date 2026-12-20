import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/leads/repositories/leads_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_lead_by_contact_model.dart';

abstract class LeadSearchEvent extends Equatable {
  const LeadSearchEvent();
  @override
  List<Object?> get props => [];
}

class SearchLeadByContactEvent extends LeadSearchEvent {
  final String contactNo;
  const SearchLeadByContactEvent(this.contactNo);
  @override
  List<Object?> get props => [contactNo];
}

class ClearLeadSearchEvent extends LeadSearchEvent {
  const ClearLeadSearchEvent();
}

class LeadSearchState extends Equatable {
  final bool isLoading;
  final List<SearchLeadByContactModel> results;
  final String? errorMessage;

  const LeadSearchState({
    this.isLoading = false,
    this.results = const [],
    this.errorMessage,
  });

  LeadSearchState copyWith({
    bool? isLoading,
    List<SearchLeadByContactModel>? results,
    String? errorMessage,
    bool clearError = false,
  }) {
    return LeadSearchState(
      isLoading: isLoading ?? this.isLoading,
      results: results ?? this.results,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [isLoading, results, errorMessage];
}

class LeadSearchBloc extends Bloc<LeadSearchEvent, LeadSearchState> {
  final LeadsRepository _repository;

  LeadSearchBloc(this._repository) : super(const LeadSearchState()) {
    on<SearchLeadByContactEvent>(_onSearch);
    on<ClearLeadSearchEvent>(_onClear);
  }

  Future<void> _onSearch(
    SearchLeadByContactEvent event,
    Emitter<LeadSearchState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final list = await _repository.searchLeadByContact(event.contactNo);
      emit(state.copyWith(isLoading: false, results: list));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onClear(
    ClearLeadSearchEvent event,
    Emitter<LeadSearchState> emit,
  ) {
    emit(const LeadSearchState());
  }
}
