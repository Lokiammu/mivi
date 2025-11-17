import 'dart:io';
import 'package:uuid/uuid.dart';
import '../models/recording_model.dart';
import '../services/audio_recording_service.dart';
import '../services/bluetooth_service.dart';
import '../services/storage_service.dart';

/// Repository layer for managing recordings
///
/// Coordinates between AudioRecordingService, BluetoothService, and StorageService
/// to provide high-level recording operations
class RecordingRepository {
  final AudioRecordingService _audioService;
  final BluetoothService _bluetoothService;
  final StorageService _storageService;
  final Uuid _uuid = const Uuid();

  RecordingRepository({
    required AudioRecordingService audioService,
    required BluetoothService bluetoothService,
    required StorageService storageService,
  })  : _audioService = audioService,
        _bluetoothService = bluetoothService,
        _storageService = storageService;

  /// Start a new recording
  ///
  /// Returns the recording ID if successful, null otherwise
  Future<String?> startRecording() async {
    try {
      // Start recording
      final filePath = await _audioService.startRecording();

      if (filePath == null) {
        return null;
      }

      // Generate recording ID
      final recordingId = _uuid.v4();

      print('Recording started with ID: $recordingId');
      return recordingId;
    } catch (e) {
      print('Error in startRecording: $e');
      return null;
    }
  }

  /// Stop recording and save to database
  ///
  /// Returns the RecordingModel if successful, null otherwise
  Future<RecordingModel?> stopRecording(String recordingId) async {
    try {
      // Stop recording
      final filePath = await _audioService.stopRecording();

      if (filePath == null) {
        print('No file path returned from stopRecording');
        return null;
      }

      // Get file info
      final file = File(filePath);
      if (!await file.exists()) {
        print('Recording file does not exist: $filePath');
        return null;
      }

      final fileSize = await file.length();
      final duration = _audioService.recordingDuration;
      final fileName = file.path.split('/').last;

      // Get Bluetooth device name if connected
      final deviceName = _bluetoothService.connectedDeviceName;

      // Create recording model
      final recording = RecordingModel(
        id: recordingId,
        fileName: fileName,
        filePath: filePath,
        createdAt: DateTime.now(),
        durationInSeconds: duration,
        fileSizeInBytes: fileSize,
        format: 'WAV',
        sampleRate: 44100,
        bluetoothDeviceName: deviceName,
        isFromBluetooth: _bluetoothService.isScoConnected,
      );

      // Save to database
      await _storageService.saveRecording(recording);

      print('Recording saved successfully: ${recording.id}');
      return recording;
    } catch (e) {
      print('Error in stopRecording: $e');
      return null;
    }
  }

  /// Get all recordings
  List<RecordingModel> getAllRecordings() {
    return _storageService.getAllRecordings();
  }

  /// Get a specific recording
  RecordingModel? getRecording(String id) {
    return _storageService.getRecording(id);
  }

  /// Delete a recording
  Future<void> deleteRecording(String id) async {
    await _storageService.deleteRecordingCompletely(id);
  }

  /// Search recordings
  List<RecordingModel> searchRecordings(String query) {
    return _storageService.searchRecordings(query);
  }

  /// Get total storage used
  Future<int> getTotalStorageUsed() async {
    return await _storageService.getTotalStorageUsed();
  }

  /// Get recording count
  int getRecordingCount() {
    return _storageService.getRecordingCount();
  }

  /// Check if Bluetooth headset is connected
  Future<bool> isBluetoothHeadsetConnected() async {
    return await _bluetoothService.isBluetoothHeadsetConnected();
  }

  /// Get connected device name
  Future<String?> getConnectedDeviceName() async {
    return await _bluetoothService.getConnectedDeviceName();
  }

  /// Check if currently recording
  bool isRecording() {
    return _audioService.isRecording;
  }

  /// Get amplitude stream for visualizer
  Stream<double> get amplitudeStream => _audioService.amplitudeStream;

  /// Get duration stream
  Stream<int> get durationStream => _audioService.durationStream;

  /// Get Bluetooth connection stream
  Stream<bool> get bluetoothConnectionStream => _bluetoothService.connectionStream;

  /// Pause recording
  Future<void> pauseRecording() async {
    await _audioService.pauseRecording();
  }

  /// Resume recording
  Future<void> resumeRecording() async {
    await _audioService.resumeRecording();
  }

  /// Clean up resources
  void dispose() {
    _audioService.dispose();
    _bluetoothService.dispose();
  }
}
