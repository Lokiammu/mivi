import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/permissions/permission_handler.dart';
import '../../core/utils/audio_utils.dart';
import '../providers/recording_provider.dart';
import '../widgets/audio_visualizer.dart';
import '../widgets/record_button.dart';
import 'recordings_list_screen.dart';
import 'settings_screen.dart';

/// Home screen with recording functionality
///
/// Features:
/// - Large record button
/// - Real-time waveform visualization
/// - Duration timer
/// - Bluetooth connection status
/// - Navigation to recordings list and settings
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final permissionHandler = ref.read(permissionHandlerProvider);
    final hasPermissions = await permissionHandler.checkAllPermissions();

    if (!hasPermissions) {
      if (mounted) {
        _requestPermissions();
      }
    }
  }

  Future<void> _requestPermissions() async {
    final permissionHandler = ref.read(permissionHandlerProvider);

    final granted = await permissionHandler.requestAllPermissions();

    if (!granted && mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Permissions Required'),
          content: const Text(
            'This app needs microphone and Bluetooth permissions to record audio from your earbuds. '
            'Please grant the required permissions in Settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                permissionHandler.openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _handleRecordButton() async {
    final recordingState = ref.read(recordingNotifierProvider);
    final recordingNotifier = ref.read(recordingNotifierProvider.notifier);

    if (recordingState.isRecording) {
      // Stop recording
      final recording = await recordingNotifier.stopRecording();

      if (recording != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Recording saved: ${recording.formattedDuration}'),
            action: SnackBarAction(
              label: 'View',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RecordingsListScreen(),
                  ),
                );
              },
            ),
          ),
        );

        // Refresh recordings list
        ref.read(recordingsListProvider.notifier).loadRecordings();
      }
    } else {
      // Check permissions before starting
      final permissionHandler = ref.read(permissionHandlerProvider);
      final hasPermissions = await permissionHandler.checkAllPermissions();

      if (!hasPermissions) {
        _requestPermissions();
        return;
      }

      // Start recording
      await recordingNotifier.startRecording();

      if (recordingState.error != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(recordingState.error!),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final recordingState = ref.watch(recordingNotifierProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mivi Recorder'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RecordingsListScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 32),

            // Bluetooth status indicator
            _buildBluetoothStatus(recordingState, theme),

            const SizedBox(height: 48),

            // Duration timer
            _buildDurationTimer(recordingState, theme),

            const SizedBox(height: 32),

            // Audio visualizer
            const AudioVisualizer(
              height: 120,
              color: Colors.blue,
            ),

            const SizedBox(height: 48),

            // Record button
            RecordButton(
              onStartRecording: _handleRecordButton,
              onStopRecording: _handleRecordButton,
              size: 140,
            ),

            const SizedBox(height: 16),

            // Record button label
            Text(
              recordingState.isRecording ? 'Tap to Stop' : 'Tap to Record',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 8),

            // Recording status
            if (recordingState.isRecording)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Recording...',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

            const Spacer(),

            // Quick stats
            _buildQuickStats(theme),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildBluetoothStatus(RecordingState state, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: state.isBluetoothConnected
            ? Colors.blue.withOpacity(0.1)
            : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: state.isBluetoothConnected ? Colors.blue : Colors.grey,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bluetooth,
            color: state.isBluetoothConnected ? Colors.blue : Colors.grey,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            state.isBluetoothConnected
                ? state.bluetoothDeviceName ?? 'Bluetooth Connected'
                : 'No Bluetooth Device',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: state.isBluetoothConnected ? Colors.blue : Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationTimer(RecordingState state, ThemeData theme) {
    return Text(
      AudioUtils.formatDuration(state.duration),
      style: theme.textTheme.displayLarge?.copyWith(
        fontWeight: FontWeight.bold,
        fontFeatures: [const FontFeature.tabularFigures()],
      ),
    );
  }

  Widget _buildQuickStats(ThemeData theme) {
    final storageStats = ref.watch(storageStatsProvider);

    return storageStats.when(
      data: (stats) {
        return Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                icon: Icons.audiotrack,
                label: 'Recordings',
                value: stats['count'].toString(),
                theme: theme,
              ),
              Container(
                width: 1,
                height: 40,
                color: theme.dividerColor,
              ),
              _buildStatItem(
                icon: Icons.storage,
                label: 'Storage',
                value: AudioUtils.formatFileSize(stats['totalSize']),
                theme: theme,
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required ThemeData theme,
  }) {
    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
