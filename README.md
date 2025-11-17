# Mivi Bluetooth Recorder

A complete Flutter app for recording audio from Bluetooth earbuds (specifically Mivi brand) with real-time waveform visualization and comprehensive audio management.

## Features

### Core Functionality
- **Bluetooth Audio Recording**: Record audio directly from Bluetooth earbuds using SCO (Synchronous Connection-Oriented) connection
- **Real-time Waveform**: Live audio visualization during recording
- **High-Quality WAV Files**: Save recordings in uncompressed WAV format (44.1kHz, 16-bit, mono)
- **Recording Management**: View, play, delete, and share recordings
- **Material Design 3 UI**: Modern, clean interface with dark mode support

### Technical Features
- **Android Version Support**: Android 7.0+ (API 24-34)
- **Smart Permissions**: Automatic permission handling for different Android versions
- **Local Storage**: Fast Hive database for recording metadata
- **State Management**: Riverpod for reactive state management
- **Audio Playback**: Built-in audio player with progress tracking

## Screenshots

(Home Screen with Record Button and Waveform Visualizer)
(Recordings List with Playback Controls)
(Settings Screen with Storage Info)

## Installation

### Prerequisites
- Flutter SDK 3.0+
- Android Studio or VS Code with Flutter extensions
- Android device or emulator (API 24+)
- Bluetooth earbuds (Mivi recommended)

### Setup Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/mivi-bluetooth-recorder.git
   cd mivi-bluetooth-recorder
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters** (if needed)
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── main.dart                           # App entry point
├── core/
│   ├── permissions/
│   │   └── permission_handler.dart     # Multi-version permission handling
│   └── utils/
│       └── audio_utils.dart            # Audio utility functions
├── data/
│   ├── models/
│   │   ├── recording_model.dart        # Recording data model with Hive
│   │   └── recording_model.g.dart      # Generated Hive adapter
│   ├── services/
│   │   ├── audio_recording_service.dart # Audio recording with Bluetooth SCO
│   │   ├── bluetooth_service.dart       # Bluetooth connection management
│   │   └── storage_service.dart         # Hive database operations
│   └── repositories/
│       └── recording_repository.dart    # Business logic layer
├── presentation/
│   ├── providers/
│   │   └── recording_provider.dart      # Riverpod state management
│   ├── screens/
│   │   ├── home_screen.dart             # Main recording screen
│   │   ├── recordings_list_screen.dart  # List of recordings
│   │   └── settings_screen.dart         # App settings
│   └── widgets/
│       ├── audio_visualizer.dart        # Real-time waveform widget
│       ├── record_button.dart           # Animated record button
│       └── recording_item.dart          # Recording card widget
```

## Key Implementation Details

### Bluetooth Audio Recording

The app uses Bluetooth SCO (Synchronous Connection-Oriented) to route audio input from Bluetooth earbuds:

```dart
// 1. Establish Bluetooth SCO connection
await bluetoothService.startBluetoothSco();

// 2. Configure audio recording
const config = RecordConfig(
  encoder: AudioEncoder.wav,
  sampleRate: 44100,
  bitRate: 128000,
  numChannels: 1,
);

// 3. Start recording (audio is routed through Bluetooth)
await recorder.start(config, path: filePath);
```

**Important**: The system automatically routes audio from the Bluetooth device when SCO is active.

### Permission Handling

The app handles different Android versions automatically:

- **Android 7-11 (API 24-30)**: RECORD_AUDIO, BLUETOOTH, BLUETOOTH_ADMIN, WRITE_EXTERNAL_STORAGE
- **Android 12+ (API 31+)**: RECORD_AUDIO, BLUETOOTH_CONNECT
- **Android 13+ (API 33+)**: RECORD_AUDIO, BLUETOOTH_CONNECT, READ_MEDIA_AUDIO

### Real-time Waveform

Audio amplitude is monitored every 100ms and visualized:

```dart
Timer.periodic(const Duration(milliseconds: 100), (timer) async {
  final amplitude = await recorder.getAmplitude();
  final normalized = (amplitude.current + 160.0) / 160.0;
  amplitudeController.add(normalized.clamp(0.0, 1.0));
});
```

## Android Configuration

### Required Permissions (AndroidManifest.xml)

```xml
<!-- Always required -->
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />

<!-- Bluetooth (Android 12+) -->
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
<uses-permission android:name="android.permission.BLUETOOTH_SCAN" />

