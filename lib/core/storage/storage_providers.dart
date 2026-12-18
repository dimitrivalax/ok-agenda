// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/storage/image_picker_gateway.dart';
import 'package:ok_agenda/core/storage/local_media_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'storage_providers.g.dart';

/// Provides the private local media storage adapter (`core/storage/`).
@Riverpod(keepAlive: true)
LocalMediaStorage localMediaStorage(Ref ref) => FileLocalMediaStorage();

/// Provides the isolated image picker gateway (`image_picker`).
@Riverpod(keepAlive: true)
ImagePickerGateway imagePickerGateway(Ref ref) => DeviceImagePickerGateway();
