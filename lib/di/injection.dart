import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xeno_crm_flutter/application/auth/auth_bloc.dart';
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
import 'package:xeno_crm_flutter/application/feedback/feedback_bloc.dart';
import 'package:xeno_crm_flutter/application/forms/form_settings_bloc.dart';
import 'package:xeno_crm_flutter/application/inventory/expense_bloc.dart';
import 'package:xeno_crm_flutter/application/inventory/inventory_bloc.dart';
import 'package:xeno_crm_flutter/application/inventory/stock_return_bloc.dart';
import 'package:xeno_crm_flutter/application/inventory/stock_use_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_check_in_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_details_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_search_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_bloc.dart';
import 'package:xeno_crm_flutter/application/notifications/notification_bloc.dart';
import 'package:xeno_crm_flutter/application/process_flow/process_flow_bloc.dart';
import 'package:xeno_crm_flutter/application/process_flow/process_flow_form_bloc.dart';
import 'package:xeno_crm_flutter/application/reports/attendance_report_bloc.dart';
import 'package:xeno_crm_flutter/application/reports/reports_bloc.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/application/settings/settings_form_bloc.dart';
import 'package:xeno_crm_flutter/application/tasks/task_bloc.dart';
import 'package:xeno_crm_flutter/application/tasks/task_page_bloc.dart';
import 'package:xeno_crm_flutter/domain/auth/repositories/auth_repository.dart';
import 'package:xeno_crm_flutter/domain/core/repositories/dropdown_repository.dart';
import 'package:xeno_crm_flutter/domain/core/repositories/permission_repository.dart';
import 'package:xeno_crm_flutter/domain/customers/repositories/customer_repository.dart';
import 'package:xeno_crm_flutter/domain/dashboard/repositories/dashboard_repository.dart';
import 'package:xeno_crm_flutter/domain/forms/repositories/forms_repository.dart';
import 'package:xeno_crm_flutter/domain/inventory/repositories/inventory_repository.dart';
import 'package:xeno_crm_flutter/domain/leads/repositories/leads_repository.dart';
import 'package:xeno_crm_flutter/domain/process_flow/repositories/process_flow_repository.dart';
import 'package:xeno_crm_flutter/domain/reports/repositories/reports_repository.dart';
import 'package:xeno_crm_flutter/domain/settings/repositories/settings_repository.dart';
import 'package:xeno_crm_flutter/domain/tasks/repositories/tasks_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/auth/datasources/auth_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/auth/repositories/auth_repository_impl.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';
import 'package:xeno_crm_flutter/infrastructure/core/datasources/dropdown_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/core/navigation_context_service.dart';
import 'package:xeno_crm_flutter/infrastructure/core/repositories/dropdown_repository_impl.dart';
import 'package:xeno_crm_flutter/infrastructure/core/repositories/permission_repository_impl.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/datasources/customer_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/repositories/customer_repository_impl.dart';
import 'package:xeno_crm_flutter/infrastructure/dashboard/datasources/dashboard_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/dashboard/repositories/dashboard_repository_impl.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/datasources/forms_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/repositories/forms_repository_impl.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/datasources/inventory_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/inventory/repositories/inventory_repository_impl.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/datasources/leads_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/repositories/leads_repository_impl.dart';
import 'package:xeno_crm_flutter/infrastructure/notifications/fcm_service.dart';
import 'package:xeno_crm_flutter/infrastructure/notifications/socket_service.dart';
import 'package:xeno_crm_flutter/infrastructure/process_flow/datasources/process_flow_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/process_flow/repositories/process_flow_repository_impl.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/datasources/reports_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/reports/repositories/reports_repository_impl.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/datasources/settings_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/repositories/settings_repository_impl.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/datasources/tasks_remote_datasource.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/repositories/tasks_repository_impl.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core external
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);

  // Core services
  sl.registerLazySingleton<StorageService>(
    () => StorageService(sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<NavigationContextService>(
    () => NavigationContextService(),
  );
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(
      sl<StorageService>(),
      sl<NavigationContextService>(),
    ),
  );
  sl.registerLazySingleton<PermissionRepository>(
    () => PermissionRepositoryImpl(sl<ApiClient>(), sl<StorageService>()),
  );
  sl.registerFactory<PermissionBloc>(
    () => PermissionBloc(sl<PermissionRepository>()),
  );
  sl.registerLazySingleton<DropDownRemoteDataSource>(
    () => DropDownRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<DropDownRepository>(
    () => DropDownRepositoryImpl(
      sl<DropDownRemoteDataSource>(),
      sl<StorageService>(),
    ),
  );
  sl.registerFactory<DropDownBloc>(
    () => DropDownBloc(sl<DropDownRepository>()),
  );

  // Notifications
  sl.registerLazySingleton<NotificationBloc>(() => NotificationBloc());
  sl.registerLazySingleton<SocketService>(
    () => SocketService(sl<StorageService>())
      ..attachBloc(sl<NotificationBloc>()),
  );
  sl.registerLazySingleton<FcmService>(() => FcmService());

  // Auth feature
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      sl<AuthRemoteDataSource>(),
      sl<StorageService>(),
      sl<NavigationContextService>(),
    ),
  );
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(sl<AuthRepository>()),
  );
  sl.registerFactory<AudioFileBloc>(
    () => AudioFileBloc(),
  );
  sl.registerFactory<ImageUploadBloc>(
    () => ImageUploadBloc(sl<ApiClient>()),
  );

  // Dashboard feature
  sl.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(sl<DashboardRemoteDataSource>()),
  );
  sl.registerFactory<DashboardBloc>(
    () => DashboardBloc(sl<DashboardRepository>()),
  );

  // Leads feature
  sl.registerLazySingleton<LeadsRemoteDataSource>(
    () => LeadsRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<LeadsRepository>(
    () => LeadsRepositoryImpl(sl<LeadsRemoteDataSource>()),
  );
  sl.registerFactory<LeadsBloc>(
    () => LeadsBloc(sl<LeadsRepository>(), sl<StorageService>()),
  );
  sl.registerFactory<LeadDetailsBloc>(
    () => LeadDetailsBloc(sl<LeadsRepository>()),
  );
  sl.registerFactory<LeadCheckInBloc>(
    () => LeadCheckInBloc(sl<LeadsRepository>(), sl<StorageService>()),
  );
  sl.registerFactory<LeadSearchBloc>(
    () => LeadSearchBloc(sl<LeadsRepository>()),
  );

  // Customers feature
  sl.registerLazySingleton<CustomerRemoteDataSource>(
    () => CustomerRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<CustomerRepository>(
    () => CustomerRepositoryImpl(sl<CustomerRemoteDataSource>()),
  );
  sl.registerFactory<CustomerBloc>(
    () => CustomerBloc(sl<CustomerRepository>(), sl<StorageService>()),
  );
  sl.registerFactory<CustomerDetailsBloc>(
    () => CustomerDetailsBloc(sl<CustomerRepository>()),
  );
  sl.registerFactory<QuotationFormBloc>(
    () => QuotationFormBloc(sl<ApiClient>(), sl<LeadsRepository>()),
  );
  sl.registerFactory<AmcFormBloc>(() => AmcFormBloc());
  sl.registerFactory<StockReturnBloc>(
    () => StockReturnBloc(sl<ApiClient>()),
  );
  sl.registerFactory<TaskFormBloc>(
    () => TaskFormBloc(sl<CustomerRepository>(), sl<StorageService>()),
  );
  sl.registerFactory<InvoiceTabBloc>(
    () => InvoiceTabBloc(sl<CustomerRepository>()),
  );
  sl.registerFactory<InvoiceTabFormBloc>(
    () => InvoiceTabFormBloc(sl<ApiClient>()),
  );
  sl.registerFactory<PaymentScheduleBloc>(
    () => PaymentScheduleBloc(sl<CustomerRepository>()),
  );

  // Tasks feature
  sl.registerLazySingleton<TasksRemoteDataSource>(
    () => TasksRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<TasksRepository>(
    () => TasksRepositoryImpl(sl<TasksRemoteDataSource>()),
  );
  sl.registerFactory<TaskBloc>(
    () => TaskBloc(sl<TasksRepository>(), sl<StorageService>()),
  );
  sl.registerFactory<TaskPageBloc>(
    () => TaskPageBloc(sl<ApiClient>()),
  );

  // Process Flow feature
  sl.registerLazySingleton<ProcessFlowRemoteDataSource>(
    () => ProcessFlowRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<ProcessFlowRepository>(
    () => ProcessFlowRepositoryImpl(sl<ProcessFlowRemoteDataSource>()),
  );
  sl.registerFactory<ProcessFlowBloc>(
    () => ProcessFlowBloc(sl<ProcessFlowRepository>()),
  );
  sl.registerFactory<ProcessFlowFormBloc>(
    () => ProcessFlowFormBloc(sl<ApiClient>()),
  );

  // Forms feature
  sl.registerLazySingleton<FormsRemoteDataSource>(
    () => FormsRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<FormsRepository>(
    () => FormsRepositoryImpl(sl<FormsRemoteDataSource>()),
  );
  sl.registerFactory<FormSettingsBloc>(
    () => FormSettingsBloc(sl<FormsRepository>()),
  );

  // Feedback feature
  sl.registerFactory<FeedbackBloc>(() => FeedbackBloc());

  // Inventory feature
  sl.registerLazySingleton<InventoryRemoteDataSource>(
    () => InventoryRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<InventoryRepository>(
    () => InventoryRepositoryImpl(sl<InventoryRemoteDataSource>()),
  );
  sl.registerFactory<InventoryBloc>(
    () => InventoryBloc(sl<InventoryRepository>()),
  );
  sl.registerFactory<ExpenseBloc>(
    () => ExpenseBloc(sl<ApiClient>()),
  );
  sl.registerFactory<StockUseBloc>(
    () => StockUseBloc(sl<ApiClient>()),
  );

  // Settings feature
  sl.registerLazySingleton<SettingsRemoteDataSource>(
    () => SettingsRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl<SettingsRemoteDataSource>()),
  );
  sl.registerFactory<SettingsBloc>(
    () => SettingsBloc(sl<SettingsRepository>()),
  );
  sl.registerFactory<SettingsFormBloc>(
    () => SettingsFormBloc(sl<ApiClient>()),
  );

  // Reports feature
  sl.registerLazySingleton<ReportsRemoteDataSource>(
    () => ReportsRemoteDataSource(sl<ApiClient>()),
  );
  sl.registerLazySingleton<ReportsRepository>(
    () => ReportsRepositoryImpl(sl<ReportsRemoteDataSource>()),
  );
  sl.registerFactory<ReportsBloc>(
    () => ReportsBloc(sl<ReportsRepository>()),
  );
  sl.registerFactory<AttendanceReportBloc>(
    () => AttendanceReportBloc(sl<ApiClient>()),
  );
}
