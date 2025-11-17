import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/recording_provider.dart';

/// Real-time audio waveform visualizer
///
/// Displays animated bars that respond to audio amplitude
/// during recording
class AudioVisualizer extends ConsumerStatefulWidget {
  final double height;
  final Color color;

  const AudioVisualizer({
    Key? key,
    this.height = 100,
    this.color = Colors.blue,
  }) : super(key: key);

  @override
  ConsumerState<AudioVisualizer> createState() => _AudioVisualizerState();
}

class _AudioVisualizerState extends ConsumerState<AudioVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final List<double> _bars = List.generate(30, (index) => 0.1);
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _updateBars(double amplitude) {
    setState(() {
      // Shift bars to the left
      for (int i = 0; i < _bars.length - 1; i++) {
        _bars[i] = _bars[i + 1];
      }

      // Add new bar based on amplitude with some randomization for visual effect
      final baseHeight = amplitude.clamp(0.1, 1.0);
      final randomFactor = 0.9 + (_random.nextDouble() * 0.2); // 0.9 to 1.1
      _bars[_bars.length - 1] = (baseHeight * randomFactor).clamp(0.1, 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final recordingState = ref.watch(recordingNotifierProvider);

    // Update bars when amplitude changes
    if (recordingState.isRecording) {
      _updateBars(recordingState.amplitude);
    }

    return Container(
      height: widget.height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: recordingState.isRecording
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: List.generate(_bars.length, (index) {
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 100),
                      height: widget.height * _bars[index],
                      decoration: BoxDecoration(
                        color: widget.color.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                );
              }),
            )
          : _buildIdleState(),
    );
  }

  Widget _buildIdleState() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(30, (index) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 1),
            height: 5,
            decoration: BoxDecoration(
              color: widget.color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}

/// Alternative circular waveform visualizer
class CircularAudioVisualizer extends ConsumerWidget {
  final double size;
  final Color color;

  const CircularAudioVisualizer({
    Key? key,
    this.size = 200,
    this.color = Colors.blue,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordingState = ref.watch(recordingNotifierProvider);

    return CustomPaint(
      size: Size(size, size),
      painter: CircularWaveformPainter(
        amplitude: recordingState.amplitude,
        color: color,
        isRecording: recordingState.isRecording,
      ),
    );
  }
}

class CircularWaveformPainter extends CustomPainter {
  final double amplitude;
  final Color color;
  final bool isRecording;

  CircularWaveformPainter({
    required this.amplitude,
    required this.color,
    required this.isRecording,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 3;

    // Draw base circle
    final basePaint = Paint()
      ..color = color.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, baseRadius, basePaint);

    if (isRecording) {
      // Draw animated waveform circle
      final waveRadius = baseRadius + (amplitude * 30);

      final wavePaint = Paint()
        ..color = color.withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;

      canvas.drawCircle(center, waveRadius, wavePaint);

      // Draw inner pulse
      final pulsePaint = Paint()
        ..color = color.withOpacity(amplitude * 0.3)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(center, waveRadius, pulsePaint);
    }
  }

  @override
  bool shouldRepaint(CircularWaveformPainter oldDelegate) {
    return oldDelegate.amplitude != amplitude ||
        oldDelegate.isRecording != isRecording;
  }
}
