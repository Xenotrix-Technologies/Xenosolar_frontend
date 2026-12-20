import 'package:flutter/material.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/add_periodic_service_mobile.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/periodic_service_details_page_mobile.dart';
import 'package:xeno_crm_flutter/constants/extensions.dart';
// import 'package:xeno_crm_flutter/presentation/customers/widgets/add_periodic_service_mobile.dart';

import '../../../constants/app_colors.dart';
import '../../../constants/app_styles.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';

class PeriodicServicesMobile extends StatefulWidget {
  const PeriodicServicesMobile({super.key, required this.customerId});
  final String customerId;

  @override
  State<PeriodicServicesMobile> createState() => _PeriodicServicesMobileState();
}

class _PeriodicServicesMobileState extends State<PeriodicServicesMobile> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<CustomerDetailsBloc>()
          .add(LoadCustomerAmcEvent(widget.customerId));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.surfaceLight,
        body: BlocBuilder<CustomerDetailsBloc, CustomerDetailsState>(
            builder: (context, customerDetailsProvider) {
          if (customerDetailsProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Periodic Services',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    if (context.read<PermissionBloc>().state.menuIsSaveMap[15] ==
                        1)
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (c) => AddPeriodicServiceMobile(
                                amcId: '0',
                                customerId: widget.customerId,
                                isEdit: false),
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
                child: customerDetailsProvider.amcList.isEmpty
                    ? Center(
                        child: Column(
                          children: [
                            const SizedBox(
                              height: 80,
                            ),
                            Text(
                              'No periodic services found.',
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textBlack),
                            ),
                            const SizedBox(
                              height: 4,
                            ),
                            Text(
                              'Start by creating a new Periodic service.',
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textGrey3),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        separatorBuilder: (_, __) => const Divider(),
                        padding: const EdgeInsets.all(16),
                        itemCount: customerDetailsProvider.amcList.length,
                        itemBuilder: (context, index) {
                          final item = customerDetailsProvider.amcList[index];
                          return InkWell(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(
                                builder: (context) {
                                  return PeriodicServiceDetailsPageMobile(item: item);
                                },
                              ));
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 3,
                                      height: 32,
                                      color: StatusUtils.getStatusMobileColor(
                                              item.amcStatusName)
                                          .withValues(alpha: .4),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.productName,
                                            style: AppStyles.getBoldTextStyle(
                                                fontSize: 12, fontColor: AppColors.greyMid),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            item.serviceName,
                                            style: AppStyles.getBoldTextStyle(fontSize: 14),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 5, horizontal: 7),
                                      decoration: BoxDecoration(
                                        color: StatusUtils.getStatusMobileColor(
                                                item.amcStatusName)
                                            .withValues(alpha: .1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        item.amcStatusName,
                                        style: AppStyles.getBoldTextStyle(
                                          fontSize: 12,
                                          fontColor: StatusUtils.getStatusMobileColor(
                                              item.amcStatusName),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 15),
                                Text(
                                  item.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppStyles.getRegularTextStyle(
                                    fontSize: 14,
                                    fontColor: AppColors.slate,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Text(
                                      '₹ ${item.amount}',
                                      style: AppStyles.getBodyTextStyle(
                                          fontSize: 14, fontColor: AppColors.ink),
                                    ),
                                    const SizedBox(width: 5),
                                    const Text('•',
                                        style: TextStyle(fontSize: 14, color: AppColors.greyMid)),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      flex: 4,
                                      child: Container(
                                        padding: EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceLight,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Center(
                                          child: Text(
                                            style: AppStyles.getBoldTextStyle(fontSize: 12),
                                            '${item.fromDate.toDayMonthYearFormat()} - ${item.toDate.toDayMonthYearFormat()}',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        }));
  }

  String timeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }
}
