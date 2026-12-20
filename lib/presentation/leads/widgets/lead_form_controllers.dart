import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_leads_model.dart';

final leadFormProvider = ChangeNotifierProvider<LeadFormControllers>((ref) {
  final controllers = LeadFormControllers();
  ref.onDispose(controllers.disposeControllers);
  return controllers;
});

class LeadFormControllers extends ChangeNotifier {
  final TextEditingController leadNameController = TextEditingController();
  final TextEditingController leadAgeController = TextEditingController();
  final TextEditingController contactNoController = TextEditingController();
  final TextEditingController emailIdController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController districtController = TextEditingController();
  final TextEditingController mapLinkController = TextEditingController();
  final TextEditingController latitudeController = TextEditingController();
  final TextEditingController longitudeController = TextEditingController();
  final TextEditingController enquirySourceController = TextEditingController();
  final TextEditingController sourceCategoryController =
      TextEditingController();
  final TextEditingController enquiryForController = TextEditingController();
  final TextEditingController followUpStatusController =
      TextEditingController();
  final TextEditingController statusController = TextEditingController();
  final TextEditingController transferStatusController =
      TextEditingController();
  final TextEditingController followUpTimeController = TextEditingController();
  final TextEditingController branchController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController searchUserController = TextEditingController();
  final TextEditingController assignToFollowUpController =
      TextEditingController();
  final TextEditingController followUpDateController = TextEditingController();
  final TextEditingController nextFollowUpDateController =
      TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  final TextEditingController messageController = TextEditingController();
  final TextEditingController consumerNoController = TextEditingController();
  final TextEditingController consumerNameController = TextEditingController();
  final TextEditingController consumerContactNoController =
      TextEditingController();
  final TextEditingController subDivisionController = TextEditingController();
  final TextEditingController divisionController = TextEditingController();
  final TextEditingController circleController = TextEditingController();
  final TextEditingController connectedLoadController = TextEditingController();
  final TextEditingController proposedKWController = TextEditingController();
  final TextEditingController roofTypeController = TextEditingController();
  final TextEditingController workTypeController = TextEditingController();
  final TextEditingController inverterTypeController = TextEditingController();
  final TextEditingController invertorCapacityController =
      TextEditingController();
  final TextEditingController panelBrandController = TextEditingController();
  final TextEditingController panelCapacityController = TextEditingController();
  final TextEditingController panelPhaseController = TextEditingController();
  final TextEditingController projectCostController = TextEditingController();
  final TextEditingController commissionController = TextEditingController();
  final TextEditingController referenceNameController = TextEditingController();
  final TextEditingController leadByController = TextEditingController();
  final TextEditingController repController = TextEditingController();
  final TextEditingController peController = TextEditingController();
  final TextEditingController creController = TextEditingController();
  final TextEditingController leadtypeController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController invoiceNoController = TextEditingController();
  final TextEditingController invoiceDateController = TextEditingController();
  final TextEditingController invoiceAmountController = TextEditingController();
  final TextEditingController deadlineDateController = TextEditingController();
  final TextEditingController installationDateController =
      TextEditingController();
  final TextEditingController expiryDateController = TextEditingController();

  int customerId = 0;
  int? selectedStatusId;
  int? selectedFollowUpId;
  int? selectedBranchId;
  int selectedDepartmentId = 0;
  int? selectedUserId;
  int? selectedEnquirySourceId;
  int? selectedSourceId;
  int? selectedEnquiryForId;
  String selectedEnquiryForName = '';
  int? selectedDistrictId;
  String selectedDistrictName = '';
  int? selectedLocationId;
  int? selectedInverterId;
  int? selectedPanelId;
  int? selectedPhaseId;
  int? selectedRoofId;
  int? selectedWorkTypeId;
  int? selectedPeUserId;
  int? selectedCreUserId;
  int? selectedLeadTypeUserId;
  int? selectedTransferStatusId;
  bool showValidation = false;
  final Map<int, String> _customFieldValues = {};

  String getCustomFieldValue(int fieldId) => _customFieldValues[fieldId] ?? '';

  void updateCustomFieldValue(int fieldId, String value) {
    _customFieldValues[fieldId] = value;
  }

  void notify() => notifyListeners();

  void setInverterId(int? id) {
    selectedInverterId = id;
    notifyListeners();
  }

