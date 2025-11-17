import 'dart:io';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../models/recording_model.dart';

/// Service for managing local storage of recordings using Hive
///
/// Hive is a lightweight and fast key-value database for Flutter
/// Perfect for storing recording metadata locally
class StorageService {
  static const String _recordingsBoxName = 'recordings';
  Box<RecordingModel>? _recordingsBox;

  /// Initialize Hive and open the recordings box
  Future<void> initialize() async {
    try {
      // Get application directory for Hive
      final directory = await getApplicationDocumentsDirectory();
      Hive.init(directory.path);

      // Register adapter if not already registered
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(RecordingModelAdapter());
      }

      // Open the recordings box
      _recordingsBox = await Hive.openBox<RecordingModel>(_recordingsBoxName);

      print('Hive initialized successfully');
    } catch (e) {
      print('Error initializing Hive: $e');
      rethrow;
    }
  }

  /// Save a recording to the database
  Future<void> saveRecording(RecordingModel recording) async {
    try {
      if (_recordingsBox == null) {
        throw Exception('Storage not initialized. Call initialize() first.');
      }

      await _recordingsBox!.put(recording.id, recording);
      print('Recording saved: ${recording.id}');
    } catch (e) {
      print('Error saving recording: $e');
      rethrow;
    }
  }

  /// Get all recordings, sorted by date (newest first)
  List<RecordingModel> getAllRecordings() {
    try {
      if (_recordingsBox == null) {
        throw Exception('Storage not initialized. Call initialize() first.');
      }

      final recordings = _recordingsBox!.values.toList();

      // Sort by date, newest first
      recordings.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return recordings;
    } catch (e) {
      print('Error getting recordings: $e');
      return [];
    }
  }

  /// Get a specific recording by ID
  RecordingModel? getRecording(String id) {
    try {
      if (_recordingsBox == null) {
        throw Exception('Storage not initialized. Call initialize() first.');
      }

      return _recordingsBox!.get(id);
    } catch (e) {
      print('Error getting recording: $e');
      return null;
    }
  }

  /// Update a recording
  Future<void> updateRecording(RecordingModel recording) async {
    try {
      if (_recordingsBox == null) {
        throw Exception('Storage not initialized. Call initialize() first.');
      }

      await _recordingsBox!.put(recording.id, recording);
      print('Recording updated: ${recording.id}');
    } catch (e) {
      print('Error updating recording: $e');
      rethrow;
    }
  }

  /// Delete a recording from database
  Future<void> deleteRecording(String id) async {
    try {
      if (_recordingsBox == null) {
        throw Exception('Storage not initialized. Call initialize() first.');
      }

      await _recordingsBox!.delete(id);
      print('Recording deleted from database: $id');
    } catch (e) {
      print('Error deleting recording: $e');
      rethrow;
    }
  }

  /// Delete recording file and database entry
  Future<void> deleteRecordingCompletely(String id) async {
    try {
      final recording = getRecording(id);
      if (recording == null) {
        print('Recording not found: $id');
        return;
      }

      // Delete the file
      final file = File(recording.filePath);
      if (await file.exists()) {
        await file.delete();
        print('Recording file deleted: ${recording.filePath}');
      }

      // Delete from database
      await deleteRecording(id);
    } catch (e) {
      print('Error deleting recording completely: $e');
      rethrow;
    }
  }

  /// Get total storage used by recordings
  Future<int> getTotalStorageUsed() async {
    try {
      final recordings = getAllRecordings();
      int totalSize = 0;

      for (final recording in recordings) {
        totalSize += recording.fileSizeInBytes;
      }

      return totalSize;
    } catch (e) {
      print('Error calculating total storage: $e');
      return 0;
    }
  }

  /// Get number of recordings
  int getRecordingCount() {
    try {
      if (_recordingsBox == null) {
        return 0;
      }

      return _recordingsBox!.length;
    } catch (e) {
      print('Error getting recording count: $e');
      return 0;
    }
  }

  /// Search recordings by name
  List<RecordingModel> searchRecordings(String query) {
    try {
      final recordings = getAllRecordings();

      if (query.isEmpty) {
        return recordings;
      }

      return recordings.where((recording) {
        return recording.fileName.toLowerCase().contains(query.toLowerCase());
      }).toList();
    } catch (e) {
      print('Error searching recordings: $e');
      return [];
    }
  }

  /// Get recordings within a date range
  List<RecordingModel> getRecordingsByDateRange(DateTime start, DateTime end) {
    try {
      final recordings = getAllRecordings();

      return recordings.where((recording) {
        return recording.createdAt.isAfter(start) &&
            recording.createdAt.isBefore(end);
      }).toList();
    } catch (e) {
      print('Error getting recordings by date range: $e');
      return [];
    }
  }

  /// Clear all recordings (use with caution!)
  Future<void> clearAllRecordings() async {
    try {
      if (_recordingsBox == null) {
        throw Exception('Storage not initialized. Call initialize() first.');
      }

      // Delete all files
      final recordings = getAllRecordings();
      for (final recording in recordings) {
        final file = File(recording.filePath);
        if (await file.exists()) {
          await file.delete();
        }
      }

      // Clear database
      await _recordingsBox!.clear();
      print('All recordings cleared');
    } catch (e) {
      print('Error clearing recordings: $e');
      rethrow;
    }
  }

  /// Close the database
  Future<void> close() async {
    try {
      await _recordingsBox?.close();
      print('Storage closed');
    } catch (e) {
      print('Error closing storage: $e');
    }
  }
}
