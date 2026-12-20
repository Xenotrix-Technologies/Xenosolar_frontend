import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/domain/customers/repositories/customer_repository.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/leads/lead_details_bloc.dart';
import 'package:xeno_crm_flutter/application/settings/settings_bloc.dart';
import 'package:xeno_crm_flutter/application/core/dropdown_bloc.dart';
import 'package:xeno_crm_flutter/presentation/widgets/customer/label_value_widget.dart';
import 'package:xeno_crm_flutter/presentation/widgets/customer/tile_widget.dart';

import 'package:url_launcher/url_launcher.dart';
import 'package:xeno_crm_flutter/presentation/customers/pages/kseb_print_pdf.dart';
import 'package:xeno_crm_flutter/presentation/customers/pages/vendor_agreement_pdf.dart';
import 'package:xeno_crm_flutter/presentation/customers/pages/vendor_feasibility_pdf.dart';
import 'package:xeno_crm_flutter/infrastructure/core/api_config.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'dart:typed_data';
import 'package:xeno_crm_flutter/infrastructure/core/pdf_action_helper.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';


class DetailsTabMobile extends ConsumerStatefulWidget {
  final String customerId;

  const DetailsTabMobile({
    super.key,
    required this.customerId,
  });

  @override
  ConsumerState<DetailsTabMobile> createState() => _DetailsTabMobileState();
}

