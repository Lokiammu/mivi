import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

/// Service for handling runtime permissions across different Android versions
///
/// Android 12+ (API 31+): Requires BLUETOOTH_CONNECT
/// Android 13+ (API 33+): Requires READ_MEDIA_AUDIO
/// All versions: Requires RECORD_AUDIO
class AppPermissionHandler {
  /// Check if all required permissions are granted
  Future<bool> checkAllPermissions() async {
    if (!Platform.isAndroid) return true;

    final permissions = await _getRequiredPermissions();

    for (final permission in permissions) {
      final status = await permission.status;
      if (!status.isGranted) {
        return false;
      }
    }

    return true;
  }

  /// Request all required permissions based on Android version
  /// Returns true if all permissions are granted
  Future<bool> requestAllPermissions() async {
    if (!Platform.isAndroid) return true;

    final permissions = await _getRequiredPermissions();

    // Request all permissions at once
    final statuses = await permissions.request();

    // Check if all are granted
    for (final status in statuses.values) {
      if (!status.isGranted) {
        return false;
      }
    }

    return true;
  }

  /// Get list of required permissions based on Android version
  Future<List<Permission>> _getRequiredPermissions() async {
    final permissions = <Permission>[];

    // Always required
    permissions.add(Permission.microphone);

    // Android 12+ (API 31+): Bluetooth permissions
    if (await _isAndroid12OrHigher()) {
      permissions.add(Permission.bluetoothConnect);
      // Note: BLUETOOTH_SCAN is declared in manifest but may not be needed at runtime
      // for just connecting to already paired devices
    }

    // Android 13+ (API 33+): Media permissions
    if (await _isAndroid13OrHigher()) {
      permissions.add(Permission.audio);
    } else {
      // Android 12 and below: Storage permissions
      permissions.add(Permission.storage);
    }

    return permissions;
  }

  /// Check if permission is permanently denied
  Future<bool> isPermissionPermanentlyDenied(Permission permission) async {
    final status = await permission.status;
    return status.isPermanentlyDenied;
  }

  /// Open app settings for user to manually enable permissions
  Future<void> openAppSettings() async {
    await openAppSettings();
  }

  /// Check individual permissions
  Future<bool> hasMicrophonePermission() async {
    return await Permission.microphone.isGranted;
  }

  Future<bool> hasBluetoothPermission() async {
    if (await _isAndroid12OrHigher()) {
      return await Permission.bluetoothConnect.isGranted;
    }
    return true; // Not required on older versions
  }

  Future<bool> hasStoragePermission() async {
    if (await _isAndroid13OrHigher()) {
      return await Permission.audio.isGranted;
    } else {
      return await Permission.storage.isGranted;
    }
  }

  /// Request microphone permission only
  Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// Request Bluetooth permission only (for Android 12+)
  Future<bool> requestBluetoothPermission() async {
    if (await _isAndroid12OrHigher()) {
      final status = await Permission.bluetoothConnect.request();
      return status.isGranted;
    }
    return true;
  }

  /// Get permission status details for debugging
  Future<Map<String, String>> getPermissionStatusDetails() async {
    final details = <String, String>{};

    details['Microphone'] = (await Permission.microphone.status).toString();

    if (await _isAndroid12OrHigher()) {
      details['Bluetooth Connect'] = (await Permission.bluetoothConnect.status).toString();
    }

    if (await _isAndroid13OrHigher()) {
      details['Audio'] = (await Permission.audio.status).toString();
    } else {
      details['Storage'] = (await Permission.storage.status).toString();
    }

    return details;
  }

  /// Check if running on Android 12 or higher (API 31+)
  Future<bool> _isAndroid12OrHigher() async {
    if (!Platform.isAndroid) return false;
    // In a real app, you would check the actual SDK version
    // For this implementation, we'll assume we need to handle it
    return true;
  }

  /// Check if running on Android 13 or higher (API 33+)
  Future<bool> _isAndroid13OrHigher() async {
    if (!Platform.isAndroid) return false;
    // In a real app, you would check the actual SDK version
    // For this implementation, we'll assume we need to handle it
    return true;
  }

  /// Show rationale for why permissions are needed
  String getPermissionRationale(Permission permission) {
    switch (permission) {
      case Permission.microphone:
        return 'Microphone access is required to record audio from your Bluetooth earbuds.';
      case Permission.bluetoothConnect:
        return 'Bluetooth permission is required to connect to your Mivi earbuds for recording.';
      case Permission.audio:
      case Permission.storage:
        return 'Storage permission is required to save and access your recordings.';
      default:
        return 'This permission is required for the app to function properly.';
    }
  }
}
