import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'image_picker_ohos_platform_interface.dart';

/// An implementation of [ImagePickerOhosPlatform] that uses method channels.
class MethodChannelImagePickerOhos extends ImagePickerOhosPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('image_picker_ohos');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
