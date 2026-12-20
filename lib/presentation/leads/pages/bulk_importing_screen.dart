import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_bloc.dart';
import 'package:xeno_crm_flutter/application/dashboard/dashboard_event.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/core/entities/dropdown_entities.dart';
import 'package:xeno_crm_flutter/domain/leads/repositories/leads_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/core/csv_function.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_button_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_dropdown_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_text_field.dart';

class BulkImportScreen extends StatefulWidget {
  static String route = RouteNames.bulkImport;
  const BulkImportScreen({super.key});

  @override
  State<BulkImportScreen> createState() => _BulkImportScreenState();
}

class _BulkImportScreenState extends State<BulkImportScreen> {
  List data = [];
  bool _isPickingFile = false;
  bool _isImporting = false;
  double _importProgress = 0.0;
  String _importStatusText = '';

  int? _selectedStatusId;
  int? _selectedUserId;
  int? _selectedEnquirySourceId;
  int? _selectedEnquiryForId;
  String _selectedEnquiryForName = '';

  final TextEditingController _statusController = TextEditingController();
  final TextEditingController _assignToFollowUpController =
      TextEditingController();
  final TextEditingController _enquirySourceController =
      TextEditingController();
  final TextEditingController _nextFollowUpDateController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dropDownBloc = context.read<DropDownBloc>();
      final dropDownState = dropDownBloc.state;

      if (dropDownState.searchUserDetails.isEmpty) {
        dropDownBloc.add(const LoadUserDetailsEvent());
      }
      if (dropDownState.followUpData.isEmpty) {
        dropDownBloc.add(const LoadFollowUpStatusEvent('1'));
      }
      if (dropDownState.enquiryForList.isEmpty) {
        dropDownBloc.add(const LoadEnquiryForEvent());
      }
      if (dropDownState.enquiryData.isEmpty) {
        dropDownBloc.add(const LoadEnquirySourcesEvent());
      }

