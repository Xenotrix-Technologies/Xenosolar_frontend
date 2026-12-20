import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/domain/customers/repositories/customer_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/amc_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/customer_invoice_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/document_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_management_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/expense_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/get_quotation_master_id_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/get_refund_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/payment_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/quotaion_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/quotation_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/reciept_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/serive_report_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/service_detail_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_customer_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_details_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_document_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_history_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/task_user_list_model.dart';
import 'package:xeno_crm_flutter/infrastructure/customers/models/user_location_model.dart';
import 'package:xeno_crm_flutter/infrastructure/dashboard/models/dashboard_dtos.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/custom_field_by_status.dart';

abstract class CustomerDetailsEvent extends Equatable {
  const CustomerDetailsEvent();
  @override
  List<Object?> get props => [];
}

class SetCustomerDetailsIdEvent extends CustomerDetailsEvent {
  final int customerId;
  const SetCustomerDetailsIdEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class LoadCustomerTasksEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadCustomerTasksEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class LoadTaskDetailsEvent extends CustomerDetailsEvent {
  final String taskId;
  const LoadTaskDetailsEvent(this.taskId);
  @override
  List<Object?> get props => [taskId];
}

class SaveCustomerTaskEvent extends CustomerDetailsEvent {
  final String customerId;
  final Map<String, dynamic> payload;
  const SaveCustomerTaskEvent(this.customerId, this.payload);
  @override
  List<Object?> get props => [customerId, payload];
}

class DeleteCustomerTaskEvent extends CustomerDetailsEvent {
  final String taskId;
  final String customerId;
  const DeleteCustomerTaskEvent(this.taskId, this.customerId);
  @override
  List<Object?> get props => [taskId, customerId];
}

class LoadCustomerTaskOverviewEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadCustomerTaskOverviewEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class LoadTaskHistoryEvent extends CustomerDetailsEvent {
  final String taskId;
  const LoadTaskHistoryEvent(this.taskId);
  @override
  List<Object?> get props => [taskId];
}

class LoadTaskUsersEvent extends CustomerDetailsEvent {
  final int taskMasterId;
  const LoadTaskUsersEvent(this.taskMasterId);
  @override
  List<Object?> get props => [taskMasterId];
}

class LoadTaskDocumentsEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadTaskDocumentsEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class LoadCustomerServicesEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadCustomerServicesEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class LoadServiceDetailsEvent extends CustomerDetailsEvent {
  final String serviceId;
  const LoadServiceDetailsEvent(this.serviceId);
  @override
  List<Object?> get props => [serviceId];
}

class SaveCustomerServiceEvent extends CustomerDetailsEvent {
  final String customerId;
  final Map<String, dynamic> payload;
  const SaveCustomerServiceEvent(this.customerId, this.payload);
  @override
  List<Object?> get props => [customerId, payload];
}

class DeleteCustomerServiceEvent extends CustomerDetailsEvent {
  final String serviceId;
  final String customerId;
  const DeleteCustomerServiceEvent(this.serviceId, this.customerId);
  @override
  List<Object?> get props => [serviceId, customerId];
}

class LoadCustomerAmcEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadCustomerAmcEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class SaveCustomerAmcEvent extends CustomerDetailsEvent {
  final String customerId;
  final Map<String, dynamic> payload;
  const SaveCustomerAmcEvent(this.customerId, this.payload);
  @override
  List<Object?> get props => [customerId, payload];
}

class DeleteCustomerAmcEvent extends CustomerDetailsEvent {
  final String amcId;
  final String customerId;
  const DeleteCustomerAmcEvent(this.amcId, this.customerId);
  @override
  List<Object?> get props => [amcId, customerId];
}

class LoadCustomerQuotationsEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadCustomerQuotationsEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class LoadQuotationByMasterIdEvent extends CustomerDetailsEvent {
  final String masterId;
  const LoadQuotationByMasterIdEvent(this.masterId);
  @override
  List<Object?> get props => [masterId];
}

class SaveCustomerQuotationEvent extends CustomerDetailsEvent {
  final String customerId;
  final Map<String, dynamic> payload;
  const SaveCustomerQuotationEvent(this.customerId, this.payload);
  @override
  List<Object?> get props => [customerId, payload];
}

class DeleteCustomerQuotationEvent extends CustomerDetailsEvent {
  final String quotationId;
  final String customerId;
  const DeleteCustomerQuotationEvent(this.quotationId, this.customerId);
  @override
  List<Object?> get props => [quotationId, customerId];
}

class LoadQuotationTypesAndFieldsEvent extends CustomerDetailsEvent {
  const LoadQuotationTypesAndFieldsEvent();
}

class LoadCustomerPaymentsEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadCustomerPaymentsEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class SaveCustomerPaymentEvent extends CustomerDetailsEvent {
  final String customerId;
  final Map<String, dynamic> payload;
  const SaveCustomerPaymentEvent(this.customerId, this.payload);
  @override
  List<Object?> get props => [customerId, payload];
}

class DeleteCustomerPaymentEvent extends CustomerDetailsEvent {
  final String paymentId;
  final String customerId;
  const DeleteCustomerPaymentEvent(this.paymentId, this.customerId);
  @override
  List<Object?> get props => [paymentId, customerId];
}

class LoadCustomerReceiptsEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadCustomerReceiptsEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class SaveCustomerReceiptEvent extends CustomerDetailsEvent {
  final String customerId;
  final Map<String, dynamic> payload;
  const SaveCustomerReceiptEvent(this.customerId, this.payload);
  @override
  List<Object?> get props => [customerId, payload];
}

class DeleteCustomerReceiptEvent extends CustomerDetailsEvent {
  final String receiptId;
  final String customerId;
  const DeleteCustomerReceiptEvent(this.receiptId, this.customerId);
  @override
  List<Object?> get props => [receiptId, customerId];
}

class LoadCustomerRefundsEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadCustomerRefundsEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class SaveCustomerRefundEvent extends CustomerDetailsEvent {
  final String customerId;
  final Map<String, dynamic> payload;
  const SaveCustomerRefundEvent(this.customerId, this.payload);
  @override
  List<Object?> get props => [customerId, payload];
}

class LoadCustomerExpensesEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadCustomerExpensesEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class LoadExpenseTypesEvent extends CustomerDetailsEvent {
  const LoadExpenseTypesEvent();
}

class SaveCustomerExpenseEvent extends CustomerDetailsEvent {
  final String customerId;
  final Map<String, dynamic> payload;
  const SaveCustomerExpenseEvent(this.customerId, this.payload);
  @override
  List<Object?> get props => [customerId, payload];
}

class DeleteCustomerExpenseEvent extends CustomerDetailsEvent {
  final String expenseId;
  final String customerId;
  const DeleteCustomerExpenseEvent(this.expenseId, this.customerId);
  @override
  List<Object?> get props => [expenseId, customerId];
}

class LoadCustomerInvoicesListEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadCustomerInvoicesListEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class SaveCustomerInvoiceEvent extends CustomerDetailsEvent {
  final String customerId;
  final Map<String, dynamic> payload;
  const SaveCustomerInvoiceEvent(this.customerId, this.payload);
  @override
  List<Object?> get props => [customerId, payload];
}

class LoadCustomerDocumentsEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadCustomerDocumentsEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class DeleteCustomerDocumentEvent extends CustomerDetailsEvent {
  final String imageId;
  final String customerId;
  const DeleteCustomerDocumentEvent(this.imageId, this.customerId);
  @override
  List<Object?> get props => [imageId, customerId];
}

class LoadUserLocationsEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadUserLocationsEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class RemoveCustomerRegistrationEvent extends CustomerDetailsEvent {
  final String customerId;
  const RemoveCustomerRegistrationEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class LoadProfitListEvent extends CustomerDetailsEvent {
  final String customerId;
  const LoadProfitListEvent(this.customerId);
  @override
  List<Object?> get props => [customerId];
}

class CustomerDetailsState extends Equatable {
  final int customerId;
  final bool isLoading;
  final bool isActionLoading;
  final List<TaskCustomerModel> taskList;
  final List<TaskDetails> taskDetails;
  final List<DashboardDepartmentDto> taskOverview;
  final List<TaskHistoryModel> taskHistory;
  final List<TaskUserListModel> taskUsers;
  final List<TaskDocumentList> taskDocuments;
  final List<ServiceReportModel> serviceList;
  final List<ServiceDetailsModel> serviceDetails;
  final List<AmcReportModeld> amcList;
  final List<QuatationListModel> quotationList;
  final List<GetQuotationbyMasterIdmodel> quotationByMasterId;
  final List<QuotationTypeModel> quotationTypes;
  final List<CustomFieldByStatusId> quotationCustomFields;
  final List<PaymentModel> paymentList;
  final List<ReceiptListModel> receiptList;
  final List<RefundData> refundList;
  final List<ExpenseModel> expenseList;
  final List<ExpenseTypeModel> expenseTypes;
  final List<CustomerInvoice> invoiceList;
  final List<DocumentListModel> documentList;
  final List<UserLocationModel> userLocations;
  final List<dynamic> profitList;
  final dynamic invoiceReceiptTotal;
  final Uint8List? lastPdfBytes;
  final String? actionMessage;
  final String? errorMessage;

