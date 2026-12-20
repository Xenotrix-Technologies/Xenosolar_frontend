import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_details_bloc.dart';
import 'package:xeno_crm_flutter/application/notifications/notification_bloc.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/notifications/entities/app_notification.dart';
import 'package:xeno_crm_flutter/infrastructure/notifications/socket_service.dart';
import 'package:xeno_crm_flutter/presentation/customers/pages/customer_details_page.dart';
import 'package:xeno_crm_flutter/presentation/tasks/widgets/task_details_page_phone.dart';
import 'package:xeno_crm_flutter/presentation/tasks/widgets/task_details_widget.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool viewProfile = false;
  bool viewFollowUp = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DropDownBloc>()
        ..add(const LoadFollowUpStatusEvent('1'))
        ..add(const LoadUserDetailsEvent());
      sl<SocketService>().getNotifications();
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationBloc>().state;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWeb = AppStyles.isWebScreen(context);

    return Scaffold(
      key: _scaffoldKey,
      body: _buildBody(provider, isWeb, screenWidth),
    );
  }

  Widget _buildBody(
      NotificationState provider, bool isWeb, double screenWidth) {
    final items = provider.notificationsList;

    if (items.isEmpty) {
      return _buildEmptyState(isWeb);
    }

    if (isWeb) {
      return _buildWebLayout(items, screenWidth);
    } else {
      return _buildMobileLayout(items);
    }
  }

  Widget _buildEmptyState(bool isWeb) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header section with back button
            Row(
              children: [
                InkWell(
                  onTap: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      context.go(RouteNames.home);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      size: 20,
                      color: AppColors.textGrey4,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Recent Notifications',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                ),
              ],
            ),
            // Empty state content
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_none,
                      size: isWeb ? 80 : 60,
                      color: AppColors.surfaceMuted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No notifications',
                      style: TextStyle(
                        fontSize: isWeb ? 18 : 16,
                        color: AppColors.greyMid,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isWeb) ...[
                      const SizedBox(height: 8),
                      Text(
                        'You\'re all caught up!',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.greyMid,
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebLayout(List<AppNotification> items, double screenWidth) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header section for web
          Row(
            children: [
              InkWell(
                onTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    context.go(RouteNames.home);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.arrow_back,
                    size: 20,
                    color: AppColors.textGrey4,
                  ),
                ),
              ),
              SizedBox(
                width: 8,
              ),
              Text(
                'Recent Notifications',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
              ),
              Spacer(),
              // Mark All as Read button
              TextButton(
                onPressed: () {
                  sl<SocketService>().readNotification(id: 0);
                },
                child: Text(
                  'Mark All as Read',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Notifications list
          Expanded(
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final n = items[index];
                return _NotificationTile(
                  notification: n,
                  isWeb: true,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(List<AppNotification> items) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header section for mobile
          SizedBox(
            height: 24,
          ),
          Row(
            children: [
              InkWell(
                onTap: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    context.go(RouteNames.home);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(
                    Icons.arrow_back,
                    size: 20,
                    color: AppColors.textGrey4,
                  ),
                ),
              ),
              SizedBox(
                width: 8,
              ),
              Text(
                'Recent Notifications',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  sl<SocketService>().readNotification(id: 0);
                },
                child: Text(
                  'Mark All as Read',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          // const SizedBox(height: 24),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final n = items[index];
                return _NotificationTile(
                  notification: n,
                  isWeb: false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatefulWidget {
  final AppNotification notification;
  final bool isWeb;

  const _NotificationTile({
    required this.notification,
    this.isWeb = false,
  });

  @override
  State<_NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<_NotificationTile> {
  final bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final created = widget.notification.createdAt;
    final createdStr = created != null
        ? DateFormat('yyyy-MM-dd HH:mm').format(DateTime.parse(created))
        : '';

    if (widget.isWeb) {
      return _buildWebTile(createdStr);
    } else {
      return _buildMobileTile(createdStr);
    }
  }

  Widget _buildWebTile(String createdStr) {
    final customerDetailsBloc = context.read<CustomerDetailsBloc>();
    final leadDetailsBloc = context.read<LeadDetailsBloc>();
    final isRead = widget.notification.isRead == '1';

    return InkWell(
      onTap: () {
        // Mark notification as read when clicked
        sl<SocketService>().readNotification(
            id: int.tryParse(widget.notification.notificationId ?? '0'));

        final customerId =
            int.tryParse(widget.notification.customerId?.toString() ?? '0') ??
                0;
        final taskId =
            int.tryParse(widget.notification.masterId?.toString() ?? '0') ?? 0;
        final redirectId =
            int.tryParse(widget.notification.redirectId?.toString() ?? '0') ??
                0;

        customerDetailsBloc.add(SetCustomerDetailsIdEvent(customerId));

        if (redirectId == 3 || redirectId == 4) {
          // task or task update status
          customerDetailsBloc.add(LoadTaskDetailsEvent(taskId.toString()));
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return TaskDetailsWidget(
                taskId: taskId.toString(),
                customerId: customerId.toString(),
                showEdit: false,
              );
            },
          );
        } else if (redirectId == 1 || redirectId == 2) {
          // lead or followup
          leadDetailsBloc.add(FetchLeadDetailsEvent(customerId.toString()));
          ProviderScope.containerOf(context, listen: false)
              .read(sidebarProvider.notifier)
              .setName('Lead /');
          context.push('/customerDetails/$customerId/false');
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _isHovered
              ? (isRead ? AppColors.surfaceSubtle : AppColors.surfaceSubtle)
              : (isRead ? AppColors.surfaceSubtle : AppColors.transparent),
          borderRadius: BorderRadius.circular(4),
          border:
              isRead ? Border.all(color: AppColors.surfaceMuted!, width: 1) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isRead ? AppColors.surfaceSubtle : AppColors.infoSurface,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(
                Icons.notifications,
                color: isRead ? AppColors.greyMid : AppColors.navy,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and timestamp row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          widget.notification.titleNew ?? '',
                          style: TextStyle(
                            fontWeight:
                                isRead ? FontWeight.w500 : FontWeight.w600,
                            fontSize: 16,
                            color: isRead ? AppColors.greyMid : AppColors.ink,
                          ),
                        ),
                      ),
                      if (createdStr.isNotEmpty)
                        Text(
                          _formatTimeForWeb(createdStr),
                          style: TextStyle(
                            color: AppColors.greyMid,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if ((widget.notification.body ?? '').isNotEmpty) ...[
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: () {
                        sl<SocketService>().readNotification(
                            id: int.tryParse(
                                widget.notification.notificationId ?? '0'));
                      },
                      child: Builder(
                        builder: (context) {
                          final message = widget.notification.body ?? '';
                          final parts = message.split('for');
                          String before = '';
                          String name = '';
                          String after = '';

                          if (parts.length > 1) {
                            before = parts[0]; // "a new lead "
                            final nameAndRest =
                                parts[1].split('has been created');
                            if (nameAndRest.isNotEmpty) {
                              name = nameAndRest[0].trim(); // "ravi"
                            }
                            if (nameAndRest.length > 1) {
                              after = 'has been created';
                            }
                          }

                          return RichText(
                            text: TextSpan(
                              style: TextStyle(
                                color: isRead
                                    ? AppColors.greyMid
                                    : AppColors.slate,
                                fontSize: 14,
                              ),
                              children: [
                                TextSpan(text: "$before "), // normal text
                                WidgetSpan(
                                  child: Text(
                                    name,
                                    style: TextStyle(
                                      color: isRead
                                          ? AppColors.greyMid
                                          : AppColors.navy,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                                TextSpan(text: " $after"), // rest of message
                              ],
                            ),
                          );
                        },
                      ),
                    )
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileTile(String createdStr) {
    final customerDetailsBloc = context.read<CustomerDetailsBloc>();
    final leadDetailsBloc = context.read<LeadDetailsBloc>();
    final isRead = widget.notification.isRead == '1';

    return Card(
      elevation: isRead ? 1 : 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: isRead
            ? BorderSide(color: AppColors.surfaceMuted!, width: 1)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () {
          // Mark notification as read when clicked
          sl<SocketService>().readNotification(
              id: int.tryParse(widget.notification.notificationId ?? '0'));

          final customerId =
              int.tryParse(widget.notification.customerId?.toString() ?? '0') ??
                  0;
          final taskId =
              int.tryParse(widget.notification.masterId?.toString() ?? '0') ??
                  0;
          final redirectId =
              int.tryParse(widget.notification.redirectId?.toString() ?? '0') ??
                  0;

          customerDetailsBloc.add(SetCustomerDetailsIdEvent(customerId));

          if (redirectId == 3 || redirectId == 4) {
            // task or task update status
            customerDetailsBloc.add(LoadTaskDetailsEvent(taskId.toString()));
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return TaskDetailsPagePhone(
                  taskId: taskId.toString(),
                  customerId: customerId.toString(),
                  taskMasterId: taskId.toString(),
                );
              },
            );
          } else if (redirectId == 1 || redirectId == 2) {
            // lead or followup
            leadDetailsBloc.add(FetchLeadDetailsEvent(customerId.toString()));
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
        },
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: isRead ? AppColors.surfaceSubtle : AppColors.infoSurface,
            child: Icon(
              Icons.notifications,
              color: isRead ? AppColors.greyMid : AppColors.navy,
              size: 20,
            ),
          ),
          title: Text(
            widget.notification.title ?? '',
            style: TextStyle(
              fontWeight: isRead ? FontWeight.w500 : FontWeight.w600,
              fontSize: 16,
              color: isRead ? AppColors.greyMid : AppColors.ink,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((widget.notification.body ?? '').isNotEmpty) ...[
                const SizedBox(height: 4),
                Builder(
                  builder: (context) {
                    final message = widget.notification.body ?? '';
                    final parts = message.split('for');
                    String before = '';
                    String name = '';
                    String after = '';

                    if (parts.length > 1) {
                      before = parts[0]; // "a new lead "
                      final nameAndRest = parts[1].split('has been created');
                      if (nameAndRest.isNotEmpty) {
                        name = nameAndRest[0].trim(); // "ravi"
                      }
                      if (nameAndRest.length > 1) {
                        after = 'has been created';
                      }
                    }

                    return RichText(
                      text: TextSpan(
                        style: TextStyle(
                          color: isRead ? AppColors.greyMid : AppColors.slate,
                          fontSize: 14,
                        ),
                        children: [
                          TextSpan(text: "$before "), // normal text
                          WidgetSpan(
                            child: Text(
                              name,
                              style: TextStyle(
                                color: isRead ? AppColors.greyMid : AppColors.navy,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                          TextSpan(text: " $after"), // rest of message
                        ],
                      ),
                    );
                  },
                )
              ],
              if (createdStr.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  createdStr,
                  style: TextStyle(
                    color: AppColors.greyMid,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimeForWeb(String createdStr) {
    try {
      final dateTime = DateTime.parse(createdStr.replaceAll(' ', 'T'));
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inDays > 0) {
        return '${difference.inDays}d ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}h ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes}m ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return createdStr;
    }
  }
}
