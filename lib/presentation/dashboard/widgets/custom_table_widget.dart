import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/constants/route_names.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/table_cell.dart';

class CustomTableWidget extends StatelessWidget {
  const CustomTableWidget({
    super.key,
    this.searchCustomer = const [],
  });
  final List<dynamic> searchCustomer;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 700;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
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
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: isDesktop ? _buildDesktopHeader() : _buildMobileHeader(),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: searchCustomer.length,
                itemBuilder: (context, index) {
                  var lead = searchCustomer[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: index % 2 == 0
                          ? AppColors.surfaceLight
                          : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: isDesktop
                        ? _buildDesktopRow(context, index, lead)
                        : _buildMobileRow(context, index, lead),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopHeader() {
    return const Row(
      children: [
        TableWidget(flex: 1, title: 'Sl no.', color: AppColors.navy),
        TableWidget(flex: 2, title: 'Customer Name', color: AppColors.navy),
        TableWidget(flex: 2, title: 'Status', color: AppColors.navy),
        TableWidget(flex: 2, title: 'Added Date', color: AppColors.navy),
        TableWidget(flex: 2, title: 'Action', color: AppColors.navy),
      ],
    );
  }

  Widget _buildMobileHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Customer Details',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),
          Text(
            'Action',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopRow(BuildContext context, int index, dynamic lead) {
    return Row(
      children: [
        TableWidget(
          flex: 1,
          data: Text('${index + 1}'),
        ),
        TableWidget(
          flex: 2,
          data: Text(
            lead.customerName.length > 20
                ? '${lead.customerName.substring(0, 20)}...'
                : lead.customerName,
          ),
        ),
        TableWidget(
          flex: 2,
          data: Text(lead.statusName),
        ),
        TableWidget(flex: 2, title: lead.entryDate),
        TableWidget(
          flex: 2,
          data: _buildActionButton(context, lead),
        ),
      ],
    );
  }

  Widget _buildMobileRow(BuildContext context, int index, dynamic lead) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lead.customerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                Text(
                  lead.statusName,
                  style: const TextStyle(
                    color: AppColors.slate,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  lead.entryDate,
                  style: const TextStyle(
                    color: AppColors.slate,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: _buildActionButton(context, lead),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, dynamic lead) {
    return ActionChip(
      onPressed: () {
        context.push(
            '${RouteNames.customerDetails}${lead.customerId.toString()}/${'true'}');
      },
      side: BorderSide(
        color: AppColors.primaryBlue,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      label: Text(
        AppStyles.isWebScreen(context) ? 'View Details' : 'View',
        style: AppStyles.getBodyTextStyle(
            fontSize: 12, fontColor: AppColors.primaryBlue),
      ),
    );
  }
}

class CustomTable extends StatelessWidget {
  CustomTable(
      {super.key,
      required this.titles,
      required this.tableData,
      this.tabWidth,
      required this.child});
  final List<String> titles;
  final List tableData;
  List<int>? tabWidth;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    tabWidth ??= List.generate(titles.length, (i) => 1);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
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
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                    children: titles
                        .asMap()
                        .entries
                        .map(
                          (e) => TableWidget(
                              flex: tabWidth![e.key],
                              title: e.value,
                              color: AppColors.navy),
                        )
                        .toList()),
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tableData.length,
                itemBuilder: (context, index) {
                  var item = tableData[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: index % 2 == 0
                          ? AppColors.surfaceLight
                          : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: item.map<Widget>((e) => TableWidget(
                            flex: tabWidth![index],
                            data: child,
                          )).toList(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
