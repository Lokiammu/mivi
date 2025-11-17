import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/permissions/permission_handler.dart';
import '../../core/utils/audio_utils.dart';
import '../providers/recording_provider.dart';

/// Settings screen
///
/// Features:
/// - Audio quality settings
/// - Storage information
/// - Permissions status
/// - About information
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // Storage Section
          _buildSectionHeader('Storage', theme),
          _buildStorageInfo(ref, theme),

          const SizedBox(height: 16),

          // Permissions Section
          _buildSectionHeader('Permissions', theme),
          _buildPermissionsInfo(ref, context, theme),

          const SizedBox(height: 16),

          // Audio Settings Section
          _buildSectionHeader('Audio Settings', theme),
          _buildAudioSettings(theme),

          const SizedBox(height: 16),

          // Bluetooth Section
          _buildSectionHeader('Bluetooth', theme),
          _buildBluetoothInfo(ref, theme),

          const SizedBox(height: 16),

          // About Section
          _buildSectionHeader('About', theme),
          _buildAboutInfo(theme),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStorageInfo(WidgetRef ref, ThemeData theme) {
    final storageStats = ref.watch(storageStatsProvider);

    return storageStats.when(
      data: (stats) {
        final totalSize = stats['totalSize'] as int;
        final count = stats['count'] as int;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.audiotrack),
                title: const Text('Total Recordings'),
                trailing: Text(
                  count.toString(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.storage),
                title: const Text('Storage Used'),
                trailing: Text(
                  AudioUtils.formatFileSize(totalSize),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Card(
        margin: EdgeInsets.symmetric(horizontal: 16),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, _) => Card(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Error loading storage info: $error'),
        ),
      ),
    );
  }

  Widget _buildPermissionsInfo(WidgetRef ref, BuildContext context, ThemeData theme) {
    final permissionsStatus = ref.watch(permissionsStatusProvider);

    return permissionsStatus.when(
      data: (hasAllPermissions) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  hasAllPermissions ? Icons.check_circle : Icons.warning,
                  color: hasAllPermissions ? Colors.green : Colors.orange,
                ),
                title: const Text('All Permissions'),
                subtitle: Text(
                  hasAllPermissions ? 'Granted' : 'Missing permissions',
                ),
                trailing: !hasAllPermissions
                    ? TextButton(
                        onPressed: () async {
                          final permissionHandler = ref.read(permissionHandlerProvider);
                          await permissionHandler.requestAllPermissions();
                        },
                        child: const Text('Grant'),
                      )
                    : null,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.mic),
                title: const Text('Microphone'),
                subtitle: const Text('Required for recording audio'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.bluetooth),
                title: const Text('Bluetooth'),
                subtitle: const Text('Required for connecting to earbuds'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.folder),
                title: const Text('Storage'),
                subtitle: const Text('Required for saving recordings'),
              ),
            ],
          ),
        );
      },
      loading: () => const Card(
        margin: EdgeInsets.symmetric(horizontal: 16),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, _) => Card(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Error checking permissions: $error'),
        ),
      ),
    );
  }

  Widget _buildAudioSettings(ThemeData theme) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.high_quality),
            title: const Text('Audio Quality'),
            subtitle: const Text('44.1 kHz, 16-bit, Mono'),
            trailing: const Text('High Quality'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.audiotrack),
            title: const Text('Format'),
            subtitle: const Text('Uncompressed audio'),
            trailing: const Text('WAV'),
          ),
        ],
      ),
    );
  }

  Widget _buildBluetoothInfo(WidgetRef ref, ThemeData theme) {
    final recordingState = ref.watch(recordingNotifierProvider);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.bluetooth,
              color: recordingState.isBluetoothConnected ? Colors.blue : Colors.grey,
            ),
            title: const Text('Bluetooth Status'),
            subtitle: Text(
              recordingState.isBluetoothConnected
                  ? 'Connected'
                  : 'Not connected',
            ),
            trailing: Icon(
              recordingState.isBluetoothConnected
                  ? Icons.check_circle
                  : Icons.cancel,
              color: recordingState.isBluetoothConnected ? Colors.green : Colors.grey,
            ),
          ),
          if (recordingState.isBluetoothConnected) ...[
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.headset),
              title: const Text('Device Name'),
              subtitle: Text(recordingState.bluetoothDeviceName ?? 'Unknown'),
            ),
          ],
          const Divider(height: 1),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Audio Source'),
            subtitle: Text('Recordings are captured from Bluetooth earbuds when connected'),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutInfo(ThemeData theme) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const ListTile(
            leading: Icon(Icons.apps),
            title: Text('App Name'),
            subtitle: Text('Mivi Bluetooth Recorder'),
          ),
          const Divider(height: 1),
          const ListTile(
            leading: Icon(Icons.info),
            title: Text('Version'),
            subtitle: Text('1.0.0'),
          ),
          const Divider(height: 1),
          const ListTile(
            leading: Icon(Icons.description),
            title: Text('Description'),
            subtitle: Text(
              'Record high-quality audio from your Mivi Bluetooth earbuds with real-time waveform visualization.',
            ),
          ),
        ],
      ),
    );
  }
}
