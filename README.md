# image_picker_ohos

[![pub package](https://img.shields.io/pub/v/image_picker_ohos.svg)](https://pub.dev/packages/image_picker_ohos)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

HarmonyOS NEXT implementation of Flutter's [image_picker](https://pub.dev/packages/image_picker) plugin.

## Features

- ✅ Pick image from gallery (single)
- ✅ Pick multiple images from gallery
- ✅ Pick video from gallery
- ⚠️ Camera capture (coming soon)

## Requirements

- HarmonyOS NEXT (API 12+)
- Flutter for HarmonyOS (3.24.0+)
- DevEco Studio 5.0+

## Installation

```yaml
dependencies:
  image_picker_ohos:
    git:
      url: https://github.com/ramonouyang/image_picker_ohos.git
      ref: main
```

## Usage

The plugin implements `ImagePickerPlatform`, so it works transparently with the `image_picker` API:

```dart
import 'package:image_picker/image_picker.dart';

// Pick single image from gallery
final XFile? image = await ImagePicker().pickImage(
  source: ImageSource.gallery,
);

// Pick multiple images
final List<XFile> images = await ImagePicker().pickMultiImage(
  limit: 10,
);

// Pick video
final XFile? video = await ImagePicker().pickVideo(
  source: ImageSource.gallery,
);
```

## Platform-Specific Notes

### File Caching

HarmonyOS uses content URIs for media files. This plugin automatically copies selected files to the app's cache directory and returns local file paths for compatibility with other plugins.

### Camera Support

Camera capture is not yet fully implemented. Use gallery selection for now.

## Architecture

```
image_picker_ohos/
├── lib/
│   └── image_picker_ohos.dart          # Dart implementation
├── ohos/
│   └── src/main/ets/
│       └── components/plugin/
│           └── ImagePickerOhosPlugin.ets  # ArkTS native layer
└── example/
    └── lib/main.dart                      # Example app
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
