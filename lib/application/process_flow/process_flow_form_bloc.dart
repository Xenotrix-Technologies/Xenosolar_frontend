import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:xeno_crm_flutter/constants/api_endpoints.dart';
import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_client.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/custom_field_model.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/department_model.dart';
import 'package:xeno_crm_flutter/infrastructure/process_flow/models/process_flow_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/branch_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/document_type_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/enquiry_for_model.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/search_lead_status_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_flow_model.dart';
import 'package:xeno_crm_flutter/infrastructure/tasks/models/task_type_model.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';

part 'process_flow_form_bloc.freezed.dart';

@freezed
sealed class ProcessFlowFormEvent with _$ProcessFlowFormEvent {
  const factory ProcessFlowFormEvent.refresh() = _Refresh;
}

@freezed
abstract class ProcessFlowFormState with _$ProcessFlowFormState {
  const factory ProcessFlowFormState({
    @Default(0) int revision,
  }) = _ProcessFlowFormState;
}

class ProcessFlowFormBloc
    extends Bloc<ProcessFlowFormEvent, ProcessFlowFormState> {
  final ApiClient _apiClient;

  ProcessFlowFormBloc(this._apiClient) : super(const ProcessFlowFormState()) {
    on<_Refresh>((event, emit) {
      emit(state.copyWith(revision: state.revision + 1));
    });
  }

  void _notify() {
    if (!isClosed) {
      add(const ProcessFlowFormEvent.refresh());
    }
  }

  ProcessFlowModel processFlowModel = ProcessFlowModel();
  List<TaskFlowModel> taskFlowList = [];
  List<MandatoryTaskModel> mandatoryTaskList = [];
  TaskFlowModel taskFlowModel = TaskFlowModel();
  MandatoryTaskModel mandatoryTaskModel = MandatoryTaskModel();
  List<ProcessFlowModel> processFlowFilteredList = [];
  List<ProcessFlowModel> processFlowList = [];
  List<Map<String, dynamic>> savedCustomFields = [];
  List<CustomFieldModel> showCustomFields = [];

  int? _selectedEnquiryForId;
  int? get selectedEnquiryForId => _selectedEnquiryForId;
  void setEnquiryForFilter(int? id) {
    _selectedEnquiryForId = id;
    _notify();
  }

  int? _selectedEnquirySourceId;
  int? get selectedEnquirySourceId => _selectedEnquirySourceId;
  void setEnquirySourceFilter(int? id) {
    _selectedEnquirySourceId = id;
    _notify();
  }

  void filterData(String searchText) {
    processFlowFilteredList = processFlowList.where((element) {
      final matchesSearch = searchText.isEmpty ||
          (element.taskTypeName ?? '')
              .toLowerCase()
              .startsWith(searchText.toLowerCase());
      final matchesEnquiry = _selectedEnquiryForId == null ||
          _selectedEnquiryForId == 0 ||
          element.enquiryForId == _selectedEnquiryForId;
      return matchesSearch && matchesEnquiry;
    }).toList();
    _notify();
  }

  bool _showLeadStatus = false;
  bool get showLeadStatus => _showLeadStatus;
  set showLeadStatus(bool value) {
    _showLeadStatus = value;
    _notify();
  }

  void clearData() {
    processFlowModel = ProcessFlowModel();
    taskFlowList = [];
    mandatoryTaskList = [];
    taskFlowModel = TaskFlowModel();
    mandatoryTaskModel = MandatoryTaskModel();
    _selectedDocuments = [];
    savedCustomFields = [];
    showCustomFields = [];
  }

  void removeTaskFlow(int index) {
    taskFlowList.removeAt(index);
  }

  void updateTaskFlow(int index, TaskFlowModel value) {
    if (index == -1) {
      taskFlowList.add(value);
    } else {
      taskFlowList[index] = value;
    }
  }

  void removeMandatory(int index) {
    mandatoryTaskList.removeAt(index);
  }

  void updateMandatoryTask(int index, MandatoryTaskModel value) {
    if (index == -1) {
      mandatoryTaskList.add(value);
    } else {
      mandatoryTaskList[index] = value;
    }
  }

  void setTaskFlowModel(TaskFlowModel value) {
    taskFlowModel = value.copyWith();
    _notify();
  }

  void setMandatoryTaskModel(MandatoryTaskModel value) {
    mandatoryTaskModel = value.copyWith();
    _notify();
  }

  void setProcessFlowModel(ProcessFlowModel value) {
    processFlowModel = value;
  }

  Future<
      (
        List<TaskTypeModel>,
        List<TaskTypeStatusItem>,
        List<DepartmentModel>,
        List<BranchModel>,
        List<DocumentTypeModel>,
        List<EnquiryForModel>,
        List<SearchLeadStatusModel>,
      )> getAllTskTypeStatus(BuildContext context) async {
    List<TaskTypeModel> taskTypeList = [];
    List<TaskTypeStatusItem> taskTypeStatusList = [];
    List<DepartmentModel> departmentList = [];
    List<BranchModel> branchList = [];
    List<DocumentTypeModel> documentTypeList = [];
    List<EnquiryForModel> enquiryForList = [];
    List<SearchLeadStatusModel> searchLeadStatusList = [];
    try {
      final response = await _apiClient.get(
          endPoint: ApiEndpoints.getProcessFlowData);

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        if (data.isNotEmpty && data["success"]) {
          var taskTypeData = data["data"]["task_type"] as List;
          var departmentData = data["data"]["department"] as List;
          var branchData = data["data"]["branch"] as List;
          var taskTypeStatusData = data["data"]["task_type_status"] as List;
          var documentTypeData = data["data"]["document"] as List;
          var enquiryForData = data["data"]["enquiry_for"] as List;
          var searchLeadStatusData = data["data"]["search_lead_status"] as List;
          taskTypeList =
              taskTypeData.map((item) => TaskTypeModel.fromJson(item)).toList();
          taskTypeStatusList = taskTypeStatusData
              .map((item) => TaskTypeStatusItem(
                    statusId: int.tryParse(item['Status_Id']?.toString() ?? ''),
                    statusName: item['Status_Name']?.toString(),
                    statusOrder:
                        int.tryParse(item['Status_Order']?.toString() ?? ''),
                    followup: int.tryParse(item['Followup']?.toString() ?? ''),
                    isRegistered: item['Is_Registered'],
                    colorCode: item['Color_Code']?.toString(),
                    taskTypeId:
                        int.tryParse(item['Task_Type_Id']?.toString() ?? ''),
                    enquiryForId:
                        int.tryParse(item['Enquiry_For_Id']?.toString() ?? ''),
                  ))
              .toList();
          departmentList = departmentData
              .map((item) => DepartmentModel.fromJson(item))
              .toList();
          branchList =
              branchData.map((item) => BranchModel.fromJson(item)).toList();
          branchList.insert(
              0,
              BranchModel(
                branchId: 0,
                branchName: "Customer branch",
              ));
          documentTypeList = documentTypeData
              .map((item) => DocumentTypeModel.fromJson(item))
              .toList();
          enquiryForList = enquiryForData
              .map((item) => EnquiryForModel.fromJson(item))
              .toList();
          searchLeadStatusList = searchLeadStatusData
              .map((item) => SearchLeadStatusModel.fromJson(item))
              .toList();
          _notify();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
    return (
      taskTypeList,
      taskTypeStatusList,
      departmentList,
      branchList,
      documentTypeList,
      enquiryForList,
      searchLeadStatusList,
    );
  }

  Future<List<ProcessFlowModel>> getProcessFlow(BuildContext context) async {
    try {
      // Build endpoint – optionally append enquiry_source_id for server-side filtering
      String endpoint = ApiEndpoints.getAllProcessFlow;
      if (_selectedEnquirySourceId != null && _selectedEnquirySourceId != 0) {
        endpoint = '$endpoint?enquiry_source_id=$_selectedEnquirySourceId';
      }

      final response = await _apiClient.get(endPoint: endpoint);

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        if (data.containsKey("success") && data["success"]) {
          processFlowFilteredList = (data["data"] as List<dynamic>)
              .map((item) => ProcessFlowModel.fromJson(item))
              .toList();
          processFlowList = processFlowFilteredList;
          _notify();
        }
        return processFlowFilteredList;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        return processFlowFilteredList;
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      return processFlowFilteredList;
    }
  }

  Future deleteProcessFlowById(BuildContext context, int flowId) async {
    try {
      GlobalLoader.showLoader(context);
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.deleteProcessFlowById,
          data: {"flow_id": flowId});

      GlobalLoader.stopLoader(context);

      if (response != null && response.statusCode == 200) {
        final data = response.data;
        // Refresh the list after successful delete
        await getProcessFlow(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Process flow deleted successfully')),
        );
        _notify();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete Process flow')),
        );
      }
    } catch (e) {
      GlobalLoader.stopLoader(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
    }
  }

  Future<List<TaskTypeModel>> getTaskTypeByDepartment(
      BuildContext context, String departmentId) async {
    List<TaskTypeModel> taskList = [];
    try {
      final response = await _apiClient.get(
          endPoint: "${ApiEndpoints.getTaskTypeByDepartment}/$departmentId");

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        if (data.containsKey("success") && data["success"]) {
          taskList = (data["data"] as List<dynamic>)
              .map((item) => TaskTypeModel.fromJson(item))
              .toList();
          _notify();
        }
        return taskList;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        return taskList;
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      return taskList;
    }
  }

  Future<List<ProcessFlowModel>> getProcessFlowById(
      BuildContext context, int flowId) async {
    try {
      final response = await _apiClient.get(
          endPoint: "${ApiEndpoints.getProcessFlowById}/$flowId");

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        if (data.containsKey("success") && data["success"]) {
          final data = response.data as Map<String, dynamic>;

          var flowData = data["data"]["flow_tasks"] as List;
          var mandatoryData = data["data"]["mandatory_tasks"] ?? [];
          var documentsData = data["data"]["flow_documents"] ?? [];
          var customFieldsData = data["data"]["custom_fields"] ??
              data["data"]["flow_custom_fields"] ??
              data["data"]["custom_field"] ??
              [];
          int taskTypeId = data["data"]["task_type_id"];

          taskFlowList =
              flowData.map((item) => TaskFlowModel.fromJson(item)).toList();
          savedCustomFields = List<Map<String, dynamic>>.from(customFieldsData);
          if (mandatoryData.isNotEmpty) {
            mandatoryTaskList = (mandatoryData as List)
                .map((item) => MandatoryTaskModel.fromJson(item))
                .toList();
          }
          _selectedDocuments = (documentsData as List)
              .map((item) => DocumentTypeModel.fromJson(item))
              .toList();
          processFlowModel.templateId = data["data"]["template_id"]?.toString();
          processFlowModel.leadStatusId = data["data"]["lead_status_id"]?.toInt();
          processFlowModel.leadStatusName = data["data"]["lead_status_name"]?.toString();
          _showLeadStatus = data["data"]["Show_Lead_Status"]?.toString() == "1";
          var showCustomFieldsData = data["data"]["show_custom_fields"] ??
              data["data"]["show_custom_field"] ??
              [];
          showCustomFields = (showCustomFieldsData as List)
              .map((item) => CustomFieldModel.fromJson(item))
              .toList();
          print(documentsData);

          // departmentList = departmentData
          //     .map((item) => DepartmentModel.fromJson(item))
          //     .toList();
          // branchList =
          //     branchData.map((item) => BranchModel.fromJson(item)).toList();
          // branchList.insert(
          //     0,
          //     BranchModel(
          //       branchId: 0,
          //       branchName: "Customer branch",
          //     ));
          _notify();
        }
        return processFlowFilteredList;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Server Error')),
        );
        return processFlowFilteredList;
      }
    } catch (e) {
      print('Exception occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred')),
      );
      return processFlowFilteredList;
    }
  }

  Future<(bool, String)> saveFollowUp(BuildContext context) async {
    try {
      final response = await _apiClient.post(
          endPoint: ApiEndpoints.saveProcessFlow,
          data: {
            "task_type_id": processFlowModel.taskTypeId,
            "flow_id": processFlowModel.flowId ?? 0,
            "status_id": processFlowModel.statusId,
            "enquiry_for_id": processFlowModel.enquiryForId ?? 0,
            "enquiry_for_name": processFlowModel.enquiryForName ?? '',
            "template_id": processFlowModel.templateId ?? '',
            "flow_tasks": taskFlowList.map((item) => item.toJson()).toList(),
            "mandatory_tasks":
                mandatoryTaskList.map((item) => item.toJson()).toList(),
            "documents":
                _selectedDocuments.map((item) => item.toJson()).toList(),
            "custom_fields": savedCustomFields,
            "custom_field": savedCustomFields,
            "show_custom_fields": showCustomFields
                .map((item) => {
                      "custom_field_id": item.customFieldId,
                      "custom_field_name": item.customFieldName,
                      "is_checked": item.isChecked ?? 0,
                    })
                .toList(),
            "show_custom_field": showCustomFields
                .map((item) => {
                      "custom_field_id": item.customFieldId,
                      "custom_field_name": item.customFieldName,
                      "is_checked": item.isChecked ?? 0,
                    })
                .toList(),
            "lead_status_id": processFlowModel.leadStatusId ?? 0,
            "lead_status_name": processFlowModel.leadStatusName ?? '',
            "Show_Lead_Status": _showLeadStatus ? "1" : "0",
          });

      if (response!.statusCode == 200) {
        final data = response.data;
        int flowId = 0;
        if (data != null) {
          String message = "";
          bool isError = data["Error"] == 1;
          if (isError) {
            message = data["Message"];
          } else {
            flowId = data["Flow_Id"];
          }
          return (flowId > 0, message);
        } else {
          return (false, "Failed to save process flow");
        }
      } else {
        return (false, "Failed to save process flow");
      }
    } catch (e) {
      return (false, "An error occurred");
    }
  }

  List<DocumentTypeModel> _selectedDocuments = [];
  List<DocumentTypeModel> get selectedDocuments => _selectedDocuments;

  void toggleDocumentSelection(DocumentTypeModel doc) {
    if (_selectedDocuments.any((d) => d.documentTypeId == doc.documentTypeId)) {
      _selectedDocuments
          .removeWhere((d) => d.documentTypeId == doc.documentTypeId);
    } else {
      _selectedDocuments.add(doc);
    }
    print(_selectedDocuments.map((item) => item.toJson()).toList());
    _notify();
  }
}
