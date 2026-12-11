import 'dart:async'; // Timer lives here, not in material.dart
import 'package:flutter/material.dart';

/// The screen opened by "Create study session".
///
/// Push it with:
///   final Duration? focused = await Navigator.push<Duration>(
///     context,
///     MaterialPageRoute(builder: (context) => SessionScreen(duration: time)),
///   );
///
/// It pops with a [Duration]: how long the user actually focused.
class SessionScreen extends StatefulWidget {
  final Duration duration;
  final String userName;

  // Placeholders until tasks live in shared state (see "Mark complete").
  final String currentTaskTitle;
  final int currentTaskNumber;
  final int taskCount;

  const SessionScreen({
    super.key,
    required this.duration,
    this.userName = 'User',
    this.currentTaskTitle = 'Outline literature essay',
    this.currentTaskNumber = 2,
    this.taskCount = 3,
  });

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  Timer? _timer;
  late Duration _remaining;
  bool _taskDone = false;

  // No separate flag to keep in sync: the timer knows whether it is running.
  bool get _isRunning => _timer?.isActive ?? false;

  @override
  void initState() {
    super.initState();
    _remaining = widget.duration;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel(); // always cancel, or it keeps ticking after the screen closes
    super.dispose();
  }

  // ---------------------------------------------------------------- timer

  void _startTimer() {
    _timer?.cancel(); // never run two timers at once
    _timer = Timer.periodic(const Duration(seconds: 1), _onTick);
  }

  void _onTick(Timer timer) {
    setState(() {
      _remaining -= const Duration(seconds: 1);
      if (_remaining <= Duration.zero) {
        _remaining = Duration.zero; // never show a negative time
      }
    });

    if (_remaining == Duration.zero) {
      timer.cancel();
      _showFinished();
    }
  }

  void _pause() => setState(() => _timer?.cancel());

  void _resume() => setState(_startTimer);

  void _endSession() {
    _timer?.cancel();
    Navigator.pop(context, widget.duration - _remaining); // time actually focused
  }

  Future<void> _showFinished() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Session complete'),
        content: const Text('Nice work. Take a short break.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );

    if (!mounted) return; // the screen may have closed while the dialog was open
    Navigator.pop(context, widget.duration);
  }

  Future<void> _showSessionMenu() async {
    final String? choice = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Study Session in Progress'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'toggle'),
            child: Text(
              _isRunning ? 'Pause Study Session' : 'Resume Study Session',
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'end'),
            child: const Text(
              'End Study Session',
            ),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (choice == 'toggle') {
      _isRunning ? _pause() : _resume();
    } else if (choice == 'end') {
      _endSession();
    }
  }

  // ------------------------------------------------------------- helpers

  /// 18:42, or 1:30:00 when the session is an hour or longer.
  String _format(Duration d) {
    final String minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final String seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) return '${d.inHours}:$minutes:$seconds';
    return '$minutes:$seconds';
  }

  /// How far through the session we are, from 0.0 to 1.0.
  double get _progress {
    final int total = widget.duration.inSeconds;
    if (total <= 0) return 0.0;
    final double done = (total - _remaining.inSeconds) / total;
    return done.clamp(0.0, 1.0).toDouble();
  }

  // --------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildMediaPlaceholder(),
            const SizedBox(height: 16),
            // IntrinsicHeight lets both cards match heights inside a ListView.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _buildFocusTimeCard()),
                  const SizedBox(width: 12),
                  Expanded(child: _buildCurrentTaskCard()),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildInviteButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            "${widget.userName}'s Study Session",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton.outlined(
          onPressed: _showSessionMenu,
          // Shows a pause icon while paused, as a reminder.
          icon: Icon(_isRunning ? Icons.more_horiz : Icons.pause_circle_outline),
        ),
      ],
    );
  }

  Widget _buildMediaPlaceholder() {
    return Container(
      height: 260,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(),
      ),
      child: const Center(
        child: Icon(Icons.image_outlined, size: 64),
      ),
    );
  }

  Widget _buildFocusTimeCard() {
    return _InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardLabel('FOCUS TIME'),
          const SizedBox(height: 12),
          // FittedBox shrinks long times like 1:30:00 instead of overflowing.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(_format(_remaining)),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTaskCard() {
    return _InfoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(child: _CardLabel('CURRENT TASK')),
              const SizedBox(width: 4),
              Text(
                '${widget.currentTaskNumber} of ${widget.taskCount}',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.currentTaskTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          // Shows how far through the session you are.
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 10),
          // TODO: once tasks are shared state, mark the real task complete here.
          InkWell(
            onTap: () => setState(() => _taskDone = !_taskDone),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _taskDone ? Icons.check_circle : Icons.check_circle_outline,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    _taskDone ? 'Completed' : 'Mark complete',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInviteButton() {
    return OutlinedButton.icon(
      onPressed: () {
        // TODO: invite friends (needs a backend)
      },
      icon: const Icon(Icons.person_add_alt_1_outlined),
      label: const Text('Invite others to join'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52), // full width
        side: const BorderSide(),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

/// Rounded box used by the two cards in the middle row.
class _InfoCard extends StatelessWidget {
  final Widget child;

  const _InfoCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(),
      ),
      child: child,
    );
  }
}

/// Small gray label above a value, like "FOCUS TIME".
class _CardLabel extends StatelessWidget {
  final String text;

  const _CardLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}