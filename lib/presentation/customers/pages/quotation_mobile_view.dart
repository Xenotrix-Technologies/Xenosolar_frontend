import 'dart:io';
import 'package:xeno_crm_flutter/application/customers/quotation_form_bloc.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:printing/printing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart' hide StatusUtils;
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/add_quotation.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/confirmation_dialog_widget.dart';
import 'package:xeno_crm_flutter/constants/extensions.dart';
import 'package:xeno_crm_flutter/infrastructure/core/file_downloader.dart';
import 'package:xeno_crm_flutter/infrastructure/core/pdf_action_helper.dart';
import 'package:xeno_crm_flutter/constants/status_utils.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/pdf/print_commercial.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/pdf/print_residential.dart';

class QuotationMobileView extends StatefulWidget {
  const QuotationMobileView({super.key, required this.customerId});
  final String customerId;

  @override
  State<QuotationMobileView> createState() => _QuotationMobileViewState();
}

class _QuotationMobileViewState extends State<QuotationMobileView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuotationFormBloc>()
          .getQuatationList(widget.customerId, context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.whiteColor,
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Quotations',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (c) => QuotationCreationWidget(
                          customerId: widget.customerId,
                          quotationId: '0',
                          isEdit: false,
                        ),
                      ),
                    ),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.secondaryBlue,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.secondaryBlue.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        color: AppColors.surfaceLight,
                        size: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<QuotationFormBloc, QuotationFormState>(
          builder: (context, _) {
          final customerDetailsProvider = context.read<QuotationFormBloc>();
            if (customerDetailsProvider.isQuotationListLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (customerDetailsProvider.quotationList.isEmpty) {
              return Center(
                child: Column(
                  children: [
                    const SizedBox(
                      height: 80,
                    ),
                    Text(
                      'No quotations found.',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textBlack),
                    ),
                    const SizedBox(
                      height: 4,
                    ),
                    Text(
                      'Start by creating a new quotation.',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textGrey3),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: customerDetailsProvider.quotationList.length,
              itemBuilder: (context, index) {
                final item = customerDetailsProvider.quotationList[index];
                final settingsProvider =
                    context.read<SettingsBloc>().state;
                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.surfaceSubtle, width: 1.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.ink.withValues(alpha: 0.02),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                  ),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (c) => QuotationCreationWidget(
                            isEdit: true,
                            quotationId: item.quotationMasterId.toString(),
                            customerId: widget.customerId.toString(),
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 4,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: StatusUtils.getStatusColor(
                                      item.quotationStatusId),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item.productName,
                                  style: AppStyles.getBoldTextStyle(fontSize: 14),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 5, horizontal: 7),
                                decoration: BoxDecoration(
                                  color: StatusUtils.getStatusColor(
                                          item.quotationStatusId),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  item.quotationStatusName,
                                  style: AppStyles.getBoldTextStyle(
                                    fontSize: 11,
                                    fontColor: StatusUtils.getStatusTextColor(
                                        item.quotationStatusId),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              // Share 1 — API-generated PDF (menuIsViewMap[32])
                              if (context.read<PermissionBloc>().state.menuIsViewMap[32] == 1) ...[
                                if (!kIsWeb) ...[
                                  GestureDetector(
                                    onTap: () async {
                                      PdfActionHelper.showShareOptions(
                                        context: context,
                                        title: 'Quotation 1',
                                        pdfUrl:
                                            '${ApiConfig.getQuotationMasterPdf}?quotation_master_id=${item.quotationMasterId}',
                                        onGenerate: () async {
                                          final bytes =
                                              await customerDetailsProvider
                                                  .getQuotationMasterPdfBytes(item
                                                      .quotationMasterId
                                                      .toString());
                                          return bytes ?? Uint8List(0);
                                        },
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Tooltip(
                                        message: 'Share Quotation 1',
                                        child: Icon(Icons.share,
                                            size: 20, color: AppColors.primaryBlue),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                GestureDetector(
                                  onTap: () async {
                                    await GlobalLoader.showLoader(context);
                                    try {
                                      final bytes = await customerDetailsProvider
                                          .getQuotationMasterPdfBytes(
                                              item.quotationMasterId.toString());
                                      if (bytes != null && bytes.isNotEmpty) {
                                        final fileName =
                                            'Quotation_${item.quotationMasterId}.pdf';
                                        if (kIsWeb) {
                                          await FileDownloader.saveFile(
                                              bytes, fileName);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                  'Downloaded successfully'),
                                              backgroundColor: AppColors.success,
                                            ),
                                          );
                                        } else if (Platform.isAndroid) {
                                          try {
                                            await FileDownloader.saveFile(
                                                bytes, fileName);
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    'Downloaded to Downloads folder'),
                                                backgroundColor: AppColors.success,
                                              ),
                                            );
                                          } catch (e) {
                                            debugPrint('Download failed, falling back to share: $e');
                                            await Printing.sharePdf(
                                                bytes: bytes, filename: fileName);
                                          }
                                        } else {
                                          await Printing.sharePdf(
                                              bytes: bytes, filename: fileName);
                                        }
                                      }
                                    } catch (e) {
                                      debugPrint('Error downloading PDF: $e');
                                    } finally {
                                      GlobalLoader.stopLoader(context);
                                    }
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Tooltip(
                                      message: 'Download Quotation',
                                      child: Icon(Icons.download,
                                          size: 20, color: AppColors.success),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () async {
                                    await GlobalLoader.showLoader(context);
                                    try {
                                      final bytes = await customerDetailsProvider
                                          .getQuotationMasterPdfBytes(
                                              item.quotationMasterId.toString());
                                      if (bytes != null && bytes.isNotEmpty) {
                                        await Printing.layoutPdf(
                                          onLayout: (format) async => bytes,
                                          name: 'Quotation_${item.quotationMasterId}',
                                        );
                                      }
                                    } finally {
                                      GlobalLoader.stopLoader(context);
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Tooltip(
                                      message: 'Print Quotation 1',
                                      child: Icon(Icons.print,
                                          size: 20, color: AppColors.primaryBlue),
                                    ),
                                  ),
                                ),
                              ],
                              // Share 2 — Local Commercial/Residential PDF (menuIsViewMap[55])
                              if (context.read<PermissionBloc>().state.menuIsViewMap[55] == 1) ...[
                                if (!kIsWeb) ...[
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () async {
                                      PdfActionHelper.showShareOptions(
                                        context: context,
                                        title: item.quotationTypeId == 2
                                            ? 'Commercial PDF'
                                            : 'Residential PDF',
                                        onGenerate: () async {
                                          await customerDetailsProvider
                                              .getQuatationListByMasterId(
                                            item.quotationMasterId.toString(),
                                            context,
                                          );
                                          await customerDetailsProvider
                                              .fetchLeadDetails(
                                                  widget.customerId, context);
                                          context.read<SettingsBloc>().add(const LoadCompanyDetailsSettingsEvent());

                                          if (settingsProvider
                                                  .companyDetails.isNotEmpty &&
                                              customerDetailsProvider.leadDetails != null &&
                                              customerDetailsProvider
                                                  .quotationListByMaster.isNotEmpty) {
                                            if (item.quotationTypeId == 2) {
                                              return await generateCommercialPDFBytes(
                                                    context: context,
                                                    companyDetails: settingsProvider
                                                        .companyDetails[0],
                                                    customerDetails:
                                                        customerDetailsProvider
                                                            .leadDetails!,
                                                    quotationData:
                                                        customerDetailsProvider
                                                            .quotationListByMaster[0],
                                                  ) ??
                                                  Uint8List(0);
                                            } else {
                                              return await generateResidentialPDFBytes(
                                                    context: context,
                                                    companyDetails: settingsProvider
                                                        .companyDetails[0],
                                                    customerDetails:
                                                        customerDetailsProvider
                                                            .leadDetails!,
                                                    quotationData:
                                                        customerDetailsProvider
                                                            .quotationListByMaster[0],
                                                  ) ??
                                                  Uint8List(0);
                                            }
                                          }
                                          return Uint8List(0);
                                        },
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Tooltip(
                                        message: item.quotationTypeId == 2
                                            ? 'Share Commercial'
                                            : 'Share Residential',
                                        child: Icon(Icons.share_outlined,
                                            size: 20, color: AppColors.primaryBlue),
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () async {
                                    await GlobalLoader.showLoader(context);
                                    try {
                                      await customerDetailsProvider
                                          .getQuatationListByMasterId(
                                        item.quotationMasterId.toString(),
                                        context,
                                      );
                                      await customerDetailsProvider
                                          .fetchLeadDetails(
                                              widget.customerId, context);
                                      context.read<SettingsBloc>().add(const LoadCompanyDetailsSettingsEvent());

                                      if (settingsProvider
                                              .companyDetails.isNotEmpty &&
                                          customerDetailsProvider.leadDetails != null &&
                                          customerDetailsProvider
                                              .quotationListByMaster.isNotEmpty) {
                                        Uint8List? bytes;
                                        if (item.quotationTypeId == 2) {
                                          bytes = await generateCommercialPDFBytes(
                                            context: context,
                                            companyDetails: settingsProvider
                                                .companyDetails[0],
                                            customerDetails:
                                                customerDetailsProvider
                                                    .leadDetails!,
                                            quotationData:
                                                customerDetailsProvider
                                                    .quotationListByMaster[0],
                                          );
                                        } else {
                                          bytes = await generateResidentialPDFBytes(
                                            context: context,
                                            companyDetails: settingsProvider
                                                .companyDetails[0],
                                            customerDetails:
                                                customerDetailsProvider
                                                    .leadDetails!,
                                            quotationData:
                                                customerDetailsProvider
                                                    .quotationListByMaster[0],
                                          );
                                        }

                                        if (bytes != null && bytes.isNotEmpty) {
                                          final fileName = item.quotationTypeId == 2
                                              ? 'Commercial_${item.quotationMasterId}.pdf'
                                              : 'Residential_${item.quotationMasterId}.pdf';

                                          if (kIsWeb) {
                                            await FileDownloader.saveFile(
                                                bytes, fileName);
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    'Downloaded successfully'),
                                                backgroundColor: AppColors.success,
                                              ),
                                            );
                                          } else if (Platform.isAndroid) {
                                            try {
                                              await FileDownloader.saveFile(
                                                  bytes, fileName);
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                      'Downloaded to Downloads folder'),
                                                  backgroundColor: AppColors.success,
                                                ),
                                              );
                                            } catch (e) {
                                              await Printing.sharePdf(
                                                  bytes: bytes, filename: fileName);
                                            }
                                          } else {
                                            await Printing.sharePdf(
                                                bytes: bytes, filename: fileName);
                                          }
                                        }
                                      }
                                    } catch (e) {
                                      debugPrint('Error downloading PDF: $e');
                                    } finally {
                                      GlobalLoader.stopLoader(context);
                                    }
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Tooltip(
                                      message: 'Download Quotation',
                                      child: Icon(Icons.download,
                                          size: 20, color: AppColors.success),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () async {
                                    await GlobalLoader.showLoader(context);
                                    await customerDetailsProvider
                                        .getQuatationListByMasterId(
                                      item.quotationMasterId.toString(),
                                      context,
                                    );
                                    await customerDetailsProvider
                                        .fetchLeadDetails(
                                            widget.customerId, context);
                                    context.read<SettingsBloc>().add(const LoadCompanyDetailsSettingsEvent());

                                    if (settingsProvider
                                            .companyDetails.isNotEmpty &&
                                        customerDetailsProvider.leadDetails != null &&
                                        customerDetailsProvider
                                            .quotationListByMaster.isNotEmpty) {
                                      if (item.quotationTypeId == 2) {
                                        printCommercialPDFs(
                                            context: context,
                                            companyDetails: settingsProvider
                                                .companyDetails[0],
                                            customerDetails:
                                                customerDetailsProvider
                                                    .leadDetails!,
                                            quotationData:
                                                customerDetailsProvider
                                                    .quotationListByMaster[0]);
                                      } else {
                                        printResidentialPDFs(
                                            context: context,
                                            companyDetails: settingsProvider
                                                .companyDetails[0],
                                            customerDetails:
                                                customerDetailsProvider
                                                    .leadDetails!,
                                            quotationData:
                                                customerDetailsProvider
                                                    .quotationListByMaster[0]);
                                      }
                                    }
                                    GlobalLoader.stopLoader(context);
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Tooltip(
                                      message: item.quotationTypeId == 2
                                          ? 'Print Commercial'
                                          : 'Print Residential',
                                      child: Icon(Icons.print_outlined,
                                          size: 20, color: AppColors.primaryBlue),
                                    ),
                                  ),
                                ),
                              ],
                              // Delete button — only shown when user has delete permission
                              if (context.read<PermissionBloc>().state.menuIsDeleteMap[16] == 1) ...[
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    showConfirmationDialog(
                                      context: context,
                                      title: 'Delete Quotation',
                                      content:
                                          'Are you sure you want to delete this quotation?',
                                      isLoading:
                                          customerDetailsProvider.isDeleteLoading,
                                      onCancel: () {
                                        Navigator.pop(context);
                                      },
                                      onConfirm: () async {
                                        await customerDetailsProvider.deleteQuotation(
                                          item.quotationMasterId.toString(),
                                          widget.customerId.toString(),
                                          context,
                                        );
                                        if (context.mounted) Navigator.pop(context);
                                      },
                                      confirmButtonText: 'Delete',
                                      confirmButtonColor: AppColors.error,
                                    );
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Tooltip(
                                      message: 'Delete Quotation',
                                      child: Icon(Icons.delete_outline,
                                          size: 20, color: AppColors.error),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (item.description.trim().isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              item.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: AppColors.navy,
                                height: 1.4,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          const Divider(height: 1, color: AppColors.surfaceLight),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                '₹ ${item.totalAmount}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('•',
                                  style: TextStyle(
                                      fontSize: 14, color: AppColors.greyMid)),
                              const SizedBox(width: 8),
                              CircleAvatar(
                                radius: 9,
                                backgroundImage:
                                    const AssetImage('assets/images/user-circle1.png'),
                                backgroundColor: AppColors.transparent,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  item.createdByName,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.navy,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                item.entryDate.toString().toTimeAgo(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.greyMid,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    ],
  ),
);
  }
}
