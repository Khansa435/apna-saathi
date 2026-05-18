import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

/// Process-lifetime singleton wrapping `image_picker` (matches the
/// GemmaService / AsrService pattern).
///
/// This pass: launch the device's system camera app, return the captured
/// photo's file path. No Gemma vision yet — capture + display only.
class CameraService {
  CameraService._();
  static final CameraService instance = CameraService._();

  final ImagePicker _picker = ImagePicker();

  /// Launch the system camera. Returns the captured file path, or null if
  /// the user cancelled or capture failed (caller treats both as "do
  /// nothing"). Fully offline — delegates to the on-device camera app.
  Future<String?> capture() async {
    try {
      final XFile? shot =
          await _picker.pickImage(source: ImageSource.camera);
      if (shot == null) {
        debugPrint('[CameraService] capture cancelled');
        return null;
      }
      debugPrint('[CameraService] captured ${shot.path}');
      return shot.path;
    } catch (e) {
      debugPrint('[CameraService] capture failed: $e');
      return null;
    }
  }
}
