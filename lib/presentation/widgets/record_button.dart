import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/recording_provider.dart';

/// Large circular record button with animations
///
/// - Green when ready to record
/// - Red when recording
/// - Animated pulse effect when recording
class RecordButton extends ConsumerStatefulWidget {
  final VoidCallback? onStartRecording;
  final VoidCallback? onStopRecording;
  final double size;

  const RecordButton({
    Key? key,
    this.onStartRecording,
    this.onStopRecording,
    this.size = 120,
  }) : super(key: key);

  @override
  ConsumerState<RecordButton> createState() => _RecordButtonState();
}

class _RecordButtonState extends ConsumerState<RecordButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleTap() {
    final recordingState = ref.read(recordingNotifierProvider);

    if (recordingState.isRecording) {
      widget.onStopRecording?.call();
    } else {
      widget.onStartRecording?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final recordingState = ref.watch(recordingNotifierProvider);
    final isRecording = recordingState.isRecording;

    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: isRecording ? _pulseAnimation.value : 1.0,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isRecording ? Colors.red : Colors.green,
                boxShadow: [
                  BoxShadow(
                    color: (isRecording ? Colors.red : Colors.green)
                        .withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: isRecording ? 10 : 5,
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  isRecording ? Icons.stop : Icons.mic,
                  size: widget.size * 0.5,
                  color: Colors.white,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Compact record button for smaller spaces
class CompactRecordButton extends ConsumerWidget {
  final VoidCallback? onPressed;

  const CompactRecordButton({
    Key? key,
    this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordingState = ref.watch(recordingNotifierProvider);
    final isRecording = recordingState.isRecording;

    return FloatingActionButton(
      onPressed: onPressed,
      backgroundColor: isRecording ? Colors.red : Colors.green,
      child: Icon(
        isRecording ? Icons.stop : Icons.mic,
        color: Colors.white,
      ),
    );
  }
}

/// Record button with label
class RecordButtonWithLabel extends ConsumerWidget {
  final VoidCallback? onPressed;

  const RecordButtonWithLabel({
    Key? key,
    this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordingState = ref.watch(recordingNotifierProvider);
    final isRecording = recordingState.isRecording;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RecordButton(
          onStartRecording: onPressed,
          onStopRecording: onPressed,
        ),
        const SizedBox(height: 16),
        Text(
          isRecording ? 'Tap to Stop' : 'Tap to Record',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}
