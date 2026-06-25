import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'image_picker_ohos_method_channel.dart';

abstract class ImagePickerOhosPlatform extends PlatformInterface {
  /// Constructs a ImagePickerOhosPlatform.
  ImagePickerOhosPlatform() : super(token: _token);

  static final Object _token = Object();

  static ImagePickerOhosPlatform _instance = MethodChannelImagePickerOhos();

  /// The default instance of [ImagePickerOhosPlatform] to use.
  ///
  /// Defaults to [MethodChannelImagePickerOhos].
  static ImagePickerOhosPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [ImagePickerOhosPlatform] when
  /// they register themselves.
  static set instance(ImagePickerOhosPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
