import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/application/leads/lead_details_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/presentation/widgets/home/loading_circle.dart';

class LeadHistoryDialog extends StatefulWidget {
  final String customerId;
  final String customerName;

  const LeadHistoryDialog({
    super.key,
    required this.customerId,
    required this.customerName,
  });

  static void show(BuildContext context,
      {required String customerId, required String customerName}) {
    showDialog(
      context: context,
      barrierColor: AppColors.ink.withValues(alpha: 0.4),
      builder: (context) => LeadHistoryDialog(
        customerId: customerId,
        customerName: customerName,
      ),
    );
  }

  @override
  State<LeadHistoryDialog> createState() => _LeadHistoryDialogState();
}

class _LeadHistoryDialogState extends State<LeadHistoryDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<LeadDetailsBloc>()
          .add(FetchFollowUpHistoryEvent(widget.customerId));
    });
  }

  String _formatEntryDate(String entryDate) {
    if (entryDate.isEmpty) return '';
    try {
      final parts = entryDate.split('-');
      if (parts.length >= 3) {
        final day = parts[0];
        final monthInt = int.tryParse(parts[1]) ?? 1;
        final year = parts[2];
        final time = parts.length > 3 ? parts[3] : '';

        final monthName = DateFormat('MMM').format(DateTime(2026, monthInt, 1));
        return "$day $monthName $year${time.isNotEmpty ? ' • $time' : ''}";
      }
    } catch (_) {}
    return entryDate;
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = AppStyles.isWebScreen(context);
    final width = MediaQuery.sizeOf(context).width;
    final dialogWidth = isWeb ? 580.0 : width * 0.95;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isWeb ? 40.0 : 16.0,
        vertical: 24.0,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
      elevation: 10,
      backgroundColor: AppColors.surfaceLight,
      child: Container(
        width: dialogWidth,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(
                      Icons.history_rounded,
                      color: AppColors.primaryBlue,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Follow-Up History',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textBlack,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.customerName.isNotEmpty
                              ? 'Lead: ${widget.customerName} (ID: ${widget.customerId})'
                              : 'ID: ${widget.customerId}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textGrey3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    color: AppColors.textGrey3,
                    hoverColor: AppColors.surfaceSubtle,
                    splashRadius: 20,
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.surfaceLight),
            Flexible(
              child: BlocBuilder<LeadDetailsBloc, LeadDetailsState>(
                builder: (context, state) {
                  if (state.isHistoryLoading || state.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48.0),
                      child: Center(
                        child: LoadingCircle(),
                      ),
                    );
                  }

                  final history = state.followUpHistory;
                  if (history.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 60.0, horizontal: 24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtle,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.history_toggle_off_rounded,
                              size: 48,
                              color: AppColors.surfaceMuted,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No history records found',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textBlack,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'There are no follow-ups registered for this lead yet.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppColors.textGrey3,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final entry = history[index];
                      final isLast = index == history.length - 1;
                      final statusColor = AppColors.parseColor(entry.colorCode);

                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 16.0),
                              child: Column(
                                children: [
                                  Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceLight,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: statusColor,
                                        width: 3.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: statusColor.withValues(alpha: 0.2),
                                          blurRadius: 4,
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (!isLast)
                                    Expanded(
                                      child: Container(
                                        width: 2,
                                        margin: const EdgeInsets.symmetric(
                                            vertical: 4),
                                        color: AppColors.silver,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 24.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Flexible(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  statusColor.withValues(alpha: 0.08),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              border: Border.all(
                                                color: statusColor
                                                    .withValues(alpha: 0.2),
                                                width: 1,
                                              ),
                                            ),
                                            child: Text(
                                              entry.statusName.toUpperCase(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                                color: statusColor,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            _formatEntryDate(entry.entryDate),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.end,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textGrey3,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 4,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.account_circle_outlined,
                                          size: 14,
                                          color: AppColors.textGrey3
                                              .withValues(alpha: 0.8),
                                        ),
                                        Text(
                                          entry.byUserName,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textBlack,
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 12,
                                          color: AppColors.textGrey3
                                              .withValues(alpha: 0.6),
                                        ),
                                        Icon(
                                          Icons.account_circle_rounded,
                                          size: 14,
                                          color: AppColors.textGrey3
                                              .withValues(alpha: 0.8),
                                        ),
                                        Text(
                                          entry.toUserName,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textBlack,
                                          ),
                                        ),
                                        if (entry.followUp == 1 &&
                                            entry.nextFollowUpDate
                                                .isNotEmpty) ...[
                                          Container(
                                            width: 3,
                                            height: 3,
                                            decoration: const BoxDecoration(
                                              color: AppColors.greyMid,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          Icon(
                                            Icons.event_outlined,
                                            size: 13,
                                            color: AppColors.textGrey3
                                                .withValues(alpha: 0.8),
                                          ),
                                          Text(
                                            'Next: ${entry.nextFollowUpDate}',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textGrey3,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceLight,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border(
                                          left: BorderSide(
                                            color: statusColor,
                                            width: 4,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.format_quote_rounded,
                                            size: 16,
                                            color: statusColor.withValues(alpha: 0.4),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              entry.remark.isNotEmpty
                                                  ? entry.remark
                                                  : 'No remark added.',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                                fontStyle:
                                                    entry.remark.isNotEmpty
                                                        ? FontStyle.italic
                                                        : FontStyle.normal,
                                                color: entry.remark.isNotEmpty
                                                    ? AppColors.textBlack
                                                    : AppColors.textGrey3,
                                                height: 1.4,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