class _DetailsTabMobileState extends ConsumerState<DetailsTabMobile> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {});
  }

  @override
  Widget build(BuildContext context) {
    final leadDetailsProvider = context.watch<LeadDetailsBloc>().state;
    final settingsProvider = context.watch<SettingsBloc>().state;
    final dropDownProvider = context.watch<DropDownBloc>().state;
    final customerDetailsProvider =
        context.read<CustomerDetailsBloc>().state;
    final sideProvider = ref.watch(sidebarProvider);

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: leadDetailsProvider.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    // Documents & Actions Section
                    _buildStyledCard(
                      child: TileWidget(
                        title: 'Documents & Actions',
                        iconAssetPath: 'assets/images/icon_bookmark_details.png',
                        initiallyExpanded: false,
                        showDivider: false,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
                          child: Wrap(
                            spacing: 6.0,
                            runSpacing: 6.0,
                            children: [
                              if (context.read<PermissionBloc>().state.menuIsViewMap[61] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'KSEB',
                                  icon: Icons.electric_bolt_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'KSEB PDF',
                                      onGenerate: () async {
                                        return await generateKsebPdfBytes(
                                              customerDetails:
                                                  leadDetailsProvider
                                                      .leadDetails!,
                                              context: context,
                                            ) ??
                                            Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[63] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'Vendor Agreement',
                                  icon: Icons.handshake_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'Vendor Agreement',
                                      onGenerate: () async {
                                        return await generateVendorAgreementPdfBytes(
                                              customerDetails:
                                                  leadDetailsProvider
                                                      .leadDetails!,
                                              context: context,
                                            ) ??
                                            Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[62] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'Vendor Feasibility',
                                  icon: Icons.fact_check_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'Vendor Feasibility',
                                      onGenerate: () async {
                                        return await generateRtsFeasibilityReportPdfBytes(
                                              customerDetails:
                                                  leadDetailsProvider
                                                      .leadDetails!,
                                              context: context,
                                            ) ??
                                            Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[101] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'Annexure 1',
                                  icon: Icons.description_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'Annexure 1',
                                      pdfUrl:
                                          '${ApiConfig.getPdfAnnexure1}${widget.customerId}',
                                      onGenerate: () async {
                                        await GlobalLoader.showLoader(context);
                                        final bytes =
                                            await sl<CustomerRepository>().getAnnexurePdfBytes(
                                                    '${ApiConfig.getPdfAnnexure1}${widget.customerId}');
                                        GlobalLoader.stopLoader(context);
                                        return bytes ?? Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[102] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'Annexure 2',
                                  icon: Icons.description_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'Annexure 2',
                                      pdfUrl:
                                          '${ApiConfig.getPdfAnnexure2}${widget.customerId}',
                                      onGenerate: () async {
                                        await GlobalLoader.showLoader(context);
                                        final bytes =
                                            await sl<CustomerRepository>().getAnnexurePdfBytes(
                                                    '${ApiConfig.getPdfAnnexure2}${widget.customerId}');
                                        GlobalLoader.stopLoader(context);
                                        return bytes ?? Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[103] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'Annexure 3',
                                  icon: Icons.description_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'Annexure 3',
                                      pdfUrl:
                                          '${ApiConfig.getPdfAnnexure3}${widget.customerId}',
                                      onGenerate: () async {
                                        await GlobalLoader.showLoader(context);
                                        final bytes =
                                            await sl<CustomerRepository>().getAnnexurePdfBytes(
                                                    '${ApiConfig.getPdfAnnexure3}${widget.customerId}');
                                        GlobalLoader.stopLoader(context);
                                        return bytes ?? Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[105] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'Net Meter',
                                  icon: Icons.history_edu_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'Net Meter Agreement',
                                      pdfUrl:
                                          '${ApiConfig.getPdfNetMeterAgreement}${widget.customerId}',
                                      onGenerate: () async {
                                        await GlobalLoader.showLoader(context);
                                        final bytes =
                                            await sl<CustomerRepository>().getAnnexurePdfBytes(
                                                    '${ApiConfig.getPdfNetMeterAgreement}${widget.customerId}');
                                        GlobalLoader.stopLoader(context);
                                        return bytes ?? Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[106] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'MNRE Agreement',
                                  icon: Icons.gavel_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'MNRE Agreement',
                                      pdfUrl:
                                          '${ApiConfig.getPdfMnreAgreement}${widget.customerId}',
                                      onGenerate: () async {
                                        await GlobalLoader.showLoader(context);
                                        final bytes =
                                            await sl<CustomerRepository>().getAnnexurePdfBytes(
                                                    '${ApiConfig.getPdfMnreAgreement}${widget.customerId}');
                                        GlobalLoader.stopLoader(context);
                                        return bytes ?? Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[107] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'Loan Agreement',
                                  icon: Icons.account_balance_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'Loan Agreement',
                                      pdfUrl:
                                          '${ApiConfig.getPdfLoanAgreement}${widget.customerId}',
                                      onGenerate: () async {
                                        await GlobalLoader.showLoader(context);
                                        final bytes =
                                            await sl<CustomerRepository>().getAnnexurePdfBytes(
                                                    '${ApiConfig.getPdfLoanAgreement}${widget.customerId}');
                                        GlobalLoader.stopLoader(context);
                                        return bytes ?? Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[108] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'Schedule',
                                  icon: Icons.calendar_month_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'Schedule',
                                      pdfUrl:
                                          '${ApiConfig.getPdfSchedule}${widget.customerId}',
                                      onGenerate: () async {
                                        await GlobalLoader.showLoader(context);
                                        final bytes =
                                            await sl<CustomerRepository>().getAnnexurePdfBytes(
                                                    '${ApiConfig.getPdfSchedule}${widget.customerId}');
                                        GlobalLoader.stopLoader(context);
                                        return bytes ?? Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[109] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'Completion Report',
                                  icon: Icons.assignment_turned_in_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'Completion Report',
                                      pdfUrl:
                                          '${ApiConfig.getPdfCompletionReport}${widget.customerId}',
                                      onGenerate: () async {
                                        await GlobalLoader.showLoader(context);
                                        final bytes =
                                            await sl<CustomerRepository>().getAnnexurePdfBytes(
                                                    '${ApiConfig.getPdfCompletionReport}${widget.customerId}');
                                        GlobalLoader.stopLoader(context);
                                        return bytes ?? Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[110] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'KSEB Net Meter',
                                  icon: Icons.electric_bolt_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'KSEB Net Meter',
                                      pdfUrl:
                                          '${ApiConfig.getPdfKsebNetMeter}${widget.customerId}',
                                      onGenerate: () async {
                                        await GlobalLoader.showLoader(context);
                                        final bytes =
                                            await sl<CustomerRepository>().getAnnexurePdfBytes(
                                                    '${ApiConfig.getPdfKsebNetMeter}${widget.customerId}');
                                        GlobalLoader.stopLoader(context);
                                        return bytes ?? Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[111] == 1)
                                _buildActionBtn(
                                  context,
                                  text: 'Agreement A3s',
                                  icon: Icons.handshake_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'Vendor Agreement A3s',
                                      pdfUrl:
                                          '${ApiConfig.getPdfVendorAgreement}${widget.customerId}',
                                      onGenerate: () async {
                                        await GlobalLoader.showLoader(context);
                                        final bytes =
                                            await sl<CustomerRepository>().getAnnexurePdfBytes(
                                                    '${ApiConfig.getPdfVendorAgreement}${widget.customerId}');
                                        GlobalLoader.stopLoader(context);
                                        return bytes ?? Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                              if (context.read<PermissionBloc>().state.menuIsViewMap[112] == 1 &&
                                  sideProvider.name != 'Lead /')
                                _buildActionBtn(
                                  context,
                                  text: 'Warranty',
                                  icon: Icons.verified_user_outlined,
                                  onTap: () async {
                                    PdfActionHelper.showPdfOptions(
                                      context: context,
                                      title: 'Warranty',
                                      pdfUrl:
                                          '${ApiConfig.getPdfWarranty}${widget.customerId}',
                                      onGenerate: () async {
                                        await GlobalLoader.showLoader(context);
                                        final bytes =
                                            await sl<CustomerRepository>().getAnnexurePdfBytes(
                                                    '${ApiConfig.getPdfWarranty}${widget.customerId}');
                                        GlobalLoader.stopLoader(context);
                                        return bytes ?? Uint8List(0);
                                      },
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStyledCard(
                      child: TileWidget(
                        initiallyExpanded: true,
                        title: 'Basic details',
                        iconAssetPath: 'assets/images/icon_profile_details.png',
                        showDivider: false,
                        children: [
                        LabelValueWidget(
                          label: 'Name',
                          value:
                              leadDetailsProvider.leadDetails!.customerName,
                        ),
                        const SizedBox(height: 8),
                        LabelValueWidget(
                          label: 'Enquiry source',
                          value: dropDownProvider.getEnquirySourceNameById(
                              leadDetailsProvider
                                  .leadDetails!.enquirySourceId,
                              leadDetailsProvider
                                  .leadDetails!.enquirySourceName),
                        ),
                        const SizedBox(height: 8),
                        if (leadDetailsProvider
                            .leadDetails!.referenceName.isNotEmpty)
                          LabelValueWidget(
                            label: 'Sub Source',
                            value: leadDetailsProvider
                                .leadDetails!.referenceName,
                          ),
                        if (leadDetailsProvider
                            .leadDetails!.referenceName.isNotEmpty)
                          const SizedBox(height: 8),
                        LabelValueWidget(
                          label: 'Mobile no',
                          value: leadDetailsProvider
                              .leadDetails!.contactNumber
                              .toString(),
                        ),
                        // const SizedBox(height: 8),
                        // LabelValueWidget(
                        //   label: 'Email id',
                        //   value: leadDetailsProvider.leadDetails!.email,
                        // ),
                        const SizedBox(height: 8),
                        LabelValueWidget(
                          label: 'Enquiry for',
                          value: dropDownProvider.getEnquiryForNameById(
                              leadDetailsProvider.leadDetails!.enquiryForId,
                              leadDetailsProvider
                                  .leadDetails!.enquiryForName),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                    ),

                    // Address
                    _buildStyledCard(
                      child: TileWidget(
                        title: 'Address',
                        iconAssetPath: 'assets/images/icon_location_details.png',
                        showDivider: false,
                        children: [
                        LabelValueWidget(
                          label: 'Address',
                          value: leadDetailsProvider.leadDetails!.address,
                        ),
                        SizedBox(height: 8),
                        InkWell(
                          onTap: () => _openMaps(
                              leadDetailsProvider.leadDetails!.location),
                          child: LabelValueWidget(
                            label: 'Location',
                            labelColor: AppColors.bluebutton,
                            value: leadDetailsProvider.leadDetails!.location,
                          ),
                        ),
                        SizedBox(height: 8),
                        // LabelValueWidget(
                        //   label: 'City',
                        //   value: leadDetailsProvider.leadDetails!.address2 ??
                        //       "",
                        // ),
                        // SizedBox(height: 8),
                        // LabelValueWidget(
                        //   label: 'District',
                        //   value: leadDetailsProvider.leadDetails!.address3 ??
                        //       "",
                        // ),
                        // SizedBox(height: 8),
                        // LabelValueWidget(
                        //   label: 'Pin code',
                        //   value: leadDetailsProvider.leadDetails!.pincode,
                        // ),
                        // SizedBox(height: 8),
                        // LabelValueWidget(
                        //   label: 'State',
                        //   value: leadDetailsProvider.leadDetails!.address4 ??
                        //       "",
                        // ),
                        SizedBox(height: 8),
                      ],
                    ),
                    ),

                    // Invertor and panel details
                    // TileWidget(
                    //   title: 'Inverter and panel details',
                    //   iconAssetPath: 'assets/images/icon_settings_details.png',
                    //   children: [
                    //     LabelValueWidget(
                    //       label: 'Inverter Brand',
                    //       value: leadDetailsProvider
                    //           .leadDetails!.inverterTypeName,
                    //     ),
                    //     SizedBox(height: 8),
                    //     LabelValueWidget(
                    //       label: 'Inverter Capacity',
                    //       value: leadDetailsProvider
                    //           .leadDetails!.inverterCapacity
                    //           .toString(),
                    //     ),
                    //     SizedBox(height: 8),
                    //     LabelValueWidget(
                    //       label: 'Panel Brand',
                    //       value: leadDetailsProvider
                    //           .leadDetails!.panelTypeName
                    //           .toString(),
                    //     ),
                    //     SizedBox(height: 8),

                    //     LabelValueWidget(
                    //       label: 'Panel Capacity',
                    //       value: leadDetailsProvider
                    //           .leadDetails!.panelCapacity
                    //           .toString(),
                    //     ),
                    //     SizedBox(height: 8),
                    //     LabelValueWidget(
                    //       label: 'Panel Phase',
                    //       value: leadDetailsProvider.leadDetails!.phaseName,
                    //     ),
                    //     // SizedBox(height: 8),
                    //     // LabelValueWidget(
                    //     //   label: 'Panel Brand',
                    //     //   value: leadDetailsProvider.leadDetails!.panelBrand,
                    //     // ),
                    //     // SizedBox(height: 8),
                    //     // LabelValueWidget(
                    //     //   label: 'Panel Watts',
                    //     //   value: leadDetailsProvider.leadDetails!.panelWatts,
                    //     // ),
                    //     // SizedBox(height: 8),
                    //     // LabelValueWidget(
                    //     //   label: 'Panel SN',
                    //     //   value: leadDetailsProvider.leadDetails!.panelSn,
                    //     // ),
                    //   ],
                    // ),

                    // Consumer details
                    // TileWidget(
                    //   title: 'Cost details',
                    //   iconAssetPath: 'assets/images/icon_consumer_details.png',
                    //   children: [
                    //     LabelValueWidget(
                    //       label: 'Project Cost',
                    //       value:
                    //           leadDetailsProvider.leadDetails!.projectCost,
                    //     ),
                    //     SizedBox(height: 8),
                    //     LabelValueWidget(
                    //       label: 'Additional Cost',
                    //       value: leadDetailsProvider
                    //           .leadDetails!.additionalCost,
                    //     ),
                    //     SizedBox(height: 8),
                    //     LabelValueWidget(
                    //       label: 'Advance Paid By Customer',
                    //       value:
                    //           leadDetailsProvider.leadDetails!.advanceAmount,
                    //     ),
                    //     SizedBox(height: 8),
                    //     LabelValueWidget(
                    //       label: 'Cost Includes',
                    //       value:
                    //           leadDetailsProvider.leadDetails!.costIncName,
                    //     ),
                    //     SizedBox(height: 8),
                    //     // LabelValueWidget(
                    //     //   label: 'Connection load',
                    //     //   value: leadDetailsProvider
                    //     //       .leadDetails!.connectedLoad
                    //     //       .toString(),
                    //     // ),
                    //     // SizedBox(height: 8),
                    //     // LabelValueWidget(
                    //     //   label: 'Proposed KW',
                    //     //   value: leadDetailsProvider.leadDetails!.proposedKw,
                    //     // ),
                    //     // SizedBox(height: 8),
                    //     // LabelValueWidget(
                    //     //   label: 'Roof type',
                    //     //   value: leadDetailsProvider.leadDetails!.roofType,
                    //     // ),
                    //     // SizedBox(height: 8),
                    //     // LabelValueWidget(
                    //     //   label: 'Application number',
                    //     //   value: leadDetailsProvider
                    //     //       .leadDetails!.applicationNumber,
                    //     // ),
                    //     SizedBox(height: 8),
                    //   ],
                    // ),
                    // TileWidget(
                    //   title: 'Additional Details',
                    //   iconAssetPath: 'assets/images/icon_consumer_details.png',
                    //   children: [
                    //     LabelValueWidget(
                    //       label: 'Consumer Number',
                    //       value: leadDetailsProvider
                    //               .leadDetails!.consumerNumber ??
                    //           "",
                    //     ),
                    //     SizedBox(height: 8),
                    //     LabelValueWidget(
                    //       label: 'Electrical Section',
                    //       value: leadDetailsProvider
                    //               .leadDetails!.electricalSection ??
                    //           "",
                    //     ),
                    //     SizedBox(height: 8),
                    //     LabelValueWidget(
                    //       label: 'Connection Load',
                    //       value: leadDetailsProvider
                    //               .leadDetails!.connectedLoad
                    //               .toString() ??
                    //           "",
                    //     ),
                    //     SizedBox(height: 8),
                    //     LabelValueWidget(
                    //       label: 'REP',
                    //       value: leadDetailsProvider.leadDetails!.rep ?? "",
                    //     ),
                    //     SizedBox(height: 8),
                    //     LabelValueWidget(
                    //       label: 'Lead By',
                    //       value: leadDetailsProvider.leadDetails!.leadBy,
                    //     ),
                    //     SizedBox(height: 8),
                    //     LabelValueWidget(
                    //       label: 'Work type',
                    //       value: leadDetailsProvider
                    //               .leadDetails!.workTypeName ??
                    //           "",
                    //     ),
                    //     SizedBox(height: 8),
                    //     LabelValueWidget(
                    //       label: 'Roof type',
                    //       value: leadDetailsProvider
                    //               .leadDetails!.roofTypeName ??
                    //           "",
                    //     ),
                    //   ],
                    // ),
                    // Invoice details
                    // if (context.read<PermissionBloc>().state.menuIsViewMap[21] == 1)
                    //   TileWidget(
                    //     title: 'Invoice details',
                    //     iconAssetPath:
                    //         'assets/images/icon_bookmark_details.png',
                    //     children: [
                    //       // LabelValueWidget(
                    //       //   label: 'Invoice Number',
                    //       //   value:
                    //       //       leadDetailsProvider.leadDetails!.invoiceNo,
                    //       // ),
                    //       // SizedBox(height: 8),
                    //       // LabelValueWidget(
                    //       //   label: 'Invoice Amount',
                    //       //   value: leadDetailsProvider
                    //       //       .leadDetails!.invoiceAmount
                    //       //       .toString(),
                    //       // ),
                    //       // SizedBox(height: 8),
                    //       // LabelValueWidget(
                    //       //   label: 'Invoice Date',
                    //       //   value: leadDetailsProvider
                    //       //       .leadDetails!.invoiceDate
                    //       //       .toFormattedDate(),
                    //       // ),
                    //       SizedBox(height: 8),
                    //     ],
                    //   ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStyledCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: child,
      ),
    );
  }

  Future<void> _openMaps(String location) async {
    print('DEBUG: _openMaps called with: "$location"');

    if (location.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No location available')),
      );
      return;
    }

    String cleanLocation = location.trim();

    // Check if location is already a URL
    if (cleanLocation.startsWith('http://') ||
        cleanLocation.startsWith('https://')) {
      print('DEBUG: Location is already a URL');
      try {
        await launchUrl(Uri.parse(cleanLocation),
            mode: LaunchMode.externalApplication);
        return;
      } catch (e) {
        print('DEBUG: Error launching existing URL: $e');
        // If the existing URL fails, try to extract coordinates
        RegExp coordRegex = RegExp(r'q=(-?\d+\.?\d*),(-?\d+\.?\d*)');
        Match? match = coordRegex.firstMatch(cleanLocation);
        if (match != null) {
          String coords = '${match.group(1)},${match.group(2)}';
          String newUrl = 'https://www.google.com/maps/search/$coords';
          print('DEBUG: Trying extracted coordinates URL: $newUrl');
          await launchUrl(Uri.parse(newUrl),
              mode: LaunchMode.externalApplication);
          return;
        }
      }
    }

    // Check if location contains coordinates
    bool isCoordinates =
        RegExp(r'^-?\d+\.?\d*\s*,\s*-?\d+\.?\d*$').hasMatch(cleanLocation);
    print('DEBUG: Is coordinates: $isCoordinates');

    String webUrl;

    if (isCoordinates) {
      webUrl = 'https://www.google.com/maps/search/$cleanLocation';
    } else {
      final encodedLocation = Uri.encodeComponent(cleanLocation);
      webUrl = 'https://www.google.com/maps/search/$encodedLocation';
    }

    print('DEBUG: Final URL: $webUrl');

    try {
      await launchUrl(Uri.parse(webUrl), mode: LaunchMode.externalApplication);
    } catch (e) {
      print('DEBUG: Error launching URL: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open maps: $e')),
      );
    }
  }

  Widget _buildActionBtn(
    BuildContext context, {
    required String text,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.grey300,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: AppColors.bluebutton,
            ),
            const SizedBox(width: 4),
            Text(
              text,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