<!-- Media (Android 13+) -->
<uses-permission android:name="android.permission.READ_MEDIA_AUDIO" />

<!-- Foreground service -->
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MICROPHONE" />
```

### Build Configuration (build.gradle)

```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        minSdkVersion 24
        targetSdkVersion 34
    }
}
```

## Usage

### Recording Audio

1. **Connect Bluetooth Earbuds**: Pair and connect your Mivi earbuds to your phone
2. **Open App**: The app will detect the Bluetooth connection
3. **Grant Permissions**: Allow microphone and Bluetooth permissions when prompted
4. **Start Recording**: Tap the large green record button
5. **Stop Recording**: Tap the red stop button to save

### Managing Recordings

- **Play**: Tap on any recording card to play/pause
- **Delete**: Tap the delete icon and confirm
- **Share**: Tap the share icon to share the WAV file
- **Search**: Use the search bar to find specific recordings

### Settings

- View storage usage and recording count
- Check permission status
- View Bluetooth connection info
- See audio quality settings

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| flutter_riverpod | ^2.4.9 | State management |
| record | ^5.0.4 | Audio recording |
| just_audio | ^0.9.36 | Audio playback |
| permission_handler | ^11.1.0 | Runtime permissions |
| hive | ^2.2.3 | Local database |
| hive_flutter | ^1.1.0 | Hive Flutter integration |
| path_provider | ^2.1.1 | File system access |
| intl | ^0.18.1 | Date/time formatting |
| uuid | ^4.2.2 | Unique ID generation |
| share_plus | ^7.2.1 | File sharing |

## Native Platform Code (Optional Enhancement)

For full Bluetooth SCO functionality, implement native Android code:

Create `android/app/src/main/kotlin/com/mivi/bluetooth_recorder/BluetoothPlugin.kt`:

```kotlin
class BluetoothPlugin(private val activity: Activity) : MethodCallHandler {
    private val audioManager = activity.getSystemService(Context.AUDIO_SERVICE) as AudioManager

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "startSco" -> {
                audioManager.startBluetoothSco()
                audioManager.isBluetoothScoOn = true
                result.success(true)
            }
            "stopSco" -> {
                audioManager.stopBluetoothSco()
                audioManager.isBluetoothScoOn = false
                result.success(null)
            }
            "isHeadsetConnected" -> {
                val connected = audioManager.isBluetoothScoAvailableOffCall
                result.success(connected)
            }
            "getDeviceName" -> {
                // Get connected Bluetooth device name
                val bluetoothAdapter = BluetoothAdapter.getDefaultAdapter()
                val devices = bluetoothAdapter.bondedDevices
                val audioDevice = devices.find { it.type == BluetoothDevice.DEVICE_TYPE_CLASSIC }
                result.success(audioDevice?.name)
            }
        }
    }
}
```

Register in `MainActivity.kt`:

```kotlin
override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bluetooth_recorder/bluetooth")
        .setMethodCallHandler(BluetoothPlugin(this))
}
```

## Troubleshooting

### Recording from Phone Mic Instead of Bluetooth

**Solution**: Ensure Bluetooth SCO connection is established before recording:
- Check Bluetooth is paired and connected
- Verify Bluetooth permissions are granted
- Restart the app if connection fails

### Permissions Denied

**Solution**: Open Settings and manually grant permissions:
1. Go to App Settings > Permissions
2. Enable Microphone, Bluetooth, and Files/Media

### Low Audio Quality

**Solution**: Check recording settings:
- Ensure using WAV format (not compressed)
- Verify sample rate is 44.1kHz
- Check Bluetooth codec in phone settings

### App Crashes on Start

**Solution**:
1. Clear app data and cache
2. Reinstall the app
3. Check Android version compatibility (24+)

## Future Enhancements

- [ ] Cloud backup integration
- [ ] Audio editing features (trim, merge)
- [ ] Multiple audio formats (MP3, M4A)
- [ ] Recording categories/tags
- [ ] Export to different formats
- [ ] Voice-activated recording
- [ ] Noise cancellation
- [ ] Transcription service integration

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Mivi for quality Bluetooth earbuds
- Flutter team for the amazing framework
- Contributors to the packages used in this project

## Support

For issues, questions, or suggestions:
- Open an issue on GitHub
- Email: support@example.com
- Discord: [Join our server]

---

**Built with Flutter** 💙
