import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/application/customers/customer_details_bloc.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/expense_card.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/presentation/customers/widgets/add_expense.dart';
import 'package:xeno_crm_flutter/application/core/permission_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class ExpenseTabWidget extends StatefulWidget {
  final String customerId;
  const ExpenseTabWidget({super.key, required this.customerId});

  @override
  State<ExpenseTabWidget> createState() => _ExpenseTabWidgetState();
}

class _ExpenseTabWidgetState extends State<ExpenseTabWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<CustomerDetailsBloc>()
          .add(LoadCustomerExpensesEvent(widget.customerId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final customerDetailsProvider =
        context.watch<CustomerDetailsBloc>().state;
    final permState = context.watch<PermissionBloc>().state;

    return Scaffold(
      backgroundColor: AppColors.surfaceSubtle,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Expenses',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                if (permState.menuIsSaveMap[48] == 1)
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AddExpenseWidget(
                          customerId: widget.customerId,
                          expenseId: '0',
                          isEdit: false,
                        ),
                      );
                    },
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
            child: customerDetailsProvider.expenseList.isEmpty
                ? const Center(
                    child: Text(
                      "No expenses found",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.greyMid,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: customerDetailsProvider.expenseList.length,
                    itemBuilder: (context, index) {
                      final expense =
                          customerDetailsProvider.expenseList[index];
                      return ExpenseCard(
                        expense: expense,
                        customerId: widget.customerId,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
