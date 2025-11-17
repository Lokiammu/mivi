import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../core/permissions/permission_handler.dart';
import '../../data/models/recording_model.dart';
import '../../data/repositories/recording_repository.dart';
import '../../data/services/audio_recording_service.dart';
import '../../data/services/bluetooth_service.dart';
import '../../data/services/storage_service.dart';

// Service Providers
final bluetoothServiceProvider = Provider<BluetoothService>((ref) {
  return BluetoothService();
});

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final audioRecordingServiceProvider = Provider<AudioRecordingService>((ref) {
  final bluetoothService = ref.watch(bluetoothServiceProvider);
  return AudioRecordingService(bluetoothService);
});

final permissionHandlerProvider = Provider<AppPermissionHandler>((ref) {
  return AppPermissionHandler();
});

final recordingRepositoryProvider = Provider<RecordingRepository>((ref) {
  final audioService = ref.watch(audioRecordingServiceProvider);
  final bluetoothService = ref.watch(bluetoothServiceProvider);
  final storageService = ref.watch(storageServiceProvider);

  return RecordingRepository(
    audioService: audioService,
    bluetoothService: bluetoothService,
    storageService: storageService,
  );
});

// State Providers

/// Provider for recording state
class RecordingState {
  final bool isRecording;
  final String? currentRecordingId;
  final int duration;
  final double amplitude;
  final bool isBluetoothConnected;
  final String? bluetoothDeviceName;
  final String? error;

  RecordingState({
    this.isRecording = false,
    this.currentRecordingId,
    this.duration = 0,
    this.amplitude = 0.0,
    this.isBluetoothConnected = false,
    this.bluetoothDeviceName,
    this.error,
  });

  RecordingState copyWith({
    bool? isRecording,
    String? currentRecordingId,
    int? duration,
    double? amplitude,
    bool? isBluetoothConnected,
    String? bluetoothDeviceName,
    String? error,
  }) {
    return RecordingState(
      isRecording: isRecording ?? this.isRecording,
      currentRecordingId: currentRecordingId ?? this.currentRecordingId,
      duration: duration ?? this.duration,
      amplitude: amplitude ?? this.amplitude,
      isBluetoothConnected: isBluetoothConnected ?? this.isBluetoothConnected,
      bluetoothDeviceName: bluetoothDeviceName ?? this.bluetoothDeviceName,
      error: error ?? this.error,
    );
  }
}

/// Notifier for managing recording state
class RecordingNotifier extends StateNotifier<RecordingState> {
  final RecordingRepository _repository;

  RecordingNotifier(this._repository) : super(RecordingState()) {
    _initializeListeners();
    _checkBluetoothConnection();
  }

  void _initializeListeners() {
    // Listen to amplitude changes
    _repository.amplitudeStream.listen((amplitude) {
      state = state.copyWith(amplitude: amplitude);
    });

    // Listen to duration changes
    _repository.durationStream.listen((duration) {
      state = state.copyWith(duration: duration);
    });

    // Listen to Bluetooth connection changes
    _repository.bluetoothConnectionStream.listen((isConnected) {
      state = state.copyWith(isBluetoothConnected: isConnected);
    });
  }

  Future<void> _checkBluetoothConnection() async {
    final isConnected = await _repository.isBluetoothHeadsetConnected();
    final deviceName = await _repository.getConnectedDeviceName();

    state = state.copyWith(
      isBluetoothConnected: isConnected,
      bluetoothDeviceName: deviceName,
    );
  }

  Future<void> startRecording() async {
    try {
      final recordingId = await _repository.startRecording();

      if (recordingId != null) {
        state = state.copyWith(
          isRecording: true,
          currentRecordingId: recordingId,
          duration: 0,
          error: null,
        );
      } else {
        state = state.copyWith(
          error: 'Failed to start recording',
        );
      }
    } catch (e) {
      state = state.copyWith(
        error: 'Error starting recording: $e',
      );
    }
  }

  Future<RecordingModel?> stopRecording() async {
    try {
      if (state.currentRecordingId == null) {
        return null;
      }

      final recording = await _repository.stopRecording(state.currentRecordingId!);

      state = state.copyWith(
        isRecording: false,
        currentRecordingId: null,
        duration: 0,
        amplitude: 0.0,
        error: null,
      );

      return recording;
    } catch (e) {
      state = state.copyWith(
        error: 'Error stopping recording: $e',
      );
      return null;
    }
  }

  Future<void> pauseRecording() async {
    await _repository.pauseRecording();
  }

  Future<void> resumeRecording() async {
    await _repository.resumeRecording();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final recordingNotifierProvider =
    StateNotifierProvider<RecordingNotifier, RecordingState>((ref) {
  final repository = ref.watch(recordingRepositoryProvider);
  return RecordingNotifier(repository);
});

/// Provider for recordings list
final recordingsListProvider = StateNotifierProvider<RecordingsListNotifier, List<RecordingModel>>((ref) {
  final repository = ref.watch(recordingRepositoryProvider);
  return RecordingsListNotifier(repository);
});

class RecordingsListNotifier extends StateNotifier<List<RecordingModel>> {
  final RecordingRepository _repository;

  RecordingsListNotifier(this._repository) : super([]) {
    loadRecordings();
  }

  void loadRecordings() {
    state = _repository.getAllRecordings();
  }

  Future<void> deleteRecording(String id) async {
    await _repository.deleteRecording(id);
    loadRecordings();
  }

  void searchRecordings(String query) {
    state = _repository.searchRecordings(query);
  }
}

/// Provider for audio playback
final audioPlayerProvider = Provider.family<AudioPlayer, String>((ref, recordingId) {
  final player = AudioPlayer();
  ref.onDispose(() {
    player.dispose();
  });
  return player;
});

/// Provider for current playing recording ID
final currentPlayingProvider = StateProvider<String?>((ref) => null);

/// Provider for permissions status
final permissionsStatusProvider = FutureProvider<bool>((ref) async {
  final permissionHandler = ref.watch(permissionHandlerProvider);
  return await permissionHandler.checkAllPermissions();
});

/// Provider for storage statistics
final storageStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repository = ref.watch(recordingRepositoryProvider);

  final totalSize = await repository.getTotalStorageUsed();
  final count = repository.getRecordingCount();

  return {
    'totalSize': totalSize,
    'count': count,
  };
});
