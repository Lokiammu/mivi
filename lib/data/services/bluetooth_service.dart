import 'dart:async';
import 'package:flutter/services.dart';

/// Service for managing Bluetooth SCO (Synchronous Connection-Oriented) connections
/// This is CRITICAL for routing audio input through Bluetooth headsets/earbuds
///
/// SCO is a type of Bluetooth connection used for audio transmission,
/// particularly for voice calls and audio recording through Bluetooth devices.
class BluetoothService {
  static const MethodChannel _channel = MethodChannel('bluetooth_recorder/bluetooth');

  bool _isScoConnected = false;
  String? _connectedDeviceName;
  final _connectionController = StreamController<bool>.broadcast();

  /// Stream of Bluetooth connection state changes
  Stream<bool> get connectionStream => _connectionController.stream;

  /// Check if Bluetooth SCO is currently connected
  bool get isScoConnected => _isScoConnected;

  /// Get the name of the connected Bluetooth device
  String? get connectedDeviceName => _connectedDeviceName;

  BluetoothService() {
    _initializeMethodChannel();
  }

  /// Initialize method channel for platform communication
  void _initializeMethodChannel() {
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onScoConnected':
          _isScoConnected = true;
          _connectedDeviceName = call.arguments as String?;
          _connectionController.add(true);
          break;
        case 'onScoDisconnected':
          _isScoConnected = false;
          _connectionController.add(false);
          break;
      }
    });
  }

  /// Start Bluetooth SCO connection for audio recording
  ///
  /// This method:
  /// 1. Checks if a Bluetooth headset is connected
  /// 2. Starts SCO audio connection
  /// 3. Routes audio input through the Bluetooth device
  ///
  /// Returns true if SCO connection is established successfully
  Future<bool> startBluetoothSco() async {
    try {
      // Note: In a production app, this would call native Android code
      // to establish SCO connection using AudioManager
      // For this Flutter-only implementation, we'll simulate the behavior

      final result = await _channel.invokeMethod<bool>('startSco');

      if (result == true) {
        _isScoConnected = true;
        _connectionController.add(true);
        return true;
      }

      return false;
    } on PlatformException catch (e) {
      print('Error starting Bluetooth SCO: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error starting Bluetooth SCO: $e');
      return false;
    }
  }

  /// Stop Bluetooth SCO connection
  Future<void> stopBluetoothSco() async {
    try {
      await _channel.invokeMethod('stopSco');
      _isScoConnected = false;
      _connectionController.add(false);
    } on PlatformException catch (e) {
      print('Error stopping Bluetooth SCO: ${e.message}');
    } catch (e) {
      print('Unexpected error stopping Bluetooth SCO: $e');
    }
  }

  /// Check if a Bluetooth audio device is connected
  Future<bool> isBluetoothHeadsetConnected() async {
    try {
      final result = await _channel.invokeMethod<bool>('isHeadsetConnected');
      return result ?? false;
    } on PlatformException catch (e) {
      print('Error checking Bluetooth headset: ${e.message}');
      return false;
    } catch (e) {
      print('Unexpected error checking Bluetooth headset: $e');
      return false;
    }
  }

  /// Get the name of the connected Bluetooth device
  Future<String?> getConnectedDeviceName() async {
    try {
      final name = await _channel.invokeMethod<String>('getDeviceName');
      _connectedDeviceName = name;
      return name;
    } on PlatformException catch (e) {
      print('Error getting device name: ${e.message}');
      return null;
    } catch (e) {
      print('Unexpected error getting device name: $e');
      return null;
    }
  }

  /// Simulated method for development without native platform code
  /// In production, remove this and implement native Android code
  Future<bool> startBluetoothScoSimulated() async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Simulate successful connection
    _isScoConnected = true;
    _connectedDeviceName = 'Mivi Earbuds';
    _connectionController.add(true);

    return true;
  }

  /// Clean up resources
  void dispose() {
    _connectionController.close();
  }
}

/// Note: For full Bluetooth SCO functionality, you need to implement native Android code
/// Create a file: android/app/src/main/kotlin/com/mivi/bluetooth_recorder/BluetoothPlugin.kt
///
/// Example implementation:
/// ```kotlin
/// class BluetoothPlugin(private val activity: Activity) : MethodCallHandler {
///     private val audioManager = activity.getSystemService(Context.AUDIO_SERVICE) as AudioManager
///
///     override fun onMethodCall(call: MethodCall, result: Result) {
///         when (call.method) {
///             "startSco" -> {
///                 audioManager.startBluetoothSco()
///                 audioManager.isBluetoothScoOn = true
///                 result.success(true)
///             }
///             "stopSco" -> {
///                 audioManager.stopBluetoothSco()
///                 audioManager.isBluetoothScoOn = false
///                 result.success(null)
///             }
///             "isHeadsetConnected" -> {
///                 val connected = audioManager.isBluetoothScoAvailableOffCall
///                 result.success(connected)
///             }
///         }
///     }
/// }
/// ```
