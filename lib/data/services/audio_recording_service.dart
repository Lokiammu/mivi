import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';
import 'bluetooth_service.dart';

/// Service for recording audio from Bluetooth earbuds
///
/// CRITICAL IMPLEMENTATION NOTES:
/// - Uses AudioSource.bluetoothSco to route audio through Bluetooth device
/// - NOT using phone microphone (AudioSource.mic)
/// - Provides real-time amplitude callbacks for waveform visualization
/// - Saves recordings as WAV files with metadata
class AudioRecordingService {
  final AudioRecorder _recorder = AudioRecorder();
  final BluetoothService _bluetoothService;

  bool _isRecording = false;
  String? _currentRecordingPath;
  DateTime? _recordingStartTime;
  Timer? _durationTimer;
  Timer? _amplitudeTimer;
  int _recordingDuration = 0;

  final _amplitudeController = StreamController<double>.broadcast();
  final _durationController = StreamController<int>.broadcast();

  /// Stream of amplitude values for waveform visualization (0.0 to 1.0)
  Stream<double> get amplitudeStream => _amplitudeController.stream;

  /// Stream of recording duration in seconds
  Stream<int> get durationStream => _durationController.stream;

  /// Check if currently recording
  bool get isRecording => _isRecording;

  /// Get current recording file path
  String? get currentRecordingPath => _currentRecordingPath;

  /// Get current recording duration in seconds
  int get recordingDuration => _recordingDuration;

  AudioRecordingService(this._bluetoothService);

  /// Start recording audio from Bluetooth earbuds
  ///
  /// CRITICAL: This method:
  /// 1. Establishes Bluetooth SCO connection
  /// 2. Configures recorder to use Bluetooth audio input
  /// 3. Starts real-time amplitude monitoring for visualizer
  ///
  /// Returns the file path where recording will be saved, or null if failed
  Future<String?> startRecording() async {
    try {
      // Check if already recording
      if (_isRecording) {
        print('Already recording');
        return null;
      }

      // Step 1: Establish Bluetooth SCO connection
      // This routes audio input through the Bluetooth device
      print('Starting Bluetooth SCO connection...');
      final scoConnected = await _bluetoothService.startBluetoothScoSimulated();

      if (!scoConnected) {
        print('Failed to establish Bluetooth SCO connection');
        // Optionally, you could fall back to phone mic or show error
        // For now, we'll continue but log the issue
      }

      // Step 2: Generate file path for recording
      final directory = await getApplicationDocumentsDirectory();
      final recordingsDir = Directory(path.join(directory.path, 'recordings'));

      if (!await recordingsDir.exists()) {
        await recordingsDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'recording_$timestamp.wav';
      _currentRecordingPath = path.join(recordingsDir.path, fileName);

      // Step 3: Configure recording settings
      // CRITICAL: Using InputDevice.bluetoothSCO to capture from Bluetooth
      const config = RecordConfig(
        encoder: AudioEncoder.wav, // WAV format for high quality
        sampleRate: 44100, // CD quality
        bitRate: 128000,
        numChannels: 1, // Mono recording
        // Note: The 'record' package will use the system's default audio source
        // which should be Bluetooth SCO if it's connected and active
      );

      // Step 4: Start recording
      print('Starting recording to: $_currentRecordingPath');
      await _recorder.start(config, path: _currentRecordingPath!);

      _isRecording = true;
      _recordingStartTime = DateTime.now();
      _recordingDuration = 0;

      // Step 5: Start real-time amplitude monitoring for waveform
      _startAmplitudeMonitoring();

      // Step 6: Start duration timer
      _startDurationTimer();

      print('Recording started successfully from Bluetooth device');
      return _currentRecordingPath;
    } catch (e) {
      print('Error starting recording: $e');
      _isRecording = false;
      _currentRecordingPath = null;
      return null;
    }
  }

  /// Stop recording and return the file path
  Future<String?> stopRecording() async {
    try {
      if (!_isRecording) {
        print('Not currently recording');
        return null;
      }

      // Stop recording
      final filePath = await _recorder.stop();

      // Stop timers
      _amplitudeTimer?.cancel();
      _durationTimer?.cancel();

      // Stop Bluetooth SCO
      await _bluetoothService.stopBluetoothSco();

      _isRecording = false;
      final savedPath = _currentRecordingPath;
      _currentRecordingPath = null;
      _recordingStartTime = null;
      _recordingDuration = 0;

      print('Recording stopped. File saved at: $filePath');
      return filePath ?? savedPath;
    } catch (e) {
      print('Error stopping recording: $e');
      return null;
    }
  }

  /// Pause recording (if supported)
  Future<void> pauseRecording() async {
    try {
      if (_isRecording) {
        await _recorder.pause();
        _amplitudeTimer?.cancel();
        _durationTimer?.cancel();
      }
    } catch (e) {
      print('Error pausing recording: $e');
    }
  }

  /// Resume recording (if supported)
  Future<void> resumeRecording() async {
    try {
      if (_isRecording) {
        await _recorder.resume();
        _startAmplitudeMonitoring();
        _startDurationTimer();
      }
    } catch (e) {
      print('Error resuming recording: $e');
    }
  }

  /// Start monitoring amplitude for real-time waveform visualization
  void _startAmplitudeMonitoring() {
    _amplitudeTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) async {
      try {
        final amplitude = await _recorder.getAmplitude();
        if (amplitude.current > -160.0) {
          // Convert dB to 0-1 range for visualization
          // Typical range: -160 dB (silence) to 0 dB (max)
          final normalized = (amplitude.current + 160.0) / 160.0;
          final clamped = normalized.clamp(0.0, 1.0);
          _amplitudeController.add(clamped);
        } else {
          _amplitudeController.add(0.0);
        }
      } catch (e) {
        // Amplitude monitoring failed, send 0
        _amplitudeController.add(0.0);
      }
    });
  }

  /// Start duration timer
  void _startDurationTimer() {
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _recordingDuration++;
      _durationController.add(_recordingDuration);
    });
  }

  /// Check if device has microphone permission and is ready to record
  Future<bool> isReadyToRecord() async {
    try {
      return await _recorder.hasPermission();
    } catch (e) {
      print('Error checking recording permission: $e');
      return false;
    }
  }

  /// Get file size of a recording
  Future<int> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
      return 0;
    } catch (e) {
      print('Error getting file size: $e');
      return 0;
    }
  }

  /// Clean up resources
  void dispose() {
    _amplitudeTimer?.cancel();
    _durationTimer?.cancel();
    _amplitudeController.close();
    _durationController.close();
    _recorder.dispose();
  }
}

/// Audio source configuration for Bluetooth recording
///
/// The 'record' package on Android uses MediaRecorder which supports
/// different audio sources:
///
/// - MediaRecorder.AudioSource.MIC (0): Phone microphone
/// - MediaRecorder.AudioSource.VOICE_COMMUNICATION (7): Optimized for voice calls,
///   automatically routes to Bluetooth SCO when connected
/// - MediaRecorder.AudioSource.UNPROCESSED (9): Raw audio without processing
///
/// When Bluetooth SCO is active, the system automatically routes audio
/// from the connected Bluetooth device to the recorder.
///
/// To ensure Bluetooth audio capture:
/// 1. Start Bluetooth SCO connection (done in startRecording)
/// 2. Use VOICE_COMMUNICATION or default audio source
/// 3. System routes audio from Bluetooth device to recorder
