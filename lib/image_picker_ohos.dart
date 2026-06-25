import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:flutter/services.dart';

/// HarmonyOS NEXT implementation of ImagePickerPlatform.
class ImagePickerOhos extends ImagePickerPlatform {
  /// Method channel for communication with native layer.
  static const MethodChannel _channel = MethodChannel('plugins.flutter.io/image_picker');

  /// Registers this class as the default instance of [ImagePickerPlatform].
  static void registerWith() {
    ImagePickerPlatform.instance = ImagePickerOhos();
  }

  @override
  Future<XFile?> getImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    final String? path = await _channel.invokeMethod<String>(
      'pickImage',
      <String, dynamic>{
        'source': source.index,
        'maxWidth': maxWidth,
        'maxHeight': maxHeight,
        'imageQuality': imageQuality,
        'cameraDevice': preferredCameraDevice.index,
      },
    );

    if (path == null) return null;
    return XFile(path);
  }

  @override
  Future<List<XFile>> getMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    final List<dynamic>? paths = await _channel.invokeMethod<List<dynamic>>(
      'pickMultiImage',
      <String, dynamic>{
        'maxWidth': maxWidth,
        'maxHeight': maxHeight,
        'imageQuality': imageQuality,
        'limit': limit,
      },
    );

    if (paths == null || paths.isEmpty) return [];
    return paths.map((path) => XFile(path as String)).toList();
  }

  @override
  Future<XFile?> getVideo({
    required ImageSource source,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    Duration? maxDuration,
  }) async {
    final String? path = await _channel.invokeMethod<String>(
      'pickVideo',
      <String, dynamic>{
        'source': source.index,
        'cameraDevice': preferredCameraDevice.index,
        'maxDuration': maxDuration?.inSeconds,
      },
    );

    if (path == null) return null;
    return XFile(path);
  }

  @override
  Future<LostData> retrieveLostData() async {
    final Map<String, dynamic>? result = 
        await _channel.invokeMapMethod<String, dynamic>('retrieve');

    if (result == null) {
      return LostData.empty();
    }

    final String? path = result['path'] as String?;
    final String? type = result['type'] as String?;

    if (path != null) {
      if (type == 'image') {
        return LostData(
          type: RetrieveType.image,
          file: PickedFile(path),
        );
      } else if (type == 'video') {
        return LostData(
          type: RetrieveType.video,
          file: PickedFile(path),
        );
      }
    }

    return LostData.empty();
  }
}
