import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/leads/lead_details_bloc.dart';

class FollowUpTabWidget extends StatelessWidget {
  const FollowUpTabWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LeadDetailsBloc, LeadDetailsState>(
      builder: (context, provider) {
        if (provider.isHistoryLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.followUpHistory.isEmpty) {
          return const Center(child: Text("No follow-up history found"));
        }

        return Container(
          margin: const EdgeInsets.only(top: 10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Determine card width based on screen width for responsive grid
              double cardWidth = constraints.maxWidth;
              if (constraints.maxWidth > 1200) {
                cardWidth = (constraints.maxWidth - 64) / 3; // 3 columns
              } else if (constraints.maxWidth > 800) {
                cardWidth = (constraints.maxWidth - 48) / 2; // 2 columns
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: provider.followUpHistory.map((history) {
                    return SizedBox(
                      width: cardWidth,
                      child: Container(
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
                          border: Border.all(color: AppColors.silver),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Row: Date & Status
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryBlue.withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.history, size: 16, color: AppColors.primaryBlue),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      _formatDate(history.entryDate),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightGreen,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    history.statusName ?? 'Follow up',
                                    style: TextStyle(
                                      color: AppColors.statusGreen,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(color: AppColors.silver, height: 1),
                            ),
                            // Middle Row: Assignment & Next Follow up
                            Wrap(
                              spacing: 24,
                              runSpacing: 16,
                              children: [
                                _buildInfoColumn('Assigned To', _buildUserCell(history.toUserName)),
                                _buildInfoColumn('Assigned By', _buildUserCell(history.byUserName)),
                                _buildInfoColumn(
                                  'Next Follow-up',
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.event, size: 16, color: AppColors.slate),
                                      const SizedBox(width: 6),
                                      Text(
                                        _formatDate(history.nextFollowUpDate ?? ''),
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (history.remark.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceLight,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: AppColors.silver),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Remarks',
                                      style: TextStyle(fontSize: 11, color: AppColors.greyMid, fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      history.remark,
                                      style: const TextStyle(fontSize: 13, color: AppColors.ink, height: 1.4),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildInfoColumn(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.greyMid,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _buildUserCell(String? userName) {
    if (userName == null || userName.isEmpty || userName == 'null') {
      return const Text("-", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 4,
          backgroundColor: getAvatarColor(userName),
          child: Text(
            userName[0].toUpperCase(),
            style: const TextStyle(fontSize: 10, color: AppColors.surfaceLight, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          userName,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.ink),
        ),
      ],
    );
  }

  String _formatDate(String dateStr) {
    try {
      // Clean the input (handles "00:00:00.000" case)
      String cleaned = dateStr
          .replaceFirst(RegExp(r'00:00:00\.000\s*'), '')
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ');

      final dateTime = DateTime.parse(cleaned);

      // 12-hour format with AM/PM
      return DateFormat('dd MMM yyyy hh:mm:ss a').format(dateTime);
    } catch (e) {
      return dateStr; // fallback
    }
  }
}
