import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';

class EnquirySourceDto {
  final int enquirySourceId;
  final String enquirySourceName;
  final int sourceCategoryId;
  final String sourceCategoryName;
  final int deleteStatus;

  EnquirySourceDto({
    required this.enquirySourceId,
    required this.enquirySourceName,
    this.sourceCategoryId = 0,
    this.sourceCategoryName = '',
    this.deleteStatus = 0,
  });

  factory EnquirySourceDto.fromJson(Map<String, dynamic> json) =>
      EnquirySourceDto(
        sourceCategoryId: json["Source_Category_Id"] ?? 0,
        sourceCategoryName: json["Source_Category_Name"] ?? '',
        enquirySourceId: json['Enquiry_Source_Id'] ?? 0,
        enquirySourceName: json['Enquiry_Source_Name'] ?? '',
        deleteStatus: json['DeleteStatus'] ?? 0,
      );

  EnquirySourceItem toEntity() => EnquirySourceItem(
        enquirySourceId: enquirySourceId,
        enquirySourceName: enquirySourceName,
        sourceCategoryId: sourceCategoryId,
        sourceCategoryName: sourceCategoryName,
        deleteStatus: deleteStatus,
      );
}

class EnquiryForDto {
  final int enquiryForId;
  final String enquiryForName;
  final int deleteStatus;
  final int sourceCategoryId;
  final String sourceCategoryName;
  final List<Map<String, dynamic>>? customFields;
  final List<Map<String, dynamic>>? taskTypes;

  EnquiryForDto({
    required this.enquiryForId,
    required this.enquiryForName,
    this.deleteStatus = 0,
    this.sourceCategoryId = 0,
    this.sourceCategoryName = '',
    this.customFields,
    this.taskTypes,
  });

  factory EnquiryForDto.fromJson(Map<String, dynamic> json) => EnquiryForDto(
        sourceCategoryId: json["Source_Category_Id"] ?? 0,
        sourceCategoryName: json["Source_Category_Name"] ?? '',
        enquiryForId: json['Enquiry_For_Id'] ?? 0,
        enquiryForName: json['Enquiry_For_Name'] ?? '',
        deleteStatus: json['DeleteStatus'] ?? 0,
        customFields: json['custom_fields'] != null
            ? List<Map<String, dynamic>>.from(json['custom_fields'])
            : null,
        taskTypes: json['Task_Types'] != null
            ? List<Map<String, dynamic>>.from(json['Task_Types'])
            : null,
      );

  EnquiryForItem toEntity() => EnquiryForItem(
        enquiryForId: enquiryForId,
        enquiryForName: enquiryForName,
        deleteStatus: deleteStatus,
        sourceCategoryId: sourceCategoryId,
        sourceCategoryName: sourceCategoryName,
        customFields: customFields,
        taskTypes: taskTypes,
      );
}

class FollowUpStatusDto {
  final int? statusId;
  final String? statusName;
  final int? statusOrder;
  final int? followup;
  final dynamic isRegistered;
  final String? colorCode;

  FollowUpStatusDto({
    this.statusId,
    this.statusName,
    this.statusOrder,
    this.followup,
    this.isRegistered,
    this.colorCode,
  });

  factory FollowUpStatusDto.fromJson(Map<String, dynamic> json) =>
      FollowUpStatusDto(
        statusId: json["Status_Id"],
        statusName: json["Status_Name"],
        statusOrder: json["Status_Order"],
        followup: json["Followup"],
        isRegistered: json["Is_Registered"] ?? json["registered"],
        colorCode: json["Color_Code"],
      );

  FollowUpStatusItem toEntity() => FollowUpStatusItem(
        statusId: statusId,
        statusName: statusName,
        statusOrder: statusOrder,
        followup: followup,
        isRegistered: isRegistered,
        colorCode: colorCode,
      );
}

class LeadStatusDto {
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

