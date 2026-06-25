import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_ohos/image_picker_ohos.dart';
import 'package:image_picker_ohos/image_picker_ohos_platform_interface.dart';
import 'package:image_picker_ohos/image_picker_ohos_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockImagePickerOhosPlatform
    with MockPlatformInterfaceMixin
    implements ImagePickerOhosPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final ImagePickerOhosPlatform initialPlatform = ImagePickerOhosPlatform.instance;

  test('$MethodChannelImagePickerOhos is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelImagePickerOhos>());
  });

  test('getPlatformVersion', () async {
    ImagePickerOhos imagePickerOhosPlugin = ImagePickerOhos();
    MockImagePickerOhosPlatform fakePlatform = MockImagePickerOhosPlatform();
    ImagePickerOhosPlatform.instance = fakePlatform;

    expect(await imagePickerOhosPlugin.getPlatformVersion(), '42');
  });
}
