import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';
import 'package:xeno_crm_flutter/infrastructure/leads/models/follow_up_history.dart';

class FollowUpCard extends StatefulWidget {
  final FollowUpHistory entry;

  const FollowUpCard({super.key, required this.entry});

  @override
  State<FollowUpCard> createState() => _FollowUpCardState();
}

class _FollowUpCardState extends State<FollowUpCard> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  // ignore: unused_field
  bool _audioError = false;

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
      }
    });
    _player.onPositionChanged.listen((pos) {
      if (mounted) {
        setState(() {
          _position = pos;
        });
      }
    });
    _player.onDurationChanged.listen((dur) {
      if (mounted) {
        setState(() {
          _duration = dur;
        });
      }
    });
    _player.onPlayerStateChanged.listen((state) {
      if (state == PlayerState.stopped && _isPlaying) {
        if (mounted) {
          setState(() {
            _isPlaying = false;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _player.stop();
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _player.pause();
      if (mounted) {
        setState(() {
          _isPlaying = false;
        });
      }
    } else {
      final url = widget.entry.audios.firstOrNull?.filePath ?? '';
      print('URL-----$url');
      if (url.isEmpty) return;

      try {
        if (_position > Duration.zero) {
          await _player.resume();
        } else {
          await _player.stop();
          await _player.play(
            UrlSource(url),
          );
        }
        if (mounted) {
          setState(() {
            _isPlaying = true;
            _audioError = false;
          });
        }
      } catch (e) {
        print('Audio play error: $e');
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _audioError = true;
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
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              padding: const EdgeInsets.all(8),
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
              child: Column(
                children: [
                  Text(
                    widget.entry.entryDate.substring(0, 2),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    DateFormat('MMM').format(
                      DateTime.parse(
                        '2024-${widget.entry.entryDate.substring(3, 5)}-01',
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    widget.entry.entryDate.substring(6, 10),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.greyMid,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.entry.entryDate.substring(11),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        AppStyles.isWebScreen(context) ? "Assigned To" : "To",
                        style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: AppColors.greyMid),
                      ),
                      const SizedBox(width: 15),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.account_circle,
                              size: 18,
                              color: AppColors.greyMid,
                            ),
                            const SizedBox(width: 6),
                            Text(widget.entry.toUserName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 15),
                      const Text(
                        "by",
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: AppColors.greyMid),
                      ),
                      const SizedBox(width: 15),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.account_circle,
                              size: 18,
                              color: AppColors.greyMid,
                            ),
                            const SizedBox(width: 6),
                            Text(widget.entry.byUserName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Status",
                              style: TextStyle(
                                  color: AppColors.greyMid,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500)),
                          const SizedBox(height: 8),
                          Container(
                            padding: widget.entry.statusName.isNotEmpty
                                ? const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4)
                                : const EdgeInsets.all(0),
                            decoration: BoxDecoration(
                              color: parseColor(widget.entry.colorCode)
                                  .withValues(alpha: 0.1)
                                  .withAlpha(30),
                              borderRadius: BorderRadius.circular(4),
                              border:
                                  Border.all(color: AppColors.slate, width: 0.1),
                            ),
                            child: Text(
                              widget.entry.statusName,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: parseColor(widget.entry.colorCode),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 20),
                      if (widget.entry.followUp == 1)
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Next Follow-up Date",
                                style: TextStyle(
                                    color: AppColors.greyMid,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500)),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 15,
                                    color: AppColors.navy,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(widget.entry.nextFollowUpDate,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (widget.entry.audios.isNotEmpty) ...[
                    const Text("Audio", style: TextStyle(color: AppColors.greyMid)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        InkWell(
                          onTap: _togglePlay,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Icon(
                                _isPlaying ? Icons.pause : Icons.play_arrow),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SliderTheme(
                            data: const SliderThemeData(trackHeight: 2),
                            child: Slider(
                              min: 0,
                              max: _duration.inMilliseconds
                                  .toDouble()
                                  .clamp(0.0, double.infinity),
                              value: _position.inMilliseconds
                                  .clamp(0, _duration.inMilliseconds)
                                  .toDouble(),
                              onChanged: (v) async {
                                final pos = Duration(milliseconds: v.toInt());
                                await _player.seek(pos);
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${_format(_position)} / ${_format(_duration)}',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.greyMid)),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  const Text("Remark", style: TextStyle(color: AppColors.greyMid)),
                  const SizedBox(height: 4),
                  Text(
                    widget.entry.remark,
                    style: const TextStyle(
                        color: AppColors.ink, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ],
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
