import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_check_in_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_details_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/leads_event.dart';
import 'package:xeno_crm_flutter/application/shell/sidebar_provider.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/follow_up_history_widget.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_check_in_helper.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_form_controllers.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/visit_history_widget.dart';
import 'package:xeno_crm_flutter/presentation/shell/widgets/placeholder_page.dart';

class LeadDetailsPagePhone extends ConsumerStatefulWidget {
  final String customerId;
  final VoidCallback onFollowUpPressed;
  final VoidCallback onEditPressed;

  const LeadDetailsPagePhone({
    super.key,
    required this.customerId,
    required this.onFollowUpPressed,
    required this.onEditPressed,
  });

  @override
  LeadDetailsPagePhoneState createState() => LeadDetailsPagePhoneState();
}

class LeadDetailsPagePhoneState extends ConsumerState<LeadDetailsPagePhone> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final leadDetailsBloc = context.read<LeadDetailsBloc>();
      leadDetailsBloc.add(FetchLeadDetailsEvent(widget.customerId));
      leadDetailsBloc.add(FetchFollowUpHistoryEvent(widget.customerId));

      final checkInBloc = context.read<LeadCheckInBloc>();
      checkInBloc.add(
          InitLeadCheckInStatusEvent(int.tryParse(widget.customerId) ?? 0));
      checkInBloc.add(FetchLeadCheckInReportsEvent(
        userId: sl<StorageService>().userId,
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    final permissionState = context.watch<PermissionBloc>().state;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<LeadDetailsBloc, LeadDetailsState>(
          builder: (context, leadDetailsState) {
            if (leadDetailsState.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final leadDetails = leadDetailsState.leadDetails;
            if (leadDetails == null) {
              return const Center(child: Text(''));
            }

            return Container(
              width: AppStyles.isWebScreen(context)
                  ? MediaQuery.of(context).size.width / 3
                  : MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              color: AppColors.surfaceLight,
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lead Details',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 2),
                          ],
                        ),
                        const SizedBox(width: 8),
                        BlocBuilder<LeadCheckInBloc, LeadCheckInState>(
                          builder: (context, checkInState) {
                            final isCheckedIn = checkInState.isCheckedIn;

                            return Row(
                              children: [
                                if (!isCheckedIn)
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      performLeadCheckIn(
                                        context: context,
                                        customerId:
                                            int.tryParse(widget.customerId) ??
                                                0,
                                        isCheckIn: true,
                                        leadName: leadDetails.customerName,
                                      );
                                    },
                                    icon:
                                        const Icon(Icons.location_on, size: 16),
                                    label: const Text('Check In'),
                                    style: ElevatedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                      backgroundColor: AppColors.success,
                                      foregroundColor: AppColors.surfaceLight,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      minimumSize: const Size(0, 36),
                                    ),
                                  ),
                                if (isCheckedIn)
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      performLeadCheckIn(
                                        context: context,
                                        customerId:
                                            int.tryParse(widget.customerId) ??
                                                0,
                                        isCheckIn: false,
                                        leadName: leadDetails.customerName,
                                      );
                                    },
                                    icon: const Icon(Icons.location_off,
                                        size: 16),
                                    label: const Text('Check Out'),
                                    style: ElevatedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                      backgroundColor: AppColors.error,
                                      foregroundColor: AppColors.surfaceLight,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      minimumSize: const Size(0, 36),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        const Spacer(),
                        if (permissionState.menuIsEditMap[3] == 1)
                          IconButton(
                            icon: const Icon(Icons.edit_outlined,
                                size: 22, color: AppColors.navy),
                            tooltip: 'Edit',
                            onPressed: () {
                              context
                                  .read<LeadDetailsBloc>()
                                  .add(FetchLeadDetailsEvent(widget.customerId));
                              final form = ref.read(leadFormProvider);
                              form.enquirySourceController.text =
                                  leadDetails.enquirySourceName.toString();
                              form.selectedEnquirySourceId =
                                  leadDetails.enquirySourceId;
                              widget.onEditPressed();
                            },
                          ),
                        if (permissionState.menuIsDeleteMap[3] == 1)
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                size: 22, color: AppColors.error),
                            tooltip: 'Delete',
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext dialogContext) {
                                  return AlertDialog(
                                    title: const Text('Confirm Delete'),
                                    content: const Text(
                                        'Are you sure you want to delete this lead?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          context.read<LeadsBloc>().add(
                                              DeleteLeadEvent(
                                                  widget.customerId));
                                          Navigator.pop(dialogContext);
                                          Navigator.pop(context);
                                        },
                                        child: const Text(
                                          'Delete',
                                          style: TextStyle(color: AppColors.error),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: () {
                            ref
                                .read(sidebarProvider.notifier)
                                .replaceWidget(
                                    false, widget.customerId.toString());
                          },
                          style: ElevatedButton.styleFrom(
                            foregroundColor: AppColors.primaryBlue,
                            backgroundColor: AppColors.surfaceLight,
                            side: BorderSide(color: AppColors.primaryBlue),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 0.0),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.person,
                                color: AppColors.primaryBlue,
                              ),
                              if (AppStyles.isWebScreen(context))
                                const Text(
                                  'View Details',
                                  style: TextStyle(fontSize: 16),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: widget.onFollowUpPressed,
                          style: ElevatedButton.styleFrom(
                            foregroundColor: AppColors.primaryBlue,
                            backgroundColor: AppColors.surfaceLight,
                            side: BorderSide(color: AppColors.primaryBlue),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 0.0),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.add,
                                color: AppColors.primaryBlue,
                              ),
                              if (AppStyles.isWebScreen(context))
                                const Text(
                                  'Follow-Up',
                                  style: TextStyle(fontSize: 16),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 5),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 30,
                          backgroundColor: AppColors.navy,
                          child: Icon(Icons.person_rounded,
                              size: 40, color: AppColors.silver),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      leadDetails.customerName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.email,
                                    size: 20,
                                    color: AppColors.greyMid,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      leadDetails.email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.greyMid),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.phone,
                                    size: 20,
                                    color: AppColors.greyMid,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    leadDetails.contactNumber.toString(),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.greyMid),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Text(
                          'Status : ',
                          style: TextStyle(
                              fontWeight: FontWeight.w500, color: AppColors.greyMid),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: leadDetails.statusName.isNotEmpty
                              ? const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2)
                              : const EdgeInsets.all(0),
                          decoration: BoxDecoration(
                            color: parseColor(leadDetails.colorCode)
                                .withValues(alpha: 0.1)
                                .withAlpha(30),
                            borderRadius: BorderRadius.circular(4),
                            border:
                                Border.all(color: AppColors.slate, width: 0.1),
                          ),
                          child: Text(
                            leadDetails.statusName,
                            style: TextStyle(
                              color: parseColor(leadDetails.colorCode),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DefaultTabController(
                      length: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TabBar(
                            labelColor: AppColors.primaryBlue,
                            unselectedLabelColor: AppColors.slate,
                            indicatorColor: AppColors.primaryBlue,
                            tabAlignment: TabAlignment.start,
                            isScrollable: true,
                            dividerColor: AppColors.surfaceLight,
                            labelStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                            unselectedLabelStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                            tabs: const [
                              Tab(text: 'Personal details'),
                              Tab(text: 'Follow-Up history'),
                              Tab(text: 'Visits history'),
                              Tab(text: 'Expense'),
                            ],
                          ),
                          SizedBox(
                            height: MediaQuery.of(context).size.height / 1.5,
                            child: TabBarView(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildDetailRow('Address',
                                          leadDetails.address1.toString()),
                                      _buildDetailRow('City',
                                          leadDetails.address2.toString()),
                                      _buildDetailRow('District',
                                          leadDetails.address3.toString()),
                                      _buildDetailRow('State',
                                          leadDetails.address4.toString()),
                                    ],
                                  ),
                                ),
                                Container(
                                    margin: const EdgeInsets.only(top: 15),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 5),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceLight,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: leadDetailsState
                                            .followUpHistory.isNotEmpty
                                        ? ListView.builder(
                                            itemCount: leadDetailsState
                                                .followUpHistory.length,
                                            itemBuilder: (context, index) {
                                              return FollowUpCard(
                                                  entry: leadDetailsState
                                                      .followUpHistory[index]);
                                            },
                                          )
                                        : const Center(
                                            child: Text(
                                            'No Data Found',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w600),
                                          ))),
                                Container(
                                  margin: const EdgeInsets.only(top: 15),
                                  child: BlocBuilder<LeadCheckInBloc,
                                      LeadCheckInState>(
                                    builder: (context, checkInState) {
                                      final cid =
                                          int.tryParse(widget.customerId) ?? 0;
                                      final history = checkInState.reports
                                          .where((r) =>
                                              r.customerId == cid ||
                                              r.leadId == cid)
                                          .toList();
                                      return VisitHistoryWidget(
                                          history: history);
                                    },
                                  ),
                                ),
                                const UnmigratedFeaturePage(title: 'Expense'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 150,
              child: Text(
                '$label : ',
                style: const TextStyle(
                    fontWeight: FontWeight.w500, color: AppColors.greyMid),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color parseColor(String colorCode) {
    try {
      final hexValue = colorCode.replaceAll("Color(", "").replaceAll(")", "");
      return Color(int.parse(hexValue));
    } catch (e) {
      return AppColors.success;
    }
  }
}
