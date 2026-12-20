import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/invoice_tab_bloc.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/customers/repositories/customer_repository.dart';
import 'package:xeno_crm_flutter/domain/leads/repositories/leads_repository.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';
import 'package:xeno_crm_flutter/presentation/settings/pages/add_invoice_tab.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/pdf/print_invoice_pdf.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/pdf/print_invoice_single_pdf.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/confirmation_dialog_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/custom_outlined_icon_button_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InvoiceTabPage extends StatefulWidget {
  final String customerId;

  const InvoiceTabPage({super.key, required this.customerId});

  @override
  State<InvoiceTabPage> createState() => _StockReturnPageState();
}

class _StockReturnPageState extends State<InvoiceTabPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context
          .read<InvoiceTabBloc>()
          .add(LoadCustomerInvoicesEvent(widget.customerId));
      context
          .read<CustomerDetailsBloc>()
          .add(LoadCustomerQuotationsEvent(widget.customerId));
      context
          .read<CustomerDetailsBloc>()
          .add(LoadCustomerReceiptsEvent(widget.customerId.toString()));
    });
  }

  @override
  Widget build(BuildContext context) {
    final invoiceProvider = context.watch<InvoiceTabBloc>().state;
    final customerDetailsProvider =
        context.watch<CustomerDetailsBloc>().state;
    final settingsProvider = context.watch<PermissionBloc>().state;
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const SizedBox(
              height: 10,
            ),
            AppStyles.isWebScreen(context)
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Updated print button onPressed method in InvoiceTabPage
                      CustomOutlinedSvgButton(
                        onPressed: () async {
                          await GlobalLoader.showLoader(context);

                          // Fetch customer details
                          final leadDetails = await sl<LeadsRepository>()
                              .fetchLeadDetails(widget.customerId);

                          if (context.mounted) {
                            await invoicePDFPrint(
                              context: context,
                              customerDetails: leadDetails,
                              quotationList: customerDetailsProvider
                                  .quotationList, // Pass the invoice list
                              receiptList: customerDetailsProvider
                                  .receiptList, // Pass the receipt list
                            );
                          }

                          if (context.mounted) GlobalLoader.stopLoader(context);
                        },
                        svgPath: 'assets/images/Print.svg',
                        label: 'Invoice Summary',
                        breakpoint: 860,
                        foregroundColor: AppColors.primaryBlue,
                        backgroundColor: AppColors.surfaceLight,
                        borderSide: BorderSide(color: AppColors.primaryBlue),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      if (settingsProvider.menuIsSaveMap[21] == 1)
                        CustomOutlinedSvgButton(
                          onPressed: () async {
                            showDialog(
                              barrierDismissible: false,
                              context: context,
                              builder: (BuildContext context) {
                                return AddInvoiceTab(
                                    editId: '0',
                                    isEdit: false,
                                    customerId: widget.customerId);
                              },
                            );
                          },
                          svgPath: 'assets/images/Plus.svg',
                          label: 'Add Invoice ',
                          breakpoint: 860,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          foregroundColor: AppColors.surfaceLight,
                          backgroundColor: AppColors.primaryBlue,
                          borderSide: BorderSide(color: AppColors.primaryBlue),
                        ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      CustomOutlinedSvgButton(
                        onPressed: () async {
                          await GlobalLoader.showLoader(context);

                          // Fetch customer details
                          final leadDetails = await sl<LeadsRepository>()
                              .fetchLeadDetails(widget.customerId);

                          if (context.mounted) {
                            await invoicePDFPrint(
                              context: context,
                              customerDetails: leadDetails,
                              quotationList: customerDetailsProvider
                                  .quotationList, // Pass the invoice list
                              receiptList: customerDetailsProvider
                                  .receiptList, // Pass the receipt list
                            );
                          }

                          if (context.mounted) GlobalLoader.stopLoader(context);
                        },
                        svgPath: 'assets/images/Print.svg',
                        label: 'Invoice Summary',
                        breakpoint: 150,
                        foregroundColor: AppColors.primaryBlue,
                        backgroundColor: AppColors.surfaceLight,
                        borderSide: BorderSide(color: AppColors.primaryBlue),
                      ),
                    ],
                  ),
            const SizedBox(
              height: 10,
            ),
            Expanded(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: invoiceProvider.invoiceList.length,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final invoice = invoiceProvider.invoiceList[index];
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
                    margin: const EdgeInsets.only(bottom: 16.0),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            invoice.invoiceNumber,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "Rs ${invoice.totalAmount}",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.slate),
                                ),
                              ),
                              const SizedBox(
                                width: 20,
                              ),
                              CustomOutlinedSvgButton(
                                onPressed: () async {
                                  await GlobalLoader.showLoader(context);

                                  // Fetch customer details
                                  final leadDetails =
                                      await sl<LeadsRepository>()
                                          .fetchLeadDetails(widget.customerId);

                                  // Get the current invoice from the list
                                  final currentInvoice =
                                      invoiceProvider.invoiceList[index];

                                  // If the current invoice doesn't have items, fetch them
                                  if (currentInvoice.invoiceItems.isEmpty) {
                                    final details = await sl<CustomerRepository>()
                                        .getInvoiceDetails(
                                            currentInvoice.invoiceMasterId);
                                    if (details.isNotEmpty && context.mounted) {
                                      final updatedInvoice = details.first;
                                      await invoiceSinglePDFPrint(
                                        context: context,
                                        customerDetails: leadDetails,
                                        invoiceDetails: updatedInvoice,
                                      );
                                    }
                                  } else if (context.mounted) {
                                    // Use the existing invoice data
                                    await invoiceSinglePDFPrint(
                                      context: context,
                                      customerDetails: leadDetails,
                                      invoiceDetails: currentInvoice,
                                    );
                                  }

                                  if (context.mounted) {
                                    GlobalLoader.stopLoader(context);
                                  }
                                },
                                svgPath: 'assets/images/Print.svg',
                                label: 'Print',
                                breakpoint: 860,
                                foregroundColor: AppColors.primaryBlue,
                                backgroundColor: AppColors.surfaceLight,
                                borderSide:
                                    BorderSide(color: AppColors.primaryBlue),
                              ),
                              if (settingsProvider.menuIsEditMap[21] == 1)
                                IconButton(
                                  onPressed: () async {
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (BuildContext context) {
                                        return AddInvoiceTab(
                                            isEdit: true,
                                            editId: invoice.invoiceMasterId,
                                            customerId: widget.customerId);
                                      },
                                    );
                                  },
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                              if (settingsProvider.menuIsDeleteMap[21] == 1)
                                IconButton(
                                    onPressed: () {
                                      showConfirmationDialog(
                                        context: context,
                                        title: 'Confirm Deletion',
                                        content:
                                            'Are you sure you want to delete this Invoice?',
                                        onCancel: () {
                                          Navigator.of(context).pop();
                                        },
                                        onConfirm: () {
                                          context.read<InvoiceTabBloc>().add(
                                              DeleteInvoiceTabEvent(
                                                  invoice.invoiceMasterId,
                                                  widget.customerId));
                                          Navigator.of(context).pop();
                                        },
                                        confirmButtonText: 'Delete',
                                        confirmButtonColor: AppColors.error,
                                      );
                                    },
                                    icon: Icon(
                                      Icons.delete,
                                      color: AppColors.textRed,
                                    )),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: AppStyles.isWebScreen(context)
          ? null
          : CustomOutlinedSvgButton(
              onPressed: () async {
                showDialog(
                  barrierDismissible: false,
                  context: context,
                  builder: (BuildContext context) {
                    return AddInvoiceTab(
                        editId: '0',
                        isEdit: false,
                        customerId: widget.customerId);
                  },
                );
              },
              breakpoint: 150,
              svgPath: 'assets/images/Plus.svg',
              label: 'Add Invoice ',
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              foregroundColor: AppColors.surfaceLight,
              backgroundColor: AppColors.primaryBlue,
              borderSide: BorderSide(color: AppColors.primaryBlue),
            ),
    );
  }
}
