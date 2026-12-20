class EnquirySourceItem {
  final int enquirySourceId;
  final String enquirySourceName;
  final int sourceCategoryId;
  final String sourceCategoryName;
  final int deleteStatus;

  const EnquirySourceItem({
    required this.enquirySourceId,
    required this.enquirySourceName,
    this.sourceCategoryId = 0,
    this.sourceCategoryName = '',
    this.deleteStatus = 0,
  });
}

class EnquiryForItem {
  final int enquiryForId;
  final String enquiryForName;
  final int deleteStatus;
  final int sourceCategoryId;
  final String sourceCategoryName;
  final List<Map<String, dynamic>>? customFields;
  final List<Map<String, dynamic>>? taskTypes;

  const EnquiryForItem({
    required this.enquiryForId,
    required this.enquiryForName,
    this.deleteStatus = 0,
    this.sourceCategoryId = 0,
    this.sourceCategoryName = '',
    this.customFields,
    this.taskTypes,
  });
}

class FollowUpStatusItem {
  final int? statusId;
  final String? statusName;
  final int? statusOrder;
  final int? followup;
  final dynamic isRegistered;
  final String? colorCode;

  const FollowUpStatusItem({
    this.statusId,
    this.statusName,
    this.statusOrder,
    this.followup,
    this.isRegistered,
    this.colorCode,
  });
}

class LeadStatusItem {
  final int? statusId;
  final String? statusName;
  final int? statusOrder;
  final String? viewInName;
  final int? viewInId;
  final int? followup;
  final dynamic isRegistered;
  final int? stageId;
  final String? stageName;
  final int? progressValue;
  final String? colorCode;
  final int? isTransfer;
  final int? isTime;
  final int? isTransferStatus;
  final int? isSendUser;
  final String? templateId;
  final int? isLinkForm;
  final int? formId;
  final String? formName;
  final int? isAmount;
  final int? departmentId;
  final String? departmentName;
  final int? userId;
  final String? userName;
  final String? statusDuration;
  final int? isCreateNew;
  final int? isShowFollowupDate;

  const LeadStatusItem({
    this.statusId,
    this.statusName,
    this.statusOrder,
    this.viewInName,
    this.viewInId,
    this.followup,
    this.isRegistered,
    this.stageId,
    this.stageName,
    this.progressValue,
    this.colorCode,
    this.isTransfer,
    this.isTime,
    this.isTransferStatus,
    this.isSendUser,
    this.templateId,
    this.isLinkForm,
    this.formId,
    this.formName,
    this.isAmount,
    this.departmentId,
    this.departmentName,
    this.userId,
    this.userName,
    this.statusDuration,
    this.isCreateNew,
    this.isShowFollowupDate,
  });
}

class UserDetailItem {
  final int userDetailsId;
  final String userDetailsName;
  final String? workingStatus;
  final String? allowAppLogin;
  final String? userType;
  final String? roleId;
  final String? mobile;
  final String? email;
  final String? departmentName;
  final String? departmentId;
  final String? branchName;
  final String? branchId;
  final String? deleteStatus;
  final String? empCode;

  const UserDetailItem({
    required this.userDetailsId,
    required this.userDetailsName,
    this.workingStatus,
    this.allowAppLogin,
    this.userType,
    this.roleId,
    this.mobile,
    this.email,
    this.departmentName,
    this.departmentId,
    this.branchName,
    this.branchId,
    this.deleteStatus,
    this.empCode,
  });
}

class TaskTypeItem {
  final int taskTypeId;
  final String taskTypeName;
  final String taskTypeColor;
  final String taskTypeImage;
  final int deleteStatus;
  final dynamic departmentIds;
  final dynamic branchIds;
  final int defaultStatusId;
  final int duration;
  final int manualCreation;
  final int commissionNumber;

  const TaskTypeItem({
    required this.taskTypeId,
    required this.taskTypeName,
    this.taskTypeColor = '',
    this.taskTypeImage = '',
    this.deleteStatus = 0,
    this.departmentIds,
    this.branchIds,
    this.defaultStatusId = 0,
    this.duration = 0,
    this.manualCreation = 1,
    this.commissionNumber = 0,
  });
}

class TaskTypeStatusItem {
  final int? statusId;
  final String? statusName;
  final int? statusOrder;
  final int? followup;
  final dynamic isRegistered;
  final String? colorCode;
  final int? taskTypeId;
  final int? enquiryForId;

  const TaskTypeStatusItem({
    this.statusId,
    this.statusName,
    this.statusOrder,
    this.followup,
    this.isRegistered,
    this.colorCode,
    this.taskTypeId,
    this.enquiryForId,
  });
}

class AmcStatusItem {
  final int? amcStatusId;
  final String? amcStatusName;

  const AmcStatusItem({this.amcStatusId, this.amcStatusName});
}

class DocumentTypeItem {
  final int? documentTypeId;
  final String? documentTypeName;

  const DocumentTypeItem({this.documentTypeId, this.documentTypeName});
}

class LocationItem {
  final int? locationId;
  final String? locationName;

  const LocationItem({this.locationId, this.locationName});
}

class DistrictItem {
  final int? districtId;
  final String? districtName;

  const DistrictItem({this.districtId, this.districtName});
}

class DurationItem {
  final int? durationId;
  final String? durationName;
  final int? durationNo;

  const DurationItem({this.durationId, this.durationName, this.durationNo});
}

class IntervalItem {
  final int? intervalId;
  final String? intervalName;
  final int? intervalsNo;

  int? get intervalsId => intervalId;
  String? get intervalsName => intervalName;

  const IntervalItem({this.intervalId, this.intervalName, this.intervalsNo});
}
