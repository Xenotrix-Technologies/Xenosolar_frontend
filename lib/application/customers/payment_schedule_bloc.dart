import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/customers/repositories/customer_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/payment_schedule_model.dart';

abstract class PaymentScheduleEvent extends Equatable {
  const PaymentScheduleEvent();
  @override
  List<Object?> get props => [];
}

class LoadPaymentSchedulesEvent extends PaymentScheduleEvent {
  final String customerId;
  const LoadPaymentSchedulesEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class SavePaymentScheduleEvent extends PaymentScheduleEvent {
  final String scheduleId;
  final String customerId;
  final String scheduleDate;
  final String scheduleAmount;
  final String description;

  const SavePaymentScheduleEvent({
    required this.scheduleId,
    required this.customerId,
    required this.scheduleDate,
    required this.scheduleAmount,
    required this.description,
  });

  @override
  List<Object?> get props =>
      [scheduleId, customerId, scheduleDate, scheduleAmount, description];
}

class DeletePaymentScheduleEvent extends PaymentScheduleEvent {
  final String scheduleId;
  final String customerId;
  const DeletePaymentScheduleEvent(this.scheduleId, this.customerId);
  @override
  List<Object?> get props => [scheduleId, customerId];
}

class PaymentScheduleState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final List<PaymentScheduleModel> schedules;
  final String? message;
  final bool isSuccess;

  const PaymentScheduleState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.schedules = const [],
    this.message,
    this.isSuccess = false,
  });

  PaymentScheduleState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<PaymentScheduleModel>? schedules,
    String? message,
    bool clearMessage = false,
    bool? isSuccess,
  }) {
    return PaymentScheduleState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      schedules: schedules ?? this.schedules,
      message: clearMessage ? null : (message ?? this.message),
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }

  @override
  List<Object?> get props =>
      [isLoading, isSubmitting, schedules, message, isSuccess];
}

class PaymentScheduleBloc
    extends Bloc<PaymentScheduleEvent, PaymentScheduleState> {
  final CustomerRepository _repository;

  PaymentScheduleBloc(this._repository)
      : super(const PaymentScheduleState()) {
    on<LoadPaymentSchedulesEvent>(_onLoad);
    on<SavePaymentScheduleEvent>(_onSave);
    on<DeletePaymentScheduleEvent>(_onDelete);
  }

  Future<void> _onLoad(
    LoadPaymentSchedulesEvent event,
    Emitter<PaymentScheduleState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearMessage: true, isSuccess: false));
    try {
      final list = await _repository.getPaymentScheduleList(event.customerId);
      emit(state.copyWith(isLoading: false, schedules: list));
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<void> _onSave(
    SavePaymentScheduleEvent event,
    Emitter<PaymentScheduleState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearMessage: true, isSuccess: false));
    try {
      final ok = await _repository.savePaymentSchedule({
        'Schedule_Id': event.scheduleId,
        'Customer_Id': event.customerId,
        'Schedule_Date': event.scheduleDate,
        'Schedule_Amount': event.scheduleAmount,
        'Description': event.description,
      });
      if (ok) {
        final list = await _repository.getPaymentScheduleList(event.customerId);
        emit(state.copyWith(
          isSubmitting: false,
          schedules: list,
          isSuccess: true,
          message: 'Payment Schedule saved successfully',
        ));
      } else {
        emit(state.copyWith(
          isSubmitting: false,
          isSuccess: false,
          message: 'Failed to save Payment Schedule',
        ));
      }
    } catch (_) {
      emit(state.copyWith(
        isSubmitting: false,
        isSuccess: false,
        message: 'Failed to save Payment Schedule',
      ));
    }
  }

  Future<void> _onDelete(
    DeletePaymentScheduleEvent event,
    Emitter<PaymentScheduleState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearMessage: true, isSuccess: false));
    try {
      final ok = await _repository.deletePaymentSchedule(event.scheduleId);
      if (ok) {
        final list = await _repository.getPaymentScheduleList(event.customerId);
        emit(state.copyWith(
          isSubmitting: false,
          schedules: list,
          message: 'Payment Schedule deleted successfully',
        ));
      } else {
        emit(state.copyWith(
          isSubmitting: false,
          message: 'Failed to delete Payment Schedule',
        ));
      }
    } catch (_) {
      emit(state.copyWith(
        isSubmitting: false,
        message: 'Failed to delete Payment Schedule',
      ));
    }
  }
}
