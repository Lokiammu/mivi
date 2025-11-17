import 'dart:io';
import 'package:intl/intl.dart';

/// Utility class for audio-related helper functions
class AudioUtils {
  /// Format duration in seconds to MM:SS format
  static String formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  /// Format duration in seconds to HH:MM:SS format
  static String formatDurationLong(int seconds) {
    final hours = (seconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');

    if (seconds >= 3600) {
      return '$hours:$minutes:$secs';
    } else {
      return '$minutes:$secs';
    }
  }

  /// Format file size in bytes to human-readable format
  static String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  /// Format date to a readable string
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy • HH:mm').format(date);
  }

  /// Format date to short format
  static String formatDateShort(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final recordingDate = DateTime(date.year, date.month, date.day);

    if (recordingDate == today) {
      return 'Today ${DateFormat('HH:mm').format(date)}';
    } else if (recordingDate == yesterday) {
      return 'Yesterday ${DateFormat('HH:mm').format(date)}';
    } else if (now.difference(date).inDays < 7) {
      return DateFormat('EEEE HH:mm').format(date);
    } else {
      return DateFormat('MMM dd, HH:mm').format(date);
    }
  }

  /// Get file extension from path
  static String getFileExtension(String filePath) {
    return filePath.split('.').last.toUpperCase();
  }

  /// Get file name from path
  static String getFileName(String filePath) {
    return filePath.split('/').last;
  }

  /// Calculate estimated file size for recording duration
  /// Based on WAV format: 44.1kHz, 16-bit, mono
  static int estimateFileSize(int durationSeconds) {
    // WAV format: sample rate * bits per sample * channels / 8
    // 44100 * 16 * 1 / 8 = 88200 bytes per second
    const bytesPerSecond = 88200;
    return durationSeconds * bytesPerSecond;
  }

  /// Validate file exists
  static Future<bool> fileExists(String filePath) async {
    try {
      return await File(filePath).exists();
    } catch (e) {
      return false;
    }
  }

  /// Get audio quality description from sample rate
  static String getQualityDescription(int sampleRate) {
    if (sampleRate >= 44100) {
      return 'High Quality';
    } else if (sampleRate >= 22050) {
      return 'Medium Quality';
    } else {
      return 'Low Quality';
    }
  }

  /// Calculate recording bitrate
  static int calculateBitrate(int fileSizeBytes, int durationSeconds) {
    if (durationSeconds == 0) return 0;
    // Convert to kbps
    return (fileSizeBytes * 8) ~/ (durationSeconds * 1000);
  }

  /// Generate unique filename based on timestamp
  static String generateFileName() {
    final timestamp = DateTime.now();
    final formatted = DateFormat('yyyyMMdd_HHmmss').format(timestamp);
    return 'recording_$formatted.wav';
  }

  /// Parse duration from formatted string (MM:SS)
  static int parseDuration(String formatted) {
    try {
      final parts = formatted.split(':');
      if (parts.length == 2) {
        final minutes = int.parse(parts[0]);
        final seconds = int.parse(parts[1]);
        return minutes * 60 + seconds;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  /// Convert amplitude to decibels
  static double amplitudeToDecibels(double amplitude) {
    if (amplitude <= 0) return -160.0;
    return 20 * (amplitude.abs().clamp(0.000001, 1.0)).log() / 2.302585092994046;
  }

  /// Convert decibels to amplitude (0-1 range)
  static double decibelsToAmplitude(double decibels) {
    return (decibels / 20.0).exp() / 2.718281828459045;
  }

  /// Normalize amplitude to 0-1 range
  static double normalizeAmplitude(double amplitude, {double min = -160.0, double max = 0.0}) {
    if (amplitude <= min) return 0.0;
    if (amplitude >= max) return 1.0;
    return (amplitude - min) / (max - min);
  }
}

extension on double {
  double log() {
    return (this).log();
  }

  double exp() {
    return (this).exp();
  }
}
