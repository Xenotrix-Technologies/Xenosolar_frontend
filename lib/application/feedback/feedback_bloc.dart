import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class FeedbackEvent extends Equatable {
  const FeedbackEvent();
  @override
  List<Object?> get props => [];
}

class SubmitFeedbackEvent extends FeedbackEvent {
  final int rating;
  final String comment;
  const SubmitFeedbackEvent({required this.rating, required this.comment});
  @override
  List<Object?> get props => [rating, comment];
}

class FeedbackState extends Equatable {
  final bool isSubmitting;
  final bool isSubmitted;

  const FeedbackState({
    this.isSubmitting = false,
    this.isSubmitted = false,
  });

  FeedbackState copyWith({bool? isSubmitting, bool? isSubmitted}) =>
      FeedbackState(
        isSubmitting: isSubmitting ?? this.isSubmitting,
        isSubmitted: isSubmitted ?? this.isSubmitted,
      );

  @override
  List<Object?> get props => [isSubmitting, isSubmitted];
}

class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  FeedbackBloc() : super(const FeedbackState()) {
    on<SubmitFeedbackEvent>((event, emit) async {
      emit(state.copyWith(isSubmitting: true, isSubmitted: false));
      emit(state.copyWith(isSubmitting: false, isSubmitted: true));
    });
  }
}