  LeadStatusDto({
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

  factory LeadStatusDto.fromJson(Map<String, dynamic> json) => LeadStatusDto(
        statusId: json["Status_Id"],
        statusName: json["Status_Name"],
        statusOrder: json["Status_Order"],
        viewInName: json["ViewIn_Name"],
        viewInId: json["ViewIn_Id"],
        followup: json["Followup"],
        isRegistered: json["Is_Registered"] ?? json["registered"],
        stageId: json["Stage_Id"],
        stageName: json["Stage_Name"],
        progressValue: json["Progress_Value"],
        colorCode: json["Color_Code"]?.toString(),
        isTransfer: json["Is_Transfer"],
        isTime: json["Is_Time"],
        isTransferStatus: json["Is_Transfer_Status"],
        isSendUser: json["Is_Send_User"],
        templateId: json["Template_Id"]?.toString(),
        isLinkForm: json["Is_Link_Form"],
        formId: json["Form_Id"],
        formName: json["Form_Name"],
        isAmount: json["Is_Amount"],
        departmentId: json["Department_Id"],
        departmentName: json["Department_Name"],
        userId: json["User_Id"],
        userName: json["User_Name"],
        statusDuration: json["Status_Duration"]?.toString(),
        isCreateNew: json["Is_Create_New"],
        isShowFollowupDate: json["Is_Show_Followup_Date"],
      );

  LeadStatusItem toEntity() => LeadStatusItem(
        statusId: statusId,
        statusName: statusName,
        statusOrder: statusOrder,
        viewInName: viewInName,
        viewInId: viewInId,
        followup: followup,
        isRegistered: isRegistered,
        stageId: stageId,
        stageName: stageName,
        progressValue: progressValue,
        colorCode: colorCode,
        isTransfer: isTransfer,
        isTime: isTime,
        isTransferStatus: isTransferStatus,
        isSendUser: isSendUser,
        templateId: templateId,
        isLinkForm: isLinkForm,
        formId: formId,
        formName: formName,
        isAmount: isAmount,
        departmentId: departmentId,
        departmentName: departmentName,
        userId: userId,
        userName: userName,
        statusDuration: statusDuration,
        isCreateNew: isCreateNew,
        isShowFollowupDate: isShowFollowupDate,
      );
}

class UserDetailDto {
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

  UserDetailDto({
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
  });

  factory UserDetailDto.fromJson(Map<String, dynamic> json) => UserDetailDto(
        userDetailsId: json["User_Details_Id"] ?? 0,
        userDetailsName: json["User_Details_Name"] ?? '',
        workingStatus: json["Working_Status"]?.toString() ?? '0',
        userType: json["User_Type"]?.toString() ?? '0',
        roleId: json["Role_Id"]?.toString() ?? '0',
        mobile: json["Mobile"]?.toString() ?? '',
        email: json["Email"] ?? '',
        deleteStatus: json["DeleteStatus"]?.toString() ?? '0',
        allowAppLogin: json["Allow_App_Login"]?.toString() ?? '0',
        branchId: json["Branch_Id"]?.toString() ?? '0',
        branchName: json["Branch_Name"] ?? '',
        departmentId: json["Department_Id"]?.toString() ?? '0',
        departmentName: json["Department_Name"]?.toString() ?? '',
      );

  UserDetailItem toEntity() => UserDetailItem(
        userDetailsId: userDetailsId,
        userDetailsName: userDetailsName,
        workingStatus: workingStatus,
        allowAppLogin: allowAppLogin,
        userType: userType,
        roleId: roleId,
        mobile: mobile,
        email: email,
        departmentName: departmentName,
        departmentId: departmentId,
        branchName: branchName,
        branchId: branchId,
        deleteStatus: deleteStatus,
      );
}

class TaskTypeDto {
  final int taskTypeId;
  final String taskTypeName;
  final String taskTypeColor;
  final String taskTypeImage;
  final int deleteStatus;
  final dynamic departmentIds;
  final dynamic branchIds;
  final int defaultStatusId;
  final int duration;

  TaskTypeDto({
    required this.taskTypeId,
    required this.taskTypeName,
    this.taskTypeColor = '',
    this.taskTypeImage = '',
    this.deleteStatus = 0,
    this.departmentIds,
    this.branchIds,
    this.defaultStatusId = 0,
    this.duration = 0,
  });

  factory TaskTypeDto.fromJson(Map<String, dynamic> json) => TaskTypeDto(
        taskTypeId: json["Task_Type_Id"] ?? 0,
        taskTypeName: json["Task_Type_Name"] ?? '',
        taskTypeColor: json["Task_Type_Color"] ?? '',
        taskTypeImage: json["Task_Type_Image"] ?? '',
        deleteStatus: json["DeleteStatus"] ?? 0,
        departmentIds: json["Department_Ids"],
        branchIds: json["Branch_Ids"],
        defaultStatusId: json["Default_Status_Id"] ?? 0,
        duration: json["Duration"] ?? 0,
      );

  TaskTypeItem toEntity() => TaskTypeItem(
        taskTypeId: taskTypeId,
        taskTypeName: taskTypeName,
        taskTypeColor: taskTypeColor,
        taskTypeImage: taskTypeImage,
        deleteStatus: deleteStatus,
        departmentIds: departmentIds,
        branchIds: branchIds,
        defaultStatusId: defaultStatusId,
        duration: duration,
      );
}

class TaskTypeStatusDto {
  final int? statusId;
  final String? statusName;
  final int? statusOrder;
  final int? followup;
  final dynamic isRegistered;
  final String? colorCode;
  final int? taskTypeId;
  final int? enquiryForId;

  TaskTypeStatusDto({
    this.statusId,
    this.statusName,
    this.statusOrder,
    this.followup,
    this.isRegistered,
    this.colorCode,
    this.taskTypeId,
    this.enquiryForId,
  });

  factory TaskTypeStatusDto.fromJson(Map<String, dynamic> json) =>
      TaskTypeStatusDto(
        statusId: json["Status_Id"],
        statusName: json["Status_Name"],
        statusOrder: json["Status_Order"],
        followup: json["Followup"],
        isRegistered: json["Is_Registered"] ?? json["registered"],
        colorCode: json["Color_Code"]?.toString(),
        taskTypeId: json["Task_Type_Id"],
        enquiryForId: json["Enquiry_For_Id"],
      );

  TaskTypeStatusItem toEntity() => TaskTypeStatusItem(
        statusId: statusId,
        statusName: statusName,
        statusOrder: statusOrder,
        followup: followup,
        isRegistered: isRegistered,
        colorCode: colorCode,
        taskTypeId: taskTypeId,
        enquiryForId: enquiryForId,
      );
}

class AmcStatusDto {
  final int? amcStatusId;
  final String? amcStatusName;

  AmcStatusDto({this.amcStatusId, this.amcStatusName});

  factory AmcStatusDto.fromJson(Map<String, dynamic> json) => AmcStatusDto(
        amcStatusId: json['AMC_Status_Id'] ?? 0,
        amcStatusName: json['AMC_Status_Name'] ?? '',
      );

  AmcStatusItem toEntity() => AmcStatusItem(
        amcStatusId: amcStatusId,
        amcStatusName: amcStatusName,
      );
}

class DocumentTypeDto {
  final int? documentTypeId;
  final String? documentTypeName;

  DocumentTypeDto({this.documentTypeId, this.documentTypeName});

  factory DocumentTypeDto.fromJson(Map<String, dynamic> json) =>
      DocumentTypeDto(
        documentTypeId: json['Document_Type_Id'] ?? 0,
        documentTypeName: json['Document_Type_Name'] ?? '',
      );

  DocumentTypeItem toEntity() => DocumentTypeItem(
        documentTypeId: documentTypeId,
        documentTypeName: documentTypeName,
      );
}

class LocationDto {
  final int? locationId;
  final String? locationName;

  LocationDto({this.locationId, this.locationName});

  factory LocationDto.fromJson(Map<String, dynamic> json) => LocationDto(
        locationId: int.tryParse(json["Location_Id"].toString()) ?? 0,
        locationName: json["Location_Name"]?.toString() ?? '',
      );

  LocationItem toEntity() => LocationItem(
        locationId: locationId,
        locationName: locationName,
      );
}

class DistrictDto {
  final int? districtId;
  final String? districtName;

  DistrictDto({this.districtId, this.districtName});

  factory DistrictDto.fromJson(Map<String, dynamic> json) => DistrictDto(
        districtId: json["District_Id"],
        districtName: json["District_Name"],
      );

  DistrictItem toEntity() => DistrictItem(
        districtId: districtId,
        districtName: districtName,
      );
}

class DurationDto {
  final int? durationId;
  final String? durationName;

  DurationDto({this.durationId, this.durationName});

  factory DurationDto.fromJson(Map<String, dynamic> json) => DurationDto(
        durationId: json['Duation_Id'] ?? 0,
        durationName: json['Duration_Name'] ?? '',
      );

  DurationItem toEntity() => DurationItem(
        durationId: durationId,
        durationName: durationName,
      );
}

class IntervalDto {
  final int? intervalId;
  final String? intervalName;

  IntervalDto({this.intervalId, this.intervalName});

  factory IntervalDto.fromJson(Map<String, dynamic> json) => IntervalDto(
        intervalId: json['Intervals_Id'] ?? 0,
        intervalName: json['Intervals_Name'] ?? '',
      );

  IntervalItem toEntity() => IntervalItem(
        intervalId: intervalId,
        intervalName: intervalName,
      );
}