      setState(() {
        _selectedStatusId = 0;
        _selectedUserId = 0;
        _selectedEnquirySourceId = 0;
        _selectedEnquiryForId = 0;
        _selectedEnquiryForName = '';
        _nextFollowUpDateController.text = '';
      });
    });
  }

  @override
  void dispose() {
    _statusController.dispose();
    _assignToFollowUpController.dispose();
    _enquirySourceController.dispose();
    _nextFollowUpDateController.dispose();
    super.dispose();
  }

  bool _isFollowupRequiredNew(List<LeadStatusItem> followUpData) {
    if (_selectedStatusId == null || _selectedStatusId == 0) return false;
    try {
      final selected = followUpData.firstWhere(
        (s) => s.statusId == _selectedStatusId,
      );
      return selected.followup == 1;
    } catch (_) {
      return false;
    }
  }

  Future<void> _downloadExcelFile() async {
    try {
      final byteData = await rootBundle.load('assets/excel_format.xlsx');
      final bytes = byteData.buffer.asUint8List();

      if (kIsWeb) {
        final dataUri =
            'data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64,${base64Encode(bytes)}';
        await launchUrl(Uri.parse(dataUri),
            mode: LaunchMode.externalApplication);
      } else if (Platform.isAndroid) {
        Directory? directory = await getDownloadsDirectory();
        directory ??= await getApplicationDocumentsDirectory();
        final filePath = '${directory.path}/excel_format.xlsx';
        final file = File(filePath);
        await file.writeAsBytes(bytes, flush: true);
        Fluttertoast.showToast(msg: 'Downloaded to $filePath');
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final filePath = '${directory.path}/excel_format.xlsx';
        final file = File(filePath);
        await file.writeAsBytes(bytes, flush: true);
        Fluttertoast.showToast(msg: 'Downloaded to $filePath');
      }
    } catch (e) {
      log('Error downloading excel format: $e');
    }
  }

  Future<void> _saveBulkImport({
    required List dataList,
    required int statusId,
    required String statusName,
    required String followUpDate,
    required int toUserId,
    required String toUserName,
    required int followUp,
    required int enquiryForId,
    required String enquiryForName,
    required int enquirySourceId,
    required String enquirySourceName,
  }) async {
    try {
      setState(() {
        _isImporting = true;
        _importProgress = 0.0;
        _importStatusText = 'Preparing import...';
      });

      String formattedFollowUpDate = '';
      if (followUpDate.isNotEmpty) {
        DateTime parsedDate;
        try {
          parsedDate = DateFormat('dd MMM yyyy').parse(followUpDate);
        } catch (e) {
          parsedDate = DateTime.parse(followUpDate);
        }
        formattedFollowUpDate = DateFormat('yyyy-MM-dd').format(parsedDate);
      }

      final storage = sl<StorageService>();
      final String userId = storage.userId;
      final String userName = storage.userName;
      final leadsRepo = sl<LeadsRepository>();

      final int totalRecords = dataList.length;
      const int batchSize = 100;
      int processedCount = 0;

      for (int i = 0; i < totalRecords; i += batchSize) {
        final int end =
            (i + batchSize < totalRecords) ? i + batchSize : totalRecords;
        final List batch = dataList.sublist(i, end);

        bool batchSuccess = false;
        int retryCount = 0;
        const int maxRetries = 3;

        while (!batchSuccess && retryCount < maxRetries) {
          try {
            if (mounted) {
              setState(() {
                _importStatusText = retryCount == 0
                    ? 'Importing ${i + 1} to $end of $totalRecords...'
                    : 'Retrying batch ${i + 1}-$end (Attempt ${retryCount + 1}/$maxRetries)...';
              });
            }

            final ok = await leadsRepo.bulkImport({
              "Lead_Details": batch,
              "By_User_Id": userId,
              "By_User_Name": userName,
              "Status": statusId,
              "Status_Name": statusName,
              "To_User": toUserId,
              "To_User_Name": toUserName,
              "Enquiry_Source": enquirySourceId,
              "Enquiry_Source_Name": enquirySourceName,
              "Next_FollowUp_Date": formattedFollowUpDate,
              "Status_FollowUp": followUp,
              "Remark": '',
              "Enquiry_For_Id": enquiryForId,
              "Enquiry_For_Name": enquiryForName
            });

            if (ok) {
              processedCount += batch.length;
              batchSuccess = true;
              if (mounted) {
                setState(() {
                  _importProgress = processedCount / totalRecords;
                });
              }
            } else {
              retryCount++;
              if (retryCount >= maxRetries) {
                throw Exception(
                    "Batch import failed at record ${i + 1} after $maxRetries attempts.");
              }
              await Future.delayed(const Duration(seconds: 2));
            }
          } catch (e) {
            log('Batch Error (Attempt ${retryCount + 1}): $e');
            retryCount++;
            if (retryCount >= maxRetries) {
              rethrow;
            }
            if (mounted) {
              setState(() {
                _importStatusText = 'Connection reset. Retrying in 2 seconds...';
              });
            }
            await Future.delayed(const Duration(seconds: 2));
          }
        }
      }

      if (mounted) {
        setState(() {
          _importStatusText = 'Import Complete!';
          _importProgress = 1.0;
        });
      }

      Fluttertoast.showToast(
        msg: "Success! $totalRecords leads imported.",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppColors.ink,
        textColor: AppColors.surfaceLight,
      );

      if (mounted) {
        context
            .read<DashboardBloc>()
            .add(const RefreshDashboardEvent(isSilent: true));
      }
    } catch (e) {
      log('Import Exception: $e');
      if (mounted) {
        setState(() {
          _importStatusText = 'Import failed. Process stopped.';
        });
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Import Error'),
            content:
                Text('The import stopped due to an error: ${e.toString()}'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const double minContentWidth = 800.0;
    final dropDownState = context.watch<DropDownBloc>().state;
    final menuIsSaveMap = context.watch<PermissionBloc>().state.menuIsSaveMap;

    return LayoutBuilder(builder: (contextx, constraints) {
      return SizedBox(
        width: constraints.maxWidth < minContentWidth
            ? minContentWidth
            : constraints.maxWidth,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 15),
                  if (menuIsSaveMap[20].toString() == '1')
                    CustomElevatedButton(
                      buttonText:
                          _isPickingFile ? 'Picking...' : 'Upload Excel',
                      onPressed: _isPickingFile
                          ? null
                          : () async {
                              setState(() => _isPickingFile = true);
                              try {
                                var d = await pickAndLoadExcelFile();
                                if (mounted) {
                                  setState(() {
                                    data.clear();
                                    data = d;
                                  });
                                }
                              } finally {
                                if (mounted) {
                                  setState(() => _isPickingFile = false);
                                }
                              }
                            },
                      radius: 4,
                      backgroundColor: AppColors.whiteColor,
                      borderColor: AppColors.silver,
                      textColor: AppColors.navy,
                    ),
                  const SizedBox(width: 10),
                  if (data.isNotEmpty)
                    CustomElevatedButton(
                      radius: 4,
                      backgroundColor: AppColors.secondaryBlue,
                      borderColor: AppColors.secondaryBlue,
                      textColor: AppColors.whiteColor,
                      onPressed: _isImporting
                          ? null
                          : () async {
                              final selectedStatus =
                                  dropDownState.followUpData.firstWhere(
                                (status) =>
                                    status.statusId == _selectedStatusId,
                                orElse: () => const LeadStatusItem(
                                  followup: 0,
                                  statusId: 0,
                                  statusName: '',
                                  statusOrder: 0,
                                ),
                              );

                              final selectedUser =
                                  dropDownState.searchUserDetails.firstWhere(
                                (user) =>
                                    user.userDetailsId == _selectedUserId,
                                orElse: () => const UserDetailItem(
                                  userDetailsId: 0,
                                  userDetailsName: '',
                                ),
                              );

                              final selectedEnquirySource =
                                  dropDownState.enquiryData.firstWhere(
                                (source) =>
                                    source.enquirySourceId ==
                                    _selectedEnquirySourceId,
                                orElse: () => const EnquirySourceItem(
                                  sourceCategoryId: 0,
                                  sourceCategoryName: '',
                                  enquirySourceId: 0,
                                  enquirySourceName: '',
                                  deleteStatus: 0,
                                ),
                              );

                              if (!_validateFollowUpForm(
                                  dropDownState.followUpData,
                                  selectedStatus.statusName,
                                  selectedUser.userDetailsName)) {
                                return;
                              }

                              await _saveBulkImport(
                                dataList: data,
                                statusId: _selectedStatusId ?? 0,
                                statusName: selectedStatus.statusName ?? '',
                                toUserId: _selectedUserId ?? 0,
                                toUserName: selectedUser.userDetailsName,
                                followUpDate: _nextFollowUpDateController.text,
                                followUp:
                                    _nextFollowUpDateController.text.isNotEmpty
                                        ? 1
                                        : 0,
                                enquiryForId: _selectedEnquiryForId ?? 0,
                                enquiryForName: _selectedEnquiryForName,
                                enquirySourceId: _selectedEnquirySourceId ?? 0,
                                enquirySourceName:
                                    selectedEnquirySource.enquirySourceName,
                              );

                              if (_importProgress == 1.0 && mounted) {
                                setState(() {
                                  data.clear();
                                });
                              }
                            },
                      buttonText: _isImporting ? 'Saving...' : 'Save',
                    )
                ],
              ),
              const SizedBox(height: 10),
              if (data.isEmpty)
                Column(
                  children: [
                    Image.asset('assets/images/excel_image.png'),
                    const SizedBox(height: 10),
                    CustomElevatedButton(
                      buttonText: 'Download Excel Format',
                      onPressed: _downloadExcelFile,
                      radius: 4,
                      backgroundColor: AppColors.secondaryBlue,
                      borderColor: AppColors.secondaryBlue,
                      textColor: AppColors.whiteColor,
                    ),
                  ],
                ),
              if (_isImporting)
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text(
                        _importStatusText,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          color: AppColors.secondaryBlue,
                        ),
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: _importProgress,
                        backgroundColor: AppColors.surfaceSubtle,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.secondaryBlue),
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${(_importProgress * 100).toStringAsFixed(1)}%',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              data.isEmpty && !_isImporting
                  ? Center(
                      child: Text(
                        'Please Choose File',
                        style: TextStyle(
                            fontSize: 35,
                            fontWeight: FontWeight.w900,
                            color: AppColors.surfaceMuted),
                      ),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18.0, vertical: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: CommonDropdown<int>(
                                    hintText: 'Follow-up Status*',
                                    items: dropDownState.followUpData
                                        .map((status) => DropdownItem<int>(
                                              id: status.statusId ?? 0,
                                              name: status.statusName ?? '',
                                            ))
                                        .toList(),
                                    controller: _statusController,
                                    onItemSelected: (selectedId) {
                                      setState(() {
                                        _selectedStatusId = selectedId;
                                        final selectedItem = dropDownState
                                            .followUpData
                                            .firstWhere(
                                          (status) =>
                                              status.statusId == selectedId,
                                        );
                                        _statusController.text =
                                            selectedItem.statusName ?? '';
                                        if (!_isFollowupRequiredNew(
                                            dropDownState.followUpData)) {
                                          _nextFollowUpDateController.clear();
                                        }
                                      });
                                    },
                                    selectedValue: _selectedStatusId),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: CommonDropdown<int>(
                                    hintText: 'Assigned Staff*',
                                    items: dropDownState.searchUserDetails
                                        .where((staff) =>
                                            staff.workingStatus == "1")
                                        .map((status) => DropdownItem<int>(
                                              id: status.userDetailsId,
                                              name: status.userDetailsName,
                                            ))
                                        .toList(),
                                    controller: _assignToFollowUpController,
                                    onItemSelected: (selectedId) {
                                      setState(() {
                                        _selectedUserId = selectedId;
                                        final selectedItem = dropDownState
                                            .searchUserDetails
                                            .firstWhere(
                                          (user) =>
                                              user.userDetailsId == selectedId,
                                        );
                                        _assignToFollowUpController.text =
                                            selectedItem.userDetailsName;
                                      });
                                    },
                                    selectedValue: _selectedUserId),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18.0, vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<int>(
                                  initialValue: _selectedEnquiryForId != null &&
                                          dropDownState.enquiryForList.any(
                                              (item) =>
                                                  item.enquiryForId ==
                                                  _selectedEnquiryForId)
                                      ? _selectedEnquiryForId
                                      : null,
                                  items: dropDownState.enquiryForList
                                      .map((status) => DropdownMenuItem<int>(
                                            value: status.enquiryForId,
                                            child: Text(
                                              status.enquiryForName,
                                              style:
                                                  const TextStyle(fontSize: 14),
                                            ),
                                          ))
                                      .toList(),
                                  onChanged: (int? newValue) {
                                    if (newValue != null) {
                                      final selectedEnquiryFor = dropDownState
                                          .enquiryForList
                                          .firstWhere((task) =>
                                              task.enquiryForId == newValue);
                                      setState(() {
                                        _selectedEnquiryForId = newValue;
                                        _selectedEnquiryForName =
                                            selectedEnquiryFor.enquiryForName;
                                      });
                                    }
                                  },
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textBlack,
                                  ),
                                  decoration: InputDecoration(
                                    label: RichText(
                                      text: TextSpan(
                                        text: 'Enquiry For',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textGrey3,
                                        ),
                                        children: const <TextSpan>[
                                          TextSpan(
                                            text: ' *',
                                            style: TextStyle(color: AppColors.error),
                                          ),
                                        ],
                                      ),
                                    ),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.auto,
                                    floatingLabelStyle:
                                        GoogleFonts.plusJakartaSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textGrey1,
                                    ),
                                    labelStyle: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textGrey3,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(4),
                                      borderSide: BorderSide(
                                        color: AppColors.textGrey2,
                                        width: 1,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(4),
                                      borderSide: BorderSide(
                                        color: AppColors.textGrey2,
                                        width: 1,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(4),
                                      borderSide: BorderSide(
                                        color: AppColors.textGrey2,
                                        width: 1,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                        vertical: 18, horizontal: 12),
                                  ),
                                  isDense: true,
                                  iconSize: 18,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: CommonDropdown<int>(
                                  hintText: 'Enquiry Source*',
                                  items: dropDownState.enquiryData
                                      .map((source) => DropdownItem<int>(
                                            id: source.enquirySourceId,
                                            name: source.enquirySourceName,
                                          ))
                                      .toList(),
                                  controller: _enquirySourceController,
                                  onItemSelected: (selectedId) {
                                    setState(() {
                                      _selectedEnquirySourceId = selectedId;
                                      final selectedItem = dropDownState
                                          .enquiryData
                                          .firstWhere(
                                        (source) =>
                                            source.enquirySourceId ==
                                            selectedId,
                                      );
                                      _enquirySourceController.text =
                                          selectedItem.enquirySourceName;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_isFollowupRequiredNew(dropDownState.followUpData))
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18.0, vertical: 8),
                            child: CustomTextField(
                              onTap: () async {
                                final DateTime? picked = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now()
                                      .add(const Duration(days: 365)),
                                );
                                if (picked != null) {
                                  _nextFollowUpDateController.text =
                                      DateFormat('dd MMM yyyy').format(picked);
                                }
                              },
                              readOnly: true,
                              height: 54,
                              controller: _nextFollowUpDateController,
                              hintText: 'Next Follow-up Date*',
                              suffixIcon: IconButton(
                                icon: const Icon(Icons.calendar_today),
                                onPressed: () async {
                                  final DateTime? picked = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now()
                                        .add(const Duration(days: 365)),
                                  );
                                  if (picked != null) {
                                    _nextFollowUpDateController.text =
                                        DateFormat('dd MMM yyyy')
                                            .format(picked);
                                  }
                                },
                              ),
                              labelText: '',
                            ),
                          ),
                        if (data.length > 50)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18.0, vertical: 8.0),
                            child: Text(
                              'Showing first 50 of ${data.length} records. Total ${data.length} records will be imported.',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppColors.secondaryBlue,
                                fontWeight: FontWeight.w600,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ListView.builder(
                            padding: const EdgeInsets.all(18),
                            itemCount: data.length > 50 ? 50 : data.length,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemBuilder: (c, i) {
                              return Card(
                                  color: AppColors.surfaceLight,
                                  surfaceTintColor: AppColors.surfaceLight,
                                  child: Padding(
                                    padding: const EdgeInsets.all(18.0),
                                    child: Column(
                                      children: [
                                        Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              const Expanded(
                                                  child: Text('Name')),
                                              const Text(':'),
                                              Expanded(
                                                  child: Text(data[i]['Name']
                                                      .toString()))
                                            ]),
                                        Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              const Expanded(
                                                  child: Text('Mobile')),
                                              const Text(':'),
                                              Expanded(
                                                  child: Text(data[i]['Mobile']
                                                      .toString()))
                                            ]),
                                      ],
                                    ),
                                  ));
                            }),
                      ],
                    ),
            ],
          ),
        ),
      );
    });
  }

  bool _validateFollowUpForm(List<LeadStatusItem> followUpData,
      String? statusName, String? userDetailsName) {
    String? errorMessage;

    if (_statusController.text.isEmpty ||
        statusName == null ||
        statusName.isEmpty) {
      errorMessage = 'Follow Up Status Required';
    } else if (_assignToFollowUpController.text.isEmpty ||
        userDetailsName == null ||
        userDetailsName.isEmpty) {
      errorMessage = 'Please Assign Staff';
    } else if (_isFollowupRequiredNew(followUpData) &&
        _nextFollowUpDateController.text.isEmpty) {
      errorMessage = 'Please select followup Date';
    } else if (_selectedEnquiryForId == null ||
        _selectedEnquiryForName.isEmpty) {
      errorMessage = 'Please select Enquiry For';
    } else if (_enquirySourceController.text.isEmpty) {
      errorMessage = 'Please select Enquiry Source';
    }
    if (errorMessage != null) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(
              'Cannot save',
              style: TextStyle(
                color: AppColors.secondaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              errorMessage!,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 16,
              ),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(
                  'OK',
                  style: TextStyle(
                    color: AppColors.secondaryBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          );
        },
      );
      return false;
    }

    return true;
  }
}
