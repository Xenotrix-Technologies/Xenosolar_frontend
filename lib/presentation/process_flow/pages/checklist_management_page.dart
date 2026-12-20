import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/settings/repositories/settings_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/settings/models/document_checklist_model.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';
import 'package:xeno_crm_flutter/presentation/process_flow/widgets/add_checklist_management_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/confirmation_dialog_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_button_widget.dart';

class CheckListManagementWidget extends StatefulWidget {
  final String customerId;

  const CheckListManagementWidget({
    super.key,
    required this.customerId,
  });

  @override
  State<CheckListManagementWidget> createState() =>
      _CheckListManagementWidgetState();
}

class _CheckListManagementWidgetState extends State<CheckListManagementWidget> {
  Future<List<DocumentChecklistModel>>? checkListListFuture;

  List<DocumentChecklistModel> documentList = [];

  @override
  void initState() {
    super.initState();
    checkListListFuture =
        sl<SettingsRepository>().getDocumentChecklist(widget.customerId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: MediaQuery.of(context).size.width < 600
          ? AppBar(
              backgroundColor: AppColors.whiteColor,
              elevation: 0,
              leadingWidth: 56,
              leading: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Container(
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
              title: Text(
                'Checklist Management',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textBlue800,
                ),
              ),
            )
          : null,
      body: Column(
        children: [
          const SizedBox(height: 10),

          // You can uncomment and customize the list when needed:
          Expanded(
            child: FutureBuilder<List<DocumentChecklistModel>>(
                future: checkListListFuture,
                builder: (contextBuilder, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          SizedBox(
                            width: 40,
                            height: 40,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.appViolet),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Loading checklist data...',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textGrey1,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  documentList = snapshot.data ?? [];

                  if (documentList.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 30),
                          Icon(Icons.category_outlined,
                              size: 60,
                              color: AppColors.textGrey1.withValues(alpha: 0.3)),
                          const SizedBox(height: 16),
                          Text(
                            'No checklist found',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textGrey1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try refreshing or adding new checklist',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textGrey1.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (AppStyles.isWebScreen(context)) {
                    const borderColor = AppColors.silver;
                    return Container(
                      margin: const EdgeInsets.only(top: 10),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: borderColor),
                          left: BorderSide(color: borderColor),
                        ),
                      ),
                      child: Column(
                        children: [
                          // Header
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildHeaderCell('#', width: 50.0),
                                _buildHeaderCell('Checklist ID', flex: 2),
                                _buildHeaderCell('Created By', flex: 3),
                                _buildHeaderCell('Created Date', flex: 2),
                                _buildHeaderCell('Options', flex: 1),
                              ],
                            ),
                          ),
                          // List
                          Expanded(
                            child: ListView.builder(
                              itemCount: documentList.length,
                              itemBuilder: (context, index) {
                                DocumentChecklistModel checklistModel =
                                    documentList[index];
                                String formattedDate = '';
                                if (checklistModel.entryDate != null) {
                                  try {
                                    final date = DateTime.parse(
                                        checklistModel.entryDate!);
                                    formattedDate =
                                        DateFormat('dd MMM yyyy').format(date);
                                  } catch (e) {
                                    formattedDate =
                                        checklistModel.entryDate ?? '';
                                  }
                                }
                                return IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _buildDataCell((index + 1).toString(),
                                          width: 50.0),
                                      _buildDataCell(
                                          checklistModel
                                              .documentCheckListMasterId
                                              .toString(),
                                          flex: 2,
                                          isBold: true),
                                      _buildDataCell(
                                          checklistModel.usrName ?? 'Unknown',
                                          flex: 3),
                                      _buildDataCell(formattedDate, flex: 2),
                                      _buildWidgetCell(
                                        flex: 1,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            IconButton(
                                              tooltip: 'View',
                                              icon: const Icon(Icons.visibility,
                                                  size: 20, color: AppColors.navy),
                                              onPressed: () {
                                                showDialog(
                                                  context: context,
                                                  builder:
                                                      (BuildContext context) {
                                                    return AddCheckListManagementWidget(
                                                      documentChecklistModel:
                                                          checklistModel,
                                                    );
                                                  },
                                                ).then((value) {
                                                  if (null != value && value) {
                                                    setState(() {
                                                      checkListListFuture =
                                                          sl<SettingsRepository>()
                                                              .getDocumentChecklist(
                                                                  widget
                                                                      .customerId);
                                                    });
                                                  }
                                                });
                                              },
                                            ),
                                            if (context.read<PermissionBloc>().state.menuIsDeleteMap[37] ==
                                                1)
                                              IconButton(
                                                tooltip: 'Delete',
                                                icon: const Icon(Icons.delete,
                                                    size: 20,
                                                    color: AppColors.error),
                                                onPressed: () {
                                                  showConfirmationDialog(
                                                    isLoading: false,
                                                    context: context,
                                                    title: 'Confirm Deletion',
                                                    content:
                                                        'Are you sure you want to delete this checklist?',
                                                    onCancel: () {
                                                      Navigator.of(context)
                                                          .pop();
                                                    },
                                                    onConfirm: () async {
                                                      await GlobalLoader.showLoader(context);
                                                      await sl<SettingsRepository>()
                                                          .deleteDocumentChecklist(
                                                              checklistModel
                                                                  .documentCheckListMasterId!
                                                                  .toString());
                                                      GlobalLoader.stopLoader(context);
                                                      if (!mounted) return;
                                                      Navigator.of(context)
                                                          .pop();
                                                      setState(() {
                                                        checkListListFuture =
                                                            sl<SettingsRepository>()
                                                                .getDocumentChecklist(
                                                                    widget
                                                                        .customerId);
                                                      });
                                                    },
                                                    confirmButtonText: 'Delete',
                                                  );
                                                },
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: documentList.length,
                    itemBuilder: (context, index) {
                      DocumentChecklistModel checklistModel =
                          documentList[index];

                      // Format the date if available
                      String formattedDate = '';
                      if (checklistModel.entryDate != null) {
                        try {
                          final date =
                              DateTime.parse(checklistModel.entryDate!);
                          formattedDate =
                              DateFormat('dd MMM yyyy').format(date);
                        } catch (e) {
                          formattedDate = checklistModel.entryDate ?? '';
                        }
                      }

                      return Card(
                          color: AppColors.surfaceLight,
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: InkWell(
                              borderRadius: BorderRadius.circular(4),
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AddCheckListManagementWidget(
                                      documentChecklistModel: checklistModel,
                                    );
                                  },
                                ).then((value) {
                                  if (null != value && value) {
                                    setState(() {
                                      checkListListFuture =
                                          sl<SettingsRepository>()
                                              .getDocumentChecklist(
                                                  widget.customerId);
                                    });
                                  }
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: AppColors.navy
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Icon(
                                        Icons.assignment_outlined,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Checklist #${(checklistModel.documentCheckListMasterId)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 16,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Created by: ${checklistModel.usrName ?? 'Unknown'}',
                                            style: TextStyle(
                                              color: AppColors.greyMid,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          formattedDate,
                                          style: TextStyle(
                                            color: AppColors.greyMid,
                                            fontSize: 14,
                                          ),
                                        ),
                                        if (context.read<PermissionBloc>().state.menuIsDeleteMap[37] ==
                                            1)
                                          InkWell(
                                              onTap: () {
                                                showConfirmationDialog(
                                                  isLoading: false,
                                                  context: context,
                                                  title: 'Confirm Deletion',
                                                  content:
                                                      'Are you sure you want to delete this checklist?',
                                                  onCancel: () {
                                                    Navigator.of(context).pop();
                                                  },
                                                  onConfirm: () async {
                                                    await GlobalLoader.showLoader(context);
                                                    await sl<SettingsRepository>()
                                                        .deleteDocumentChecklist(
                                                            checklistModel
                                                                .documentCheckListMasterId!
                                                                .toString());
                                                    GlobalLoader.stopLoader(context);
                                                    if (!mounted) return;
                                                    Navigator.of(context).pop();
                                                    setState(() {
                                                      checkListListFuture =
                                                          sl<SettingsRepository>()
                                                              .getDocumentChecklist(
                                                                  widget
                                                                      .customerId);
                                                    });
                                                  },
                                                  confirmButtonText: 'Delete',
                                                );
                                              },
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(8.0),
                                                child: Icon(
                                                  Icons.delete,
                                                  color: AppColors.error,
                                                ),
                                              ))
                                      ],
                                    ),
                                  ],
                                ),
                              )));
                    },
                  );
                }),
          ),
        ],
      ),
      floatingActionButton: AppStyles.isWebScreen(context) ||
              context.read<PermissionBloc>().state.menuIsSaveMap[37] != 1
          ? null
          : CustomElevatedButton(
              prefixIcon: Icons.add,
              radius: 32,
              buttonText: 'Add Checklist',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AddCheckListManagementWidget(
                      documentChecklistModel: DocumentChecklistModel(),
                    );
                  },
                ).then((value) {
                  if (null != value && value) {
                    setState(() {
                      checkListListFuture = sl<SettingsRepository>()
                          .getDocumentChecklist(widget.customerId);
                    });
                  }
                });
              },
              backgroundColor: AppColors.bluebutton,
              borderColor: AppColors.bluebutton,
              textColor: AppColors.whiteColor,
            ),
    );
  }

  Widget _buildHeaderCell(String text,
      {int flex = 1, bool isAction = false, double? width}) {
    const borderColor = AppColors.silver;
    Widget child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(
          right: BorderSide(color: borderColor),
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: isAction
          ? const Center(child: Icon(Icons.add, color: AppColors.greyMid, size: 20))
          : Text(
              text,
              style: const TextStyle(
                color: AppColors.greyMid,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
    );

    if (width != null) {
      return SizedBox(width: width, child: child);
    }
    return Expanded(
      flex: flex,
      child: child,
    );
  }

  Widget _buildDataCell(String text,
      {int flex = 1, bool isBold = false, double? width}) {
    const borderColor = AppColors.silver;
    Widget child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(
          right: BorderSide(color: borderColor),
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            fontSize: 12,
            color: AppColors.textBlack,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );

    if (width != null) {
      return SizedBox(width: width, child: child);
    }
    return Expanded(
      flex: flex,
      child: child,
    );
  }

  Widget _buildWidgetCell({required Widget child, int flex = 1}) {
    const borderColor = AppColors.silver;
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        decoration: const BoxDecoration(
          color: AppColors.surfaceLight,
          border: Border(
            right: BorderSide(color: borderColor),
            bottom: BorderSide(color: borderColor),
          ),
        ),
        child: Align(alignment: Alignment.centerLeft, child: child),
      ),
    );
  }
}
