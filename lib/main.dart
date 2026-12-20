import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xeno_crm_flutter/application/auth/auth_bloc.dart';
import 'package:xeno_crm_flutter/application/auth/auth_state.dart';
import 'package:xeno_crm_flutter/application/core/audio_file_bloc.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/core/image_upload_bloc.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/amc_form_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/task_form_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/quotation_form_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/invoice_tab_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/invoice_tab_form_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/payment_schedule_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_state.dart';
import 'package:xeno_crm_flutter/application/feedback/feedback_bloc.dart';
import 'package:xeno_crm_flutter/application/forms/form_settings_bloc.dart';
import 'package:xeno_crm_flutter/application/forms/form_settings_bloc.dart' as forms;
import 'package:xeno_crm_flutter/application/inventory/expense_bloc.dart';
import 'package:xeno_crm_flutter/application/inventory/inventory_bloc.dart';
import 'package:xeno_crm_flutter/application/inventory/stock_return_bloc.dart';
import 'package:xeno_crm_flutter/application/inventory/stock_use_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_check_in_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_details_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_search_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_state.dart';
import 'package:xeno_crm_flutter/application/notifications/notification_bloc.dart';
import 'package:xeno_crm_flutter/application/process_flow/process_flow_bloc.dart';
import 'package:xeno_crm_flutter/application/process_flow/process_flow_form_bloc.dart';
import 'package:xeno_crm_flutter/application/reports/attendance_report_bloc.dart';
import 'package:xeno_crm_flutter/application/reports/reports_bloc.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/application/settings/settings_form_bloc.dart';
import 'package:xeno_crm_flutter/application/tasks/task_bloc.dart';
import 'package:xeno_crm_flutter/application/tasks/task_page_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_theme.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/firebase_options.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/infrastructure/core/navigation_context_service.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/notifications/fcm_service.dart';
import 'package:xeno_crm_flutter/presentation/routing/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initDependencies();

  // Initialize dynamic base URL from storage
  if (ApiConfig.isCompanyCode) {
    ApiConfig.updateBaseUrl('');
    final storedUrl = sl<StorageService>().companyBaseUrl;
    if (storedUrl.isNotEmpty) {
      ApiConfig.updateBaseUrl(storedUrl);
    }
  }

  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    final fcmService = sl<FcmService>();
    await fcmService.initialize();

    runApp(
      const ProviderScope(
        child: MyApp(),
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await fcmService.handleInitialMessage();
    });
  } else {
    runApp(
      const ProviderScope(
        child: MyApp(),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final navContext = sl<NavigationContextService>();
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => sl<AuthBloc>()),
        BlocProvider<AudioFileBloc>(create: (_) => sl<AudioFileBloc>()),
        BlocProvider<ImageUploadBloc>(create: (_) => sl<ImageUploadBloc>()),
        BlocProvider<PermissionBloc>(create: (_) => sl<PermissionBloc>()),
        BlocProvider<DropDownBloc>(create: (_) => sl<DropDownBloc>()),
        BlocProvider<NotificationBloc>.value(value: sl<NotificationBloc>()),
        BlocProvider<DashboardBloc>(create: (_) => sl<DashboardBloc>()),
        BlocProvider<LeadsBloc>(create: (_) => sl<LeadsBloc>()),
        BlocProvider<LeadDetailsBloc>(create: (_) => sl<LeadDetailsBloc>()),
        BlocProvider<LeadCheckInBloc>(create: (_) => sl<LeadCheckInBloc>()),
        BlocProvider<LeadSearchBloc>(create: (_) => sl<LeadSearchBloc>()),
        BlocProvider<CustomerBloc>(create: (_) => sl<CustomerBloc>()),
        BlocProvider<CustomerDetailsBloc>(
            create: (_) => sl<CustomerDetailsBloc>()),
        BlocProvider<QuotationFormBloc>(
            create: (_) => sl<QuotationFormBloc>()),
        BlocProvider<AmcFormBloc>(create: (_) => sl<AmcFormBloc>()),
        BlocProvider<StockReturnBloc>(
            create: (_) => sl<StockReturnBloc>()),
        BlocProvider<TaskFormBloc>(create: (_) => sl<TaskFormBloc>()),
        BlocProvider<InvoiceTabBloc>(create: (_) => sl<InvoiceTabBloc>()),
        BlocProvider<InvoiceTabFormBloc>(
            create: (_) => sl<InvoiceTabFormBloc>()),
        BlocProvider<PaymentScheduleBloc>(
            create: (_) => sl<PaymentScheduleBloc>()),
        BlocProvider<TaskBloc>(create: (_) => sl<TaskBloc>()),
        BlocProvider<TaskPageBloc>(create: (_) => sl<TaskPageBloc>()),
        BlocProvider<ProcessFlowBloc>(create: (_) => sl<ProcessFlowBloc>()),
        BlocProvider<ProcessFlowFormBloc>(
            create: (_) => sl<ProcessFlowFormBloc>()),
        BlocProvider<FormSettingsBloc>(
            create: (_) =>
                sl<FormSettingsBloc>()..add(const forms.FetchAvailableFieldsEvent())),
        BlocProvider<FeedbackBloc>(create: (_) => sl<FeedbackBloc>()),
        BlocProvider<InventoryBloc>(create: (_) => sl<InventoryBloc>()),
        BlocProvider<ExpenseBloc>(create: (_) => sl<ExpenseBloc>()),
        BlocProvider<StockUseBloc>(create: (_) => sl<StockUseBloc>()),
        BlocProvider<SettingsBloc>(create: (_) => sl<SettingsBloc>()),
        BlocProvider<SettingsFormBloc>(create: (_) => sl<SettingsFormBloc>()),
        BlocProvider<ReportsBloc>(create: (_) => sl<ReportsBloc>()),
        BlocProvider<AttendanceReportBloc>(
            create: (_) => sl<AttendanceReportBloc>()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<CustomerBloc, CustomerState>(
            listenWhen: (prev, curr) =>
                curr.errorMessage != null &&
                curr.errorMessage!.isNotEmpty &&
                curr.errorMessage != prev.errorMessage,
            listener: (_, state) =>
                _showErrorSnackBar(navContext, state.errorMessage!),
          ),
          BlocListener<CustomerDetailsBloc, CustomerDetailsState>(
            listenWhen: (prev, curr) =>
                curr.errorMessage != null &&
                curr.errorMessage!.isNotEmpty &&
                curr.errorMessage != prev.errorMessage,
            listener: (_, state) =>
                _showErrorSnackBar(navContext, state.errorMessage!),
          ),
          BlocListener<InvoiceTabBloc, InvoiceTabState>(
            listenWhen: (prev, curr) =>
                curr.errorMessage != null &&
                curr.errorMessage!.isNotEmpty &&
                curr.errorMessage != prev.errorMessage,
            listener: (_, state) =>
                _showErrorSnackBar(navContext, state.errorMessage!),
          ),
          BlocListener<DashboardBloc, DashboardState>(
            listenWhen: (prev, curr) =>
                curr.errorMessage != null &&
                curr.errorMessage!.isNotEmpty &&
                curr.errorMessage != prev.errorMessage,
            listener: (_, state) =>
                _showErrorSnackBar(navContext, state.errorMessage!),
          ),
          BlocListener<InventoryBloc, InventoryState>(
            listenWhen: (prev, curr) =>
                curr.errorMessage != null &&
                curr.errorMessage!.isNotEmpty &&
                curr.errorMessage != prev.errorMessage,
            listener: (_, state) =>
                _showErrorSnackBar(navContext, state.errorMessage!),
          ),
          BlocListener<LeadsBloc, LeadsState>(
            listenWhen: (prev, curr) =>
                curr.errorMessage != null &&
                curr.errorMessage!.isNotEmpty &&
                curr.errorMessage != prev.errorMessage,
            listener: (_, state) =>
                _showErrorSnackBar(navContext, state.errorMessage!),
          ),
          BlocListener<LeadDetailsBloc, LeadDetailsState>(
            listenWhen: (prev, curr) =>
                curr.errorMessage != null &&
                curr.errorMessage!.isNotEmpty &&
                curr.errorMessage != prev.errorMessage,
            listener: (_, state) =>
                _showErrorSnackBar(navContext, state.errorMessage!),
          ),
          BlocListener<LeadCheckInBloc, LeadCheckInState>(
            listenWhen: (prev, curr) =>
                curr.errorMessage != null &&
                curr.errorMessage!.isNotEmpty &&
                curr.errorMessage != prev.errorMessage,
            listener: (_, state) =>
                _showErrorSnackBar(navContext, state.errorMessage!),
          ),
          BlocListener<LeadSearchBloc, LeadSearchState>(
            listenWhen: (prev, curr) =>
                curr.errorMessage != null &&
                curr.errorMessage!.isNotEmpty &&
                curr.errorMessage != prev.errorMessage,
            listener: (_, state) =>
                _showErrorSnackBar(navContext, state.errorMessage!),
          ),
          BlocListener<TaskBloc, TaskState>(
            listenWhen: (prev, curr) =>
                curr.errorMessage != null &&
                curr.errorMessage!.isNotEmpty &&
                curr.errorMessage != prev.errorMessage,
            listener: (_, state) =>
                _showErrorSnackBar(navContext, state.errorMessage!),
          ),
        ],
        child: BlocBuilder<AuthBloc, AuthState>(
          buildWhen: (prev, curr) => prev.displayTitle != curr.displayTitle,
          builder: (context, authState) {
            return MaterialApp.router(
              scrollBehavior: AppTheme.scrollBehavior,
              scaffoldMessengerKey: navContext.scaffoldMessengerKey,
              color: AppTheme.seedColor,
              title: '${authState.displayTitle} Admin',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              routerConfig: appRouter,
            );
          },
        ),
      ),
    );
  }

  void _showErrorSnackBar(
    NavigationContextService navContext,
    String message,
  ) {
    navContext.scaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
