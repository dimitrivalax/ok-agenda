// SPDX-License-Identifier: EUPL-1.2

import 'package:image_picker/image_picker.dart';

/// Supported media capture sources when attaching an image to an event or note.
enum MediaPickSource { gallery, camera }

/// Gateway isolating the `image_picker` native plugin (`01-ARCHITECTURE-TECHNIQUE.md`).
abstract interface class ImagePickerGateway {
  /// Picks a single image from [source] and returns its temporary file path,
  /// or `null` when the user cancels or permission is unavailable.
  Future<String?> pickImage(MediaPickSource source);
}

/// Production [ImagePickerGateway] backed by `package:image_picker`.
final class DeviceImagePickerGateway implements ImagePickerGateway {
  DeviceImagePickerGateway({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pickImage(MediaPickSource source) async {
    final imageSource = switch (source) {
      MediaPickSource.gallery => ImageSource.gallery,
      MediaPickSource.camera => ImageSource.camera,
    };
    try {
      final picked = await _picker.pickImage(
        source: imageSource,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 85,
      );
      return picked?.path;
    } catch (_) {
      return null;
    }
  }
}
