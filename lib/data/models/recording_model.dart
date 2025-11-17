import 'package:hive/hive.dart';

part 'recording_model.g.dart';

/// Model representing an audio recording with metadata
/// Stored in Hive local database for persistence
@HiveType(typeId: 0)
class RecordingModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String fileName;

  @HiveField(2)
  final String filePath;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  final int durationInSeconds;

  @HiveField(5)
  final int fileSizeInBytes;

  @HiveField(6)
  final String format; // WAV, MP3, etc.

  @HiveField(7)
  final int sampleRate;

  @HiveField(8)
  final String? bluetoothDeviceName;

  @HiveField(9)
  final bool isFromBluetooth;

  RecordingModel({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.createdAt,
    required this.durationInSeconds,
    required this.fileSizeInBytes,
    this.format = 'WAV',
    this.sampleRate = 44100,
    this.bluetoothDeviceName,
    this.isFromBluetooth = false,
  });

  /// Get formatted duration (MM:SS)
  String get formattedDuration {
    final minutes = (durationInSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (durationInSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Get formatted file size (KB, MB)
  String get formattedFileSize {
    if (fileSizeInBytes < 1024) {
      return '$fileSizeInBytes B';
    } else if (fileSizeInBytes < 1024 * 1024) {
      return '${(fileSizeInBytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(fileSizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  /// Get formatted date
  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year} ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  /// Copy with method for updating fields
  RecordingModel copyWith({
    String? id,
    String? fileName,
    String? filePath,
    DateTime? createdAt,
    int? durationInSeconds,
    int? fileSizeInBytes,
    String? format,
    int? sampleRate,
    String? bluetoothDeviceName,
    bool? isFromBluetooth,
  }) {
    return RecordingModel(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      createdAt: createdAt ?? this.createdAt,
      durationInSeconds: durationInSeconds ?? this.durationInSeconds,
      fileSizeInBytes: fileSizeInBytes ?? this.fileSizeInBytes,
      format: format ?? this.format,
      sampleRate: sampleRate ?? this.sampleRate,
      bluetoothDeviceName: bluetoothDeviceName ?? this.bluetoothDeviceName,
      isFromBluetooth: isFromBluetooth ?? this.isFromBluetooth,
    );
  }

  @override
  String toString() {
    return 'RecordingModel(id: $id, fileName: $fileName, duration: $formattedDuration, size: $formattedFileSize)';
  }
}