  const CustomerDetailsState({
    this.customerId = 0,
    this.isLoading = false,
    this.isActionLoading = false,
    this.taskList = const [],
    this.taskDetails = const [],
    this.taskOverview = const [],
    this.taskHistory = const [],
    this.taskUsers = const [],
    this.taskDocuments = const [],
    this.serviceList = const [],
    this.serviceDetails = const [],
    this.amcList = const [],
    this.quotationList = const [],
    this.quotationByMasterId = const [],
    this.quotationTypes = const [],
    this.quotationCustomFields = const [],
    this.paymentList = const [],
    this.receiptList = const [],
    this.refundList = const [],
    this.expenseList = const [],
    this.expenseTypes = const [],
    this.invoiceList = const [],
    this.documentList = const [],
    this.userLocations = const [],
    this.profitList = const [],
    this.invoiceReceiptTotal,
    this.lastPdfBytes,
    this.actionMessage,
    this.errorMessage,
  });

  CustomerDetailsState copyWith({
    int? customerId,
    bool? isLoading,
    bool? isActionLoading,
    List<TaskCustomerModel>? taskList,
    List<TaskDetails>? taskDetails,
    List<DashboardDepartmentDto>? taskOverview,
    List<TaskHistoryModel>? taskHistory,
    List<TaskUserListModel>? taskUsers,
    List<TaskDocumentList>? taskDocuments,
    List<ServiceReportModel>? serviceList,
    List<ServiceDetailsModel>? serviceDetails,
    List<AmcReportModeld>? amcList,
    List<QuatationListModel>? quotationList,
    List<GetQuotationbyMasterIdmodel>? quotationByMasterId,
    List<QuotationTypeModel>? quotationTypes,
    List<CustomFieldByStatusId>? quotationCustomFields,
    List<PaymentModel>? paymentList,
    List<ReceiptListModel>? receiptList,
    List<RefundData>? refundList,
    List<ExpenseModel>? expenseList,
    List<ExpenseTypeModel>? expenseTypes,
    List<CustomerInvoice>? invoiceList,
    List<DocumentListModel>? documentList,
    List<UserLocationModel>? userLocations,
    List<dynamic>? profitList,
    dynamic invoiceReceiptTotal,
    Uint8List? lastPdfBytes,
    String? actionMessage,
    bool clearActionMessage = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CustomerDetailsState(
      customerId: customerId ?? this.customerId,
      isLoading: isLoading ?? this.isLoading,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      taskList: taskList ?? this.taskList,
      taskDetails: taskDetails ?? this.taskDetails,
      taskOverview: taskOverview ?? this.taskOverview,
      taskHistory: taskHistory ?? this.taskHistory,
      taskUsers: taskUsers ?? this.taskUsers,
      taskDocuments: taskDocuments ?? this.taskDocuments,
      serviceList: serviceList ?? this.serviceList,
      serviceDetails: serviceDetails ?? this.serviceDetails,
      amcList: amcList ?? this.amcList,
      quotationList: quotationList ?? this.quotationList,
      quotationByMasterId: quotationByMasterId ?? this.quotationByMasterId,
      quotationTypes: quotationTypes ?? this.quotationTypes,
      quotationCustomFields:
          quotationCustomFields ?? this.quotationCustomFields,
      paymentList: paymentList ?? this.paymentList,
      receiptList: receiptList ?? this.receiptList,
      refundList: refundList ?? this.refundList,
      expenseList: expenseList ?? this.expenseList,
      expenseTypes: expenseTypes ?? this.expenseTypes,
      invoiceList: invoiceList ?? this.invoiceList,
      documentList: documentList ?? this.documentList,
      userLocations: userLocations ?? this.userLocations,
      profitList: profitList ?? this.profitList,
      invoiceReceiptTotal: invoiceReceiptTotal ?? this.invoiceReceiptTotal,
      lastPdfBytes: lastPdfBytes ?? this.lastPdfBytes,
      actionMessage:
          clearActionMessage ? null : (actionMessage ?? this.actionMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        customerId,
        isLoading,
        isActionLoading,
        taskList,
        taskDetails,
        taskOverview,
        taskHistory,
        taskUsers,
        taskDocuments,
        serviceList,
        serviceDetails,
        amcList,
        quotationList,
        quotationByMasterId,
        quotationTypes,
        quotationCustomFields,
        paymentList,
        receiptList,
        refundList,
        expenseList,
        expenseTypes,
        invoiceList,
        documentList,
        userLocations,
        profitList,
        invoiceReceiptTotal,
        lastPdfBytes,
        actionMessage,
        errorMessage,
      ];
}

class CustomerDetailsBloc
    extends Bloc<CustomerDetailsEvent, CustomerDetailsState> {
  final CustomerRepository _repository;

  CustomerDetailsBloc(this._repository) : super(const CustomerDetailsState()) {
    on<SetCustomerDetailsIdEvent>(
        (e, emit) => emit(state.copyWith(customerId: e.customerId)));
    on<LoadCustomerTasksEvent>(_onLoadTasks);
    on<LoadTaskDetailsEvent>(_onLoadTaskDetails);
    on<SaveCustomerTaskEvent>(_onSaveTask);
    on<DeleteCustomerTaskEvent>(_onDeleteTask);
    on<LoadCustomerTaskOverviewEvent>(_onLoadTaskOverview);
    on<LoadTaskHistoryEvent>(_onLoadTaskHistory);
    on<LoadTaskUsersEvent>(_onLoadTaskUsers);
    on<LoadTaskDocumentsEvent>(_onLoadTaskDocs);
    on<LoadCustomerServicesEvent>(_onLoadServices);
    on<LoadServiceDetailsEvent>(_onLoadServiceDetails);
    on<SaveCustomerServiceEvent>(_onSaveService);
    on<DeleteCustomerServiceEvent>(_onDeleteService);
    on<LoadCustomerAmcEvent>(_onLoadAmc);
    on<SaveCustomerAmcEvent>(_onSaveAmc);
    on<DeleteCustomerAmcEvent>(_onDeleteAmc);
    on<LoadCustomerQuotationsEvent>(_onLoadQuotations);
    on<LoadQuotationByMasterIdEvent>(_onLoadQuotationMaster);
    on<SaveCustomerQuotationEvent>(_onSaveQuotation);
    on<DeleteCustomerQuotationEvent>(_onDeleteQuotation);
    on<LoadQuotationTypesAndFieldsEvent>(_onLoadQuotationTypesAndFields);
    on<LoadCustomerPaymentsEvent>(_onLoadPayments);
    on<SaveCustomerPaymentEvent>(_onSavePayment);
    on<DeleteCustomerPaymentEvent>(_onDeletePayment);
    on<LoadCustomerReceiptsEvent>(_onLoadReceipts);
    on<SaveCustomerReceiptEvent>(_onSaveReceipt);
    on<DeleteCustomerReceiptEvent>(_onDeleteReceipt);
    on<LoadCustomerRefundsEvent>(_onLoadRefunds);
    on<SaveCustomerRefundEvent>(_onSaveRefund);
    on<LoadCustomerExpensesEvent>(_onLoadExpenses);
    on<LoadExpenseTypesEvent>(_onLoadExpenseTypes);
    on<SaveCustomerExpenseEvent>(_onSaveExpense);
    on<DeleteCustomerExpenseEvent>(_onDeleteExpense);
    on<LoadCustomerInvoicesListEvent>(_onLoadInvoices);
    on<SaveCustomerInvoiceEvent>(_onSaveInvoice);
    on<LoadCustomerDocumentsEvent>(_onLoadDocuments);
    on<DeleteCustomerDocumentEvent>(_onDeleteDocument);
    on<LoadUserLocationsEvent>(_onLoadUserLocations);
    on<RemoveCustomerRegistrationEvent>(_onRemoveRegistration);
    on<LoadProfitListEvent>(_onLoadProfitList);
  }

  Future<void> _onLoadTasks(
      LoadCustomerTasksEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getTaskList(e.customerId);
    emit(state.copyWith(isLoading: false, taskList: list));
  }

  Future<void> _onLoadTaskDetails(
      LoadTaskDetailsEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getTaskDetails(e.taskId);
    emit(state.copyWith(isLoading: false, taskDetails: list));
  }

  Future<void> _onSaveTask(
      SaveCustomerTaskEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isActionLoading: true, clearActionMessage: true));
    final ok = await _repository.saveTask(e.payload);
    final list =
        ok ? await _repository.getTaskList(e.customerId) : state.taskList;
    emit(state.copyWith(
      isActionLoading: false,
      taskList: list,
      actionMessage: ok ? 'Task saved' : 'Failed to save task',
    ));
  }

  Future<void> _onDeleteTask(
      DeleteCustomerTaskEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isActionLoading: true));
    final ok = await _repository.deleteTask(e.taskId);
    final list =
        ok ? await _repository.getTaskList(e.customerId) : state.taskList;
    emit(state.copyWith(isActionLoading: false, taskList: list));
  }

