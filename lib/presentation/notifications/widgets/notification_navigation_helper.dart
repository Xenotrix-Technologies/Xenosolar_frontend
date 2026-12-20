import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_details_bloc.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/infrastructure/notifications/socket_service.dart';
import 'package:xeno_crm_flutter/presentation/customers/pages/customer_details_page.dart';
import 'package:xeno_crm_flutter/presentation/tasks/widgets/task_details_page_phone.dart';
import 'package:xeno_crm_flutter/presentation/tasks/widgets/task_details_widget.dart';

class NotificationNavigationHelper {
  static void navigate(
    BuildContext context, {
    required String? notificationId,
    required String? customerIdStr,
    required String? masterIdStr,
    required String? followupIdStr,
    required String? redirectIdStr,
    bool isWeb = false,
  }) {
    final int customerId = int.tryParse(customerIdStr ?? '0') ?? 0;
    final int taskId = int.tryParse(masterIdStr ?? '0') ?? 0;
    // final int followupId = int.tryParse(followupIdStr ?? '0') ?? 0;
    final int redirectId = int.tryParse(redirectIdStr ?? '0') ?? 0;

    print("--- Notification Redirection ---");
    print("customerId: $customerId");
    print("taskId: $taskId");
    print("redirectId: $redirectId");

    final customerDetailsBloc = context.read<CustomerDetailsBloc>();
    final leadDetailsBloc = context.read<LeadDetailsBloc>();

    // Mark as read
    if (notificationId != null) {
      sl<SocketService>().readNotification(id: int.tryParse(notificationId));
    }

    customerDetailsBloc.add(SetCustomerDetailsIdEvent(customerId));

    if (redirectId == 3 || redirectId == 4) {
      // task
      customerDetailsBloc.add(LoadTaskDetailsEvent(taskId.toString()));
      showDialog(
        context: context,
        builder: (BuildContext context) {
          if (isWeb) {
            return TaskDetailsWidget(
              taskId: taskId.toString(),
              customerId: customerId.toString(),
              showEdit: false,
            );
          } else {
            return TaskDetailsPagePhone(
              taskId: taskId.toString(),
              customerId: customerId.toString(),
              taskMasterId: taskId.toString(),
            );
          }
        },
      );
    } else if (redirectId == 1 || redirectId == 2) {
      // lead or followup
      leadDetailsBloc.add(FetchLeadDetailsEvent(customerId.toString()));
      ProviderScope.containerOf(context, listen: false)
          .read(sidebarProvider.notifier)
          .setName('Lead /');
      if (isWeb) {
        context.push('/customerDetails/$customerId/false');
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CustomerDetailsScreen(
              customerId: customerId.toString(),
              report: 'false',
            ),
          ),
        );
      }
    }
  }
}
