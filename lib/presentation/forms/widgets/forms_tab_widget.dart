import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/forms/form_settings_bloc.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/forms/repositories/forms_repository.dart';
import 'package:xeno_crm_flutter/infrastructure/forms/models/form_model.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';
import 'package:xeno_crm_flutter/presentation/forms/widgets/custom_form_filler_view.dart';
import 'package:xeno_crm_flutter/infrastructure/core/pdf_action_helper.dart';

class FormsTabWidget extends StatefulWidget {
  final String customerId;
  const FormsTabWidget({super.key, required this.customerId});

  @override
  State<FormsTabWidget> createState() => _FormsTabWidgetState();
}

class _FormsTabWidgetState extends State<FormsTabWidget> {
  @override
  void initState() {
    super.initState();
    _fetchForms();
  }

  void _fetchForms() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<FormSettingsBloc>()
          .add(LoadCustomerFormDataEvent(customerId: widget.customerId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final formProvider = context.watch<FormSettingsBloc>().state;
    final bool isLoading = formProvider.isLoading;
    final List<FormModel> customerForms =
        formProvider.customerFormData is List<FormModel>
            ? formProvider.customerFormData as List<FormModel>
            : <FormModel>[];

    return Scaffold(
      backgroundColor: AppColors.surfaceLight, // Light grey background
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.bluebutton,
              ),
            )
          : customerForms.isEmpty
              ? _buildEmptyState()
              : _buildFormsList(customerForms),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 64,
            color: AppColors.surfaceMuted,
          ),
          const SizedBox(height: 16),
          const Text(
            "No forms submitted yet",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormsList(List<FormModel> forms) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: forms.length,
      itemBuilder: (context, index) {
        final form = forms[index];
        return _buildFormCard(form, index + 1);
      },
    );
  }

  Widget _buildFormCard(FormModel form, int serialNum) {
    final settingsprovider = context.watch<PermissionBloc>().state;

    // Format date string safely
    String dateStr = "N/A";
    if (form.createdDate != null) {
      dateStr = form.createdDate!.split('T')[0];
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Serial Number / Badge
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Center(
                child: Text(
                  serialNum.toString(),
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    form.name.toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.person_outline,
                          size: 14, color: AppColors.navy),
                      const SizedBox(width: 4),
                      Text(
                        "User: ${form.createdUser ?? "N/A"}",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.calendar_today_outlined,
                          size: 14, color: AppColors.navy),
                      const SizedBox(width: 4),
                      Text(
                        dateStr,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Actions
            Column(
              children: [
                if (settingsprovider.menuIsEditMap[85] == 1)
                  IconButton(
                    icon: const Icon(Icons.edit_note, color: AppColors.navy),
                    onPressed: () => _showEditDialog(form),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                const SizedBox(height: 8),
                if (!kIsWeb) ...[
                  IconButton(
                    icon: const Icon(Icons.share, color: AppColors.navy),
                    onPressed: () async {
                      if (form.instanceId != null) {
                        PdfActionHelper.showShareOptions(
                          context: context,
                          title: 'Form ${form.name}',
                          onGenerate: () async {
                            await GlobalLoader.showLoader(context);
                            final bytes =
                                await sl<FormsRepository>().fetchFormPdfBytes({
                              'Customer_Id': widget.customerId,
                              'Form_Data_Details_Id': form.instanceId!,
                            });
                            GlobalLoader.stopLoader(context);
                            return bytes ?? Uint8List(0);
                          },
                        );
                      }
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(height: 8),
                ],
                IconButton(
                  icon: const Icon(Icons.print_outlined,
                      color: AppColors.warning),
                  onPressed: () async {
                    if (form.instanceId != null) {
                      await GlobalLoader.showLoader(context);
                      final bytes =
                          await sl<FormsRepository>().fetchFormPdfBytes({
                        'Customer_Id': widget.customerId,
                        'Form_Data_Details_Id': form.instanceId!,
                        if (form.taskId != null) 'Task_Id': form.taskId!,
                      });
                      GlobalLoader.stopLoader(context);
                      if (bytes != null && bytes.isNotEmpty) {
                        await Printing.layoutPdf(
                          onLayout: (_) async => bytes,
                        );
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('Print not available for this record')),
                      );
                    }
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text, {int flex = 1, double? width}) {
    const borderColor = AppColors.silver;
    Widget child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(
          right: BorderSide(color: borderColor),
          bottom: BorderSide(color: borderColor, width: 1.5),
        ),
      ),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          color: AppColors.navy,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );

    if (width != null) return SizedBox(width: width, child: child);
    return Expanded(flex: flex, child: child);
  }

  Widget _buildDataCell(String text,
      {int flex = 1, bool isBold = false, double? width}) {
    const borderColor = AppColors.silver;
    Widget child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
          style: GoogleFonts.plusJakartaSans(
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            fontSize: 12,
            color: AppColors.navy,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );

    if (width != null) return SizedBox(width: width, child: child);
    return Expanded(flex: flex, child: child);
  }

  Widget _buildWidgetCell(
      {required Widget child, int flex = 1, double? width}) {
    const borderColor = AppColors.silver;
    Widget cellChild = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(
          right: BorderSide(color: borderColor),
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: child,
    );

    if (width != null) return SizedBox(width: width, child: cellChild);
    return Expanded(flex: flex, child: cellChild);
  }

  void _showEditDialog(FormModel form) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: CustomFormFillerView(
            form: form,
            taskId: form.taskId ?? 0,
            customerId: int.tryParse(widget.customerId) ?? form.customerId ?? 0,
            taskTypeId: form.taskTypeId?.toString() ?? "",
            formDataDetailsId: form.instanceId?.toString(),
            onSaved: () {
              _fetchForms();
            },
          ),
        ),
      ),
    );
  }
}