  Future<void> _onLoadTaskOverview(
      LoadCustomerTaskOverviewEvent e, Emitter<CustomerDetailsState> emit) async {
    final list = await _repository.getCustomerTaskOverview(e.customerId);
    emit(state.copyWith(taskOverview: list));
  }

  Future<void> _onLoadTaskHistory(
      LoadTaskHistoryEvent e, Emitter<CustomerDetailsState> emit) async {
    final list = await _repository.fetchTaskHistory(e.taskId);
    emit(state.copyWith(taskHistory: list));
  }

  Future<void> _onLoadTaskUsers(
      LoadTaskUsersEvent e, Emitter<CustomerDetailsState> emit) async {
    final list = await _repository.getTaskUsers(e.taskMasterId);
    emit(state.copyWith(taskUsers: list));
  }

  Future<void> _onLoadTaskDocs(
      LoadTaskDocumentsEvent e, Emitter<CustomerDetailsState> emit) async {
    final list = await _repository.getTaskDocuments(e.customerId);
    emit(state.copyWith(taskDocuments: list));
  }

  Future<void> _onLoadServices(
      LoadCustomerServicesEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getServiceList(e.customerId);
    emit(state.copyWith(isLoading: false, serviceList: list));
  }

  Future<void> _onLoadServiceDetails(
      LoadServiceDetailsEvent e, Emitter<CustomerDetailsState> emit) async {
    final list = await _repository.getServiceDetails(e.serviceId);
    emit(state.copyWith(serviceDetails: list));
  }

