import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/application/leads/lead_check_in_bloc.dart';
import 'package:xeno_crm_flutter/application/leads/lead_details_bloc.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/search_leads_model.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/add_follow_up_dialog.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/lead_form_controllers.dart';
import 'package:xeno_crm_flutter/presentation/leads/widgets/visit_history_widget.dart';
import 'package:xeno_crm_flutter/constants/extensions.dart';

class ActivityTabPage extends ConsumerStatefulWidget {
  final SearchLeadModel? lead;
  final int customerId;

  const ActivityTabPage({
    super.key,
    required this.lead,
    required this.customerId,
  });

  @override
  ConsumerState<ActivityTabPage> createState() => _ActivityTabPageState();
}

class _PlayingAudioState {
  AudioPlayer? player;
  bool isPlaying;
  Duration position;
  Duration duration;
  bool audioError;
  String? url;
  int? audioParentIndex; // index in followUpHistory where this audio belongs

  _PlayingAudioState({
    required this.player,
    required this.isPlaying,
    required this.position,
    required this.duration,
    required this.audioError,
    this.url,
    this.audioParentIndex,
  });
}

class _ActivityTabPageState extends ConsumerState<ActivityTabPage> {
  _PlayingAudioState? _playingState;

  void _initAudioPlayer(String url, int audioIndex) {
    // Safely dispose any previous player
    if (_playingState?.player != null) {
      _playingState?.player?.stop();
      _playingState?.player?.dispose();
      _playingState?.player = null;
    }

    final player = AudioPlayer();
    _playingState = _PlayingAudioState(
      player: player,
      isPlaying: false,
      position: Duration.zero,
      duration: Duration.zero,
      audioError: false,
      url: url,
      audioParentIndex: audioIndex,
    );

    // Listen to audio player events
    // Handle potential null reference exceptions in callbacks by early return
    player.onPlayerComplete.listen((event) {
      if (!mounted) return;
      if (_playingState?.audioParentIndex == audioIndex) {
        setState(() {
          _playingState?.isPlaying = false;
          _playingState?.position = Duration.zero;
        });
      }
    });
    player.onPositionChanged.listen((pos) {
      if (!mounted) return;
      if (_playingState?.audioParentIndex == audioIndex) {
        setState(() {
          _playingState?.position = pos;
        });
      }
    });
    player.onDurationChanged.listen((dur) {
      if (!mounted) return;
      if (_playingState?.audioParentIndex == audioIndex) {
        setState(() {
          _playingState?.duration = dur;
        });
      }
    });
    player.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      if (_playingState?.audioParentIndex == audioIndex &&
          state == PlayerState.stopped &&
          _playingState?.isPlaying == true) {
        setState(() {
          _playingState?.isPlaying = false;
        });
      }
    });
  }

  Future<void> _togglePlay(
      {required String url, required int audioIndex}) async {
    // If a different audio is being played, stop and reinit
    if (_playingState == null ||
        _playingState!.audioParentIndex != audioIndex ||
        _playingState!.url != url) {
      _initAudioPlayer(url, audioIndex);
    }

    final player = _playingState!.player;
    if (player == null) return;
    if (_playingState!.isPlaying) {
      await player.pause();
      if (mounted) {
        setState(() {
          _playingState!.isPlaying = false;
        });
      }
    } else {
      try {
        if (_playingState!.position > Duration.zero) {
          await player.resume();
        } else {
          await player.stop();
          await player.play(UrlSource(url));
        }
        if (mounted) {
          setState(() {
            _playingState!.isPlaying = true;
            _playingState!.audioError = false;
          });
        }
      } catch (e) {
        // ignore: avoid_print
        print('Audio play error: $e');
        if (mounted) {
          setState(() {
            _playingState!.isPlaying = false;
            _playingState!.audioError = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Failed to play audio."),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<LeadDetailsBloc>()
          .add(FetchFollowUpHistoryEvent(widget.customerId.toString()));

      context
          .read<LeadCheckInBloc>()
          .add(FetchLeadCheckInReportsEvent(userId: widget.customerId.toString()));
    });
    super.initState();
  }

  @override
  void dispose() {
    if (_playingState?.player != null) {
      _playingState?.player?.stop();
      _playingState?.player?.dispose();
      _playingState?.player = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leadDetailsProvider = context.watch<LeadDetailsBloc>().state;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
          backgroundColor: AppColors.whiteColor,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Activity',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        final form = ref.read(leadFormProvider);
                        form.statusController.clear();
                        form.assignToFollowUpController.clear();
                        form.messageController.clear();
                        form.nextFollowUpDateController.clear();
                        form.selectedStatusId =
                            int.parse(widget.lead?.statusId.toString() ?? "0");
                        form.selectedUserId =
                            int.parse(widget.lead?.toUserId.toString() ?? "0");
                        form.customerId = widget.customerId;
                        form.statusController.text =
                            widget.lead?.statusName ?? "";
                        form.branchController.text =
                            widget.lead?.branchName ?? "";
                        form.selectedBranchId = widget.lead?.branchId ?? 0;
                        form.assignToFollowUpController.text =
                            widget.lead?.toUserName ?? "";
                        form.departmentController.text =
                            widget.lead?.departmentName ?? "";
                        form.selectedDepartmentId =
                            int.parse(widget.lead?.departmentId ?? "0");
                        form.nextFollowUpDateController.text =
                            (widget.lead?.nextFollowUpDate ?? '').isNotEmpty
                                ? DateFormat('dd MMM yyyy').format(
                                    DateTime.tryParse(widget.lead!.nextFollowUpDate) ??
                                        DateTime(2000, 1, 1))
                                : '';
                        form.messageController.clear();
                        Navigator.push(context, MaterialPageRoute(
                          builder: (context) {
                            return AddFollowupDialog(
                              customerName: widget.lead?.customerName ?? '',
                              statusId: widget.lead?.statusId.toString() ?? '0',
                              amount: widget.lead?.amount,
                            );
                          },
                        ));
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
              Container(
                color: AppColors.whiteColor,
                child: TabBar(
                  dividerHeight: 0,
                  indicatorColor: AppColors.primaryBlue,
                  labelColor: AppColors.primaryBlue,
                  unselectedLabelColor: AppColors.textGrey3,
                  labelStyle: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  indicatorSize: TabBarIndicatorSize.label,
                  tabs: const [
                    Tab(text: "ACTIVITY"),
                    Tab(text: "VISITS"),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildActivityFlow(leadDetailsProvider),
                    _buildVisitFlow(),
                  ],
                ),
              ),
            ],
          )),
    );
  }

  Widget _buildActivityFlow(LeadDetailsState leadDetailsProvider) {
    if (leadDetailsProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (leadDetailsProvider.followUpHistory!.isEmpty) {
      return Center(
        child: Column(
          children: [
            const SizedBox(height: 80),
            Text(
              'No activity',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textBlack),
            ),
            const SizedBox(height: 4),
            Text(
              'Start by creating a new follow-up.',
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
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemCount: leadDetailsProvider.followUpHistory!.length,
      itemBuilder: (context, index) {
        final lead = leadDetailsProvider.followUpHistory![index];

        return Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: AppColors.surfaceSubtle, width: 1.0),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: AppColors.grey)),
                              height: 32,
                              width: 32,
                              child: Center(
                                child: Image.asset(
                                  'assets/images/lead_icon_4.png',
                                  height: 16,
                                  width: 16,
                                  color: AppColors.parseColor(lead.colorCode),
                                ),
                              )),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text(
                                  lead.statusName,
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textBlack),
                                ),
                                const SizedBox(height: 2),
                                RichText(
                                  text: TextSpan(
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textGrey3,
                                    ),
                                    children: [
                                      const TextSpan(text: 'by '),
                                      TextSpan(
                                        text: lead.byUserName,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textGrey3,
                                        ),
                                      ),
                                      const TextSpan(text: ' to '),
                                      TextSpan(
                                        text: lead.toUserName,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textGrey3,
                                        ),
                                      ),
                                      TextSpan(
                                        text: ' • ${lead.entryDate.toDate()}',
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (lead.remark.isNotEmpty)
                                  Text(
                                    lead.remark,
                                    softWrap: true,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textBlack,
                                    ),
                                  ),
                                if (lead.remark.isNotEmpty)
                                  const SizedBox(height: 8),
                                RichText(
                                  text: TextSpan(
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textGrey3,
                                    ),
                                    children: [
                                      const TextSpan(text: 'Next Follow-up, '),
                                      TextSpan(
                                        text:
                                            lead.nextFollowUpDate.toWeekdayDate(),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textGrey3,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (lead.audios.isNotEmpty) ...[
                        const Text("Audio",
                            style: TextStyle(color: AppColors.greyMid)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            InkWell(
                              onTap: () async {
                                final url = lead.audios.first.filePath ?? '';
                                if (url.isEmpty) return;
                                await _togglePlay(
                                  url: url,
                                  audioIndex: index,
                                );
                              },
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceLight,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Icon((_playingState != null &&
                                        _playingState!.audioParentIndex ==
                                            index &&
                                        _playingState!.isPlaying)
                                    ? Icons.pause
                                    : Icons.play_arrow),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SliderTheme(
                                data: const SliderThemeData(trackHeight: 2),
                                child: Slider(
                                  min: 0,
                                  max: (_playingState != null &&
                                          _playingState!.audioParentIndex ==
                                              index
                                      ? _playingState!.duration.inMilliseconds
                                          .toDouble()
                                          .clamp(0.0, double.infinity)
                                      : 1.0),
                                  value: (_playingState != null &&
                                          _playingState!.audioParentIndex ==
                                              index
                                      ? _playingState!.position.inMilliseconds
                                          .clamp(
                                              0,
                                              _playingState!
                                                  .duration.inMilliseconds)
                                          .toDouble()
                                      : 0.0),
                                  onChanged: (_playingState != null &&
                                          _playingState!.audioParentIndex ==
                                              index)
                                      ? (v) async {
                                          final pos =
                                              Duration(milliseconds: v.toInt());
                                          await _playingState!.player
                                              ?.seek(pos);
                                        }
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                                (_playingState != null &&
                                        _playingState!.audioParentIndex ==
                                            index)
                                    ? '${_format(_playingState!.position)} / ${_format(_playingState!.duration)}'
                                    : '${_format(Duration.zero)} / ${_format(Duration.zero)}',
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.greyMid)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
  }

  Widget _buildVisitFlow() {
    return BlocBuilder<LeadCheckInBloc, LeadCheckInState>(
      builder: (context, provider) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final history = provider.reports;
        return SingleChildScrollView(
          child: VisitHistoryWidget(history: history),
        );
      },
    );
  }
}
