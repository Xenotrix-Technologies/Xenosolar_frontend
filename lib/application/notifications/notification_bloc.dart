import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/notifications/entities/app_notification.dart';

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();
  @override
  List<Object?> get props => [];
}

class SetNotificationsEvent extends NotificationEvent {
  final List<AppNotification> notifications;
  final int totalCount;
  const SetNotificationsEvent(this.notifications, this.totalCount);
  @override
  List<Object?> get props => [notifications, totalCount];
}

class AddSocketNotificationEvent extends NotificationEvent {
  final AppNotification notification;
  const AddSocketNotificationEvent(this.notification);
  @override
  List<Object?> get props => [notification];
}

class AddToastNotificationEvent extends NotificationEvent {
  final AppNotification notification;
  const AddToastNotificationEvent(this.notification);
  @override
  List<Object?> get props => [notification];
}

class RemoveToastNotificationEvent extends NotificationEvent {
  final int id;
  const RemoveToastNotificationEvent(this.id);
  @override
  List<Object?> get props => [id];
}

class ClearToastNotificationsEvent extends NotificationEvent {
  const ClearToastNotificationsEvent();
}

class MarkNotificationReadEvent extends NotificationEvent {
  final String notificationId;
  const MarkNotificationReadEvent(this.notificationId);
  @override
  List<Object?> get props => [notificationId];
}

class MarkAllNotificationsReadEvent extends NotificationEvent {
  const MarkAllNotificationsReadEvent();
}

class ClearNotificationsListEvent extends NotificationEvent {
  const ClearNotificationsListEvent();
}

class NotificationState extends Equatable {
  final List<AppNotification> toastNotifications;
  final List<AppNotification> notificationsList;
  final bool isLoading;
  final int totalCount;

  const NotificationState({
    this.toastNotifications = const [],
    this.notificationsList = const [],
    this.isLoading = false,
    this.totalCount = 0,
  });

  int get unreadCount =>
      notificationsList.where((n) => n.isRead == '0').length;

  List<AppNotification> get unreadNotifications =>
      notificationsList.where((n) => n.isRead == '0').toList();

  NotificationState copyWith({
    List<AppNotification>? toastNotifications,
    List<AppNotification>? notificationsList,
    bool? isLoading,
    int? totalCount,
  }) {
    return NotificationState(
      toastNotifications: toastNotifications ?? this.toastNotifications,
      notificationsList: notificationsList ?? this.notificationsList,
      isLoading: isLoading ?? this.isLoading,
      totalCount: totalCount ?? this.totalCount,
    );
  }

  @override
  List<Object?> get props =>
      [toastNotifications, notificationsList, isLoading, totalCount];
}

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc() : super(const NotificationState()) {
    on<SetNotificationsEvent>(_onSetNotifications);
    on<AddSocketNotificationEvent>(_onAddSocketNotification);
    on<AddToastNotificationEvent>(_onAddToastNotification);
    on<RemoveToastNotificationEvent>(_onRemoveToastNotification);
    on<ClearToastNotificationsEvent>(_onClearToastNotifications);
    on<MarkNotificationReadEvent>(_onMarkNotificationRead);
    on<MarkAllNotificationsReadEvent>(_onMarkAllNotificationsRead);
    on<ClearNotificationsListEvent>(_onClearNotificationsList);
  }

  List<AppNotification> _sortByDate(List<AppNotification> list) {
    final sorted = List<AppNotification>.from(list);
    sorted.sort((a, b) {
      if (a.createdAt == null || b.createdAt == null) return 0;
      try {
        final dateA = DateTime.parse(a.createdAt!);
        final dateB = DateTime.parse(b.createdAt!);
        return dateB.compareTo(dateA);
      } catch (_) {
        return 0;
      }
    });
    return sorted;
  }

  void _onSetNotifications(
    SetNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) {
    final sorted = _sortByDate(event.notifications);
    emit(state.copyWith(
      notificationsList: sorted,
      totalCount: event.totalCount,
      isLoading: false,
    ));
  }

  void _onAddSocketNotification(
    AddSocketNotificationEvent event,
    Emitter<NotificationState> emit,
  ) {
    final list = List<AppNotification>.from(state.notificationsList);
    final existingIndex = list.indexWhere(
      (n) => n.notificationId == event.notification.notificationId,
    );
    if (existingIndex != -1) {
      list[existingIndex] = event.notification;
    } else {
      list.insert(0, event.notification);
    }
    emit(state.copyWith(notificationsList: _sortByDate(list)));
    add(AddToastNotificationEvent(event.notification));
  }

  Future<void> _onAddToastNotification(
    AddToastNotificationEvent event,
    Emitter<NotificationState> emit,
  ) async {
    final toasts = List<AppNotification>.from(state.toastNotifications)
      ..add(event.notification);
    emit(state.copyWith(toastNotifications: toasts));

    final idStr = event.notification.notificationId;
    if (idStr != null) {
      final parsedId = int.tryParse(idStr);
      if (parsedId != null) {
        Future.delayed(const Duration(seconds: 5), () {
          if (!isClosed) {
            add(RemoveToastNotificationEvent(parsedId));
          }
        });
      }
    }
  }

  void _onRemoveToastNotification(
    RemoveToastNotificationEvent event,
    Emitter<NotificationState> emit,
  ) {
    final toasts = List<AppNotification>.from(state.toastNotifications)
      ..removeWhere(
        (n) => int.tryParse(n.notificationId ?? '') == event.id,
      );
    emit(state.copyWith(toastNotifications: toasts));
  }

  void _onClearToastNotifications(
    ClearToastNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) {
    emit(state.copyWith(toastNotifications: const []));
  }

  void _onMarkNotificationRead(
    MarkNotificationReadEvent event,
    Emitter<NotificationState> emit,
  ) {
    final list = List<AppNotification>.from(state.notificationsList);
    final index =
        list.indexWhere((n) => n.notificationId == event.notificationId);
    if (index != -1) {
      list[index] = list[index].copyWith(isRead: '1');
      final unread = list.where((n) => n.isRead == '0').length;
      emit(state.copyWith(notificationsList: list, totalCount: unread));
    }
  }

  void _onMarkAllNotificationsRead(
    MarkAllNotificationsReadEvent event,
    Emitter<NotificationState> emit,
  ) {
    final list = state.notificationsList
        .map((n) => n.isRead == '0' ? n.copyWith(isRead: '1') : n)
        .toList();
    final unread = list.where((n) => n.isRead == '0').length;
    emit(state.copyWith(notificationsList: list, totalCount: unread));
  }

  void _onClearNotificationsList(
    ClearNotificationsListEvent event,
    Emitter<NotificationState> emit,
  ) {
    emit(state.copyWith(notificationsList: const []));
  }
}
