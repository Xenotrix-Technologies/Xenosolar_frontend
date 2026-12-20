import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/application/notifications/notification_bloc.dart';
import 'package:xeno_crm_flutter/presentation/notifications/widgets/notification_widget.dart';

class NotificationOverlay extends StatelessWidget {
  const NotificationOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationBloc, NotificationState>(
      builder: (context, state) {
        if (state.toastNotifications.isEmpty) {
          return const SizedBox.shrink();
        }

        return Positioned(
          top: 20,
          right: 20,
          child: SizedBox(
            width: 320,
            child: Column(
              children: state.toastNotifications.map((notification) {
                return NotificationWidget(
                  notification: notification,
                  onDismiss: () => context.read<NotificationBloc>().add(
                        RemoveToastNotificationEvent(
                          int.parse(notification.notificationId!),
                        ),
                      ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