  Future<void> _onSaveService(
      SaveCustomerServiceEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isActionLoading: true));
    final ok = await _repository.saveService(e.payload);
    final list = ok
        ? await _repository.getServiceList(e.customerId)
        : state.serviceList;
    emit(state.copyWith(isActionLoading: false, serviceList: list));
  }

  Future<void> _onDeleteService(
      DeleteCustomerServiceEvent e, Emitter<CustomerDetailsState> emit) async {
    final ok = await _repository.deleteService(e.serviceId);
    final list = ok
        ? await _repository.getServiceList(e.customerId)
        : state.serviceList;
    emit(state.copyWith(serviceList: list));
  }

  Future<void> _onLoadAmc(
      LoadCustomerAmcEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getAmcList(e.customerId);
    emit(state.copyWith(isLoading: false, amcList: list));
  }

  Future<void> _onSaveAmc(
      SaveCustomerAmcEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isActionLoading: true));
    final ok = await _repository.saveAmc(e.payload);
    final list =
        ok ? await _repository.getAmcList(e.customerId) : state.amcList;
    emit(state.copyWith(isActionLoading: false, amcList: list));
  }

  Future<void> _onDeleteAmc(
      DeleteCustomerAmcEvent e, Emitter<CustomerDetailsState> emit) async {
    final ok = await _repository.deleteAmc(e.amcId);
    final list =
        ok ? await _repository.getAmcList(e.customerId) : state.amcList;
    emit(state.copyWith(amcList: list));
  }

  Future<void> _onLoadQuotations(
      LoadCustomerQuotationsEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getQuotationList(e.customerId);
    emit(state.copyWith(isLoading: false, quotationList: list));
  }

  Future<void> _onLoadQuotationMaster(
      LoadQuotationByMasterIdEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getQuotationByMasterId(e.masterId);
    emit(state.copyWith(isLoading: false, quotationByMasterId: list));
  }

  Future<void> _onSaveQuotation(
      SaveCustomerQuotationEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isActionLoading: true));
    await _repository.saveQuotation(e.payload);
    final list = await _repository.getQuotationList(e.customerId);
    emit(state.copyWith(isActionLoading: false, quotationList: list));
  }

  Future<void> _onDeleteQuotation(DeleteCustomerQuotationEvent e,
      Emitter<CustomerDetailsState> emit) async {
    final ok = await _repository.deleteQuotation(e.quotationId);
    final list = ok
        ? await _repository.getQuotationList(e.customerId)
        : state.quotationList;
    emit(state.copyWith(quotationList: list));
  }

  Future<void> _onLoadQuotationTypesAndFields(
      LoadQuotationTypesAndFieldsEvent e,
      Emitter<CustomerDetailsState> emit) async {
    final types = await _repository.getQuotationTypes();
    final fields = await _repository.getCustomFieldsByQuotationId();
    emit(state.copyWith(
      quotationTypes: types,
      quotationCustomFields: fields,
    ));
  }

  Future<void> _onLoadPayments(
      LoadCustomerPaymentsEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getPaymentList(e.customerId);
    emit(state.copyWith(isLoading: false, paymentList: list));
  }

  Future<void> _onSavePayment(
      SaveCustomerPaymentEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isActionLoading: true));
    final ok = await _repository.savePayment(e.payload);
    final list =
        ok ? await _repository.getPaymentList(e.customerId) : state.paymentList;
    emit(state.copyWith(isActionLoading: false, paymentList: list));
  }

  Future<void> _onDeletePayment(
      DeleteCustomerPaymentEvent e, Emitter<CustomerDetailsState> emit) async {
    final ok = await _repository.deletePayment(e.paymentId);
    final list =
        ok ? await _repository.getPaymentList(e.customerId) : state.paymentList;
    emit(state.copyWith(paymentList: list));
  }

  Future<void> _onLoadReceipts(
      LoadCustomerReceiptsEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getReceiptList(e.customerId);
    final total = await _repository.getInvoiceReceiptTotal(e.customerId);
    emit(state.copyWith(
      isLoading: false,
      receiptList: list,
      invoiceReceiptTotal: total,
    ));
  }

  Future<void> _onSaveReceipt(
      SaveCustomerReceiptEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isActionLoading: true));
    final ok = await _repository.saveReceipt(e.payload);
    final list =
        ok ? await _repository.getReceiptList(e.customerId) : state.receiptList;
    emit(state.copyWith(isActionLoading: false, receiptList: list));
  }

  Future<void> _onDeleteReceipt(
      DeleteCustomerReceiptEvent e, Emitter<CustomerDetailsState> emit) async {
    final ok = await _repository.deleteReceipt(e.receiptId);
    final list =
        ok ? await _repository.getReceiptList(e.customerId) : state.receiptList;
    emit(state.copyWith(receiptList: list));
  }

  Future<void> _onLoadRefunds(
      LoadCustomerRefundsEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getRefundDetails(e.customerId);
    emit(state.copyWith(isLoading: false, refundList: list));
  }

  Future<void> _onSaveRefund(
      SaveCustomerRefundEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isActionLoading: true));
    final ok = await _repository.saveRefund(e.payload);
    final list = ok
        ? await _repository.getRefundDetails(e.customerId)
        : state.refundList;
    emit(state.copyWith(isActionLoading: false, refundList: list));
  }

  Future<void> _onLoadExpenses(
      LoadCustomerExpensesEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getExpenseList(e.customerId);
    emit(state.copyWith(isLoading: false, expenseList: list));
  }

  Future<void> _onLoadExpenseTypes(
      LoadExpenseTypesEvent e, Emitter<CustomerDetailsState> emit) async {
    final list = await _repository.getExpenseTypes();
    emit(state.copyWith(expenseTypes: list));
  }

  Future<void> _onSaveExpense(
      SaveCustomerExpenseEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isActionLoading: true));
    final ok = await _repository.saveExpense(e.payload);
    final list =
        ok ? await _repository.getExpenseList(e.customerId) : state.expenseList;
    emit(state.copyWith(isActionLoading: false, expenseList: list));
  }

  Future<void> _onDeleteExpense(
      DeleteCustomerExpenseEvent e, Emitter<CustomerDetailsState> emit) async {
    final ok = await _repository.deleteExpense(e.expenseId);
    final list =
        ok ? await _repository.getExpenseList(e.customerId) : state.expenseList;
    emit(state.copyWith(expenseList: list));
  }

  Future<void> _onLoadInvoices(LoadCustomerInvoicesListEvent e,
      Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getInvoiceList(e.customerId);
    emit(state.copyWith(isLoading: false, invoiceList: list));
  }

  Future<void> _onSaveInvoice(
      SaveCustomerInvoiceEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isActionLoading: true));
    final ok = await _repository.saveInvoice(e.payload);
    final list =
        ok ? await _repository.getInvoiceList(e.customerId) : state.invoiceList;
    emit(state.copyWith(isActionLoading: false, invoiceList: list));
  }

  Future<void> _onLoadDocuments(
      LoadCustomerDocumentsEvent e, Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isLoading: true));
    final list = await _repository.getDocuments(e.customerId);
    emit(state.copyWith(isLoading: false, documentList: list));
  }

  Future<void> _onDeleteDocument(
      DeleteCustomerDocumentEvent e, Emitter<CustomerDetailsState> emit) async {
    final ok = await _repository.deleteImage(e.imageId);
    final list =
        ok ? await _repository.getDocuments(e.customerId) : state.documentList;
    emit(state.copyWith(documentList: list));
  }

  Future<void> _onLoadUserLocations(
      LoadUserLocationsEvent e, Emitter<CustomerDetailsState> emit) async {
    final list = await _repository.getUserLocationDetails(e.customerId);
    emit(state.copyWith(userLocations: list));
  }

  Future<void> _onRemoveRegistration(RemoveCustomerRegistrationEvent e,
      Emitter<CustomerDetailsState> emit) async {
    emit(state.copyWith(isActionLoading: true));
    final ok = await _repository.removeRegistration(e.customerId);
    emit(state.copyWith(
      isActionLoading: false,
      actionMessage: ok ? 'Registration removed' : 'Failed',
    ));
  }

  Future<void> _onLoadProfitList(
      LoadProfitListEvent e, Emitter<CustomerDetailsState> emit) async {
    final list = await _repository.getProfitList(e.customerId);
    emit(state.copyWith(profitList: list));
  }
}