  void setPanelId(int? id) {
    selectedPanelId = id;
    notifyListeners();
  }

  void setPhaseId(int? id) {
    selectedPhaseId = id;
    notifyListeners();
  }

  void setRoofTypeId(int? id) {
    selectedRoofId = id;
    notifyListeners();
  }

  void setWorkTypeId(int? id) {
    selectedWorkTypeId = id;
    notifyListeners();
  }

  bool isFollowupRequired(List<LeadStatusItem> followUpData) {
    if (selectedFollowUpId == null || selectedFollowUpId == 0) return false;
    try {
      final selected =
          followUpData.firstWhere((s) => s.statusId == selectedFollowUpId);
      return selected.followup == 1;
    } catch (_) {
      return false;
    }
  }

  void extractCoordinates() {
    final uri = Uri.tryParse(mapLinkController.text.toString());
    final path = uri?.path ?? '';
    final coordinatesPattern = RegExp(r'@([\d.-]+),([\d.-]+),');
    final match = coordinatesPattern.firstMatch(path);

    if (match != null) {
      latitudeController.text = match.group(1)!;
      longitudeController.text = match.group(2)!;
    } else {
      latitudeController.text = '';
      longitudeController.text = '';
    }
    notifyListeners();
  }

  Future<void> useCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
        ),
      );

      final double lat = position.latitude;
      final double lon = position.longitude;

      if (lat != 0.0 && lon != 0.0) {
        latitudeController.text = lat.toString();
        longitudeController.text = lon.toString();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Location error: $e');
    }
  }

  void clearAll() {
    leadNameController.clear();
    leadAgeController.clear();
    contactNoController.clear();
    emailIdController.clear();
    addressController.clear();
    cityController.clear();
    stateController.clear();
    pincodeController.clear();
    districtController.clear();
    mapLinkController.clear();
    latitudeController.clear();
    longitudeController.clear();
    enquirySourceController.clear();
    sourceCategoryController.clear();
    enquiryForController.clear();
    followUpStatusController.clear();
    statusController.clear();
    branchController.clear();
    departmentController.clear();
    searchUserController.clear();
    assignToFollowUpController.clear();
    followUpDateController.clear();
    nextFollowUpDateController.clear();
    remarksController.clear();
    messageController.clear();
    consumerNoController.clear();
    consumerNameController.clear();
    consumerContactNoController.clear();
    _customFieldValues.clear();
    subDivisionController.clear();
    divisionController.clear();
    circleController.clear();
    connectedLoadController.clear();
    proposedKWController.clear();
    roofTypeController.clear();
    workTypeController.clear();
    inverterTypeController.clear();
    invertorCapacityController.clear();
    panelBrandController.clear();
    panelCapacityController.clear();
    panelPhaseController.clear();
    projectCostController.clear();
    commissionController.clear();
    referenceNameController.clear();
    leadByController.clear();
    repController.clear();
    peController.clear();
    creController.clear();
    leadtypeController.clear();
    locationController.clear();
    invoiceNoController.clear();
    invoiceDateController.clear();
    invoiceAmountController.clear();
    deadlineDateController.clear();
    installationDateController.clear();
    expiryDateController.clear();

    customerId = 0;
    selectedStatusId = null;
    selectedFollowUpId = null;
    selectedBranchId = null;
    selectedDepartmentId = 0;
    selectedUserId = null;
    selectedEnquirySourceId = null;
    selectedSourceId = null;
    selectedEnquiryForId = null;
    selectedEnquiryForName = '';
    selectedDistrictId = null;
    selectedDistrictName = '';
    selectedLocationId = null;
    selectedInverterId = null;
    selectedPanelId = null;
    selectedPhaseId = null;
    selectedRoofId = null;
    selectedWorkTypeId = null;
    selectedPeUserId = null;
    selectedCreUserId = null;
    selectedLeadTypeUserId = null;
    showValidation = false;
    notifyListeners();
  }

  void populateFromLead(SearchLeadModel lead) {
    customerId = lead.customerId;
    leadNameController.text = lead.customerName;
    leadAgeController.text = lead.age ?? '';
    contactNoController.text = lead.contactNumber;
    emailIdController.text = lead.email;
    addressController.text = lead.address;
    cityController.text = lead.address1;
    stateController.text = lead.address2;
    pincodeController.text = lead.address3;
    districtController.text = lead.address4;
    enquirySourceController.text = lead.enquirySourceName;
    sourceCategoryController.text = lead.sourceCategoryName;
    enquiryForController.text = lead.enquiryFor;
    followUpStatusController.text = lead.statusName;
    statusController.text = lead.statusName;
    branchController.text = lead.branchName;
    departmentController.text = lead.departmentName;
    searchUserController.text = lead.toUserName;
    assignToFollowUpController.text = lead.toUserName;
    remarksController.text = lead.remark;
    consumerNoController.text = lead.consumerNo;
    consumerNameController.text = lead.consumerName;
    subDivisionController.text = lead.subDivision;
    divisionController.text = lead.division;
    circleController.text = lead.circle;
    connectedLoadController.text = lead.connectedLoad;
    proposedKWController.text = lead.proposedKw;
    roofTypeController.text = lead.roofType;
    projectCostController.text = lead.totalProjectCost;
    commissionController.text = lead.commission;
    referenceNameController.text = lead.referenceName;
    peController.text = lead.peName ?? '';
    creController.text = lead.creName ?? '';
    leadtypeController.text = lead.leadTypeName ?? '';
    locationController.text = lead.locationName ?? '';

    if (lead.nextFollowUpDate.isNotEmpty) {
      try {
        final d = DateTime.parse(lead.nextFollowUpDate);
        followUpDateController.text = DateFormat('dd MMM yyyy').format(d);
        nextFollowUpDateController.text = followUpDateController.text;
      } catch (_) {
        followUpDateController.text = lead.nextFollowUpDate;
        nextFollowUpDateController.text = lead.nextFollowUpDate;
      }
    } else {
      followUpDateController.clear();
      nextFollowUpDateController.clear();
    }

    selectedStatusId = lead.statusId;
    selectedFollowUpId = lead.statusId;
    selectedBranchId = lead.branchId;
    selectedDepartmentId = int.tryParse(lead.departmentId) ?? 0;
    selectedUserId = lead.toUserId;
    selectedEnquirySourceId = lead.enquirySourceId;
    selectedSourceId = int.tryParse(lead.sourceCategoryId);
    selectedEnquiryForId = lead.enquiryForId;
    selectedEnquiryForName = lead.enquiryFor;
    selectedDistrictId = int.tryParse(lead.districtId);
    selectedDistrictName = lead.address4;
    selectedLocationId = lead.locationId;
    selectedPeUserId = int.tryParse(lead.peId ?? '');
    selectedCreUserId = int.tryParse(lead.creId ?? '');
    selectedLeadTypeUserId = lead.leadTypeId;
    notifyListeners();
  }

  void disposeControllers() {
    leadNameController.dispose();
    leadAgeController.dispose();
    contactNoController.dispose();
    emailIdController.dispose();
    addressController.dispose();
    cityController.dispose();
    stateController.dispose();
    pincodeController.dispose();
    districtController.dispose();
    mapLinkController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    enquirySourceController.dispose();
    sourceCategoryController.dispose();
    enquiryForController.dispose();
    followUpStatusController.dispose();
    statusController.dispose();
    transferStatusController.dispose();
    followUpTimeController.dispose();
    branchController.dispose();
    departmentController.dispose();
    searchUserController.dispose();
    assignToFollowUpController.dispose();
    followUpDateController.dispose();
    nextFollowUpDateController.dispose();
    remarksController.dispose();
    messageController.dispose();
    consumerNoController.dispose();
    consumerNameController.dispose();
    consumerContactNoController.dispose();
    subDivisionController.dispose();
    divisionController.dispose();
    circleController.dispose();
    connectedLoadController.dispose();
    proposedKWController.dispose();
    roofTypeController.dispose();
    workTypeController.dispose();
    inverterTypeController.dispose();
    invertorCapacityController.dispose();
    panelBrandController.dispose();
    panelCapacityController.dispose();
    panelPhaseController.dispose();
    projectCostController.dispose();
    commissionController.dispose();
    referenceNameController.dispose();
    leadByController.dispose();
    repController.dispose();
    peController.dispose();
    creController.dispose();
    leadtypeController.dispose();
    locationController.dispose();
    invoiceNoController.dispose();
    invoiceDateController.dispose();
    invoiceAmountController.dispose();
    deadlineDateController.dispose();
    installationDateController.dispose();
    expiryDateController.dispose();
  }
}
