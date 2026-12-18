// SPDX-License-Identifier: EUPL-1.2

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Contract for copying, checking, and safely deleting locally stored media attachments
/// (`01-ARCHITECTURE-TECHNIQUE.md` section 2 — `core/storage/`).
abstract interface class LocalMediaStorage {
  /// Copies the image file at [sourcePath] into the application's private media
  /// storage directory and returns the resulting absolute path.
  ///
  /// Throws a [FileSystemException] when [sourcePath] does not exist.
  Future<String> copyImageToStorage(
    String sourcePath, {
    String subdirectory = 'events',
  });

  /// Deletes a previously stored image at [storedPath] if and only if it resides
  /// inside the managed media storage directory.
  ///
  /// Returns `true` when the file existed and was deleted, `false` otherwise.
  Future<bool> deleteImage(String storedPath);

  /// Returns whether a stored file currently exists on disk at [storedPath].
  Future<bool> exists(String storedPath);

  /// Removes any files inside the managed media directory (or [subdirectory])
  /// whose canonical paths are not contained in [referencedPaths].
  ///
  /// Returns the number of deleted files.
  Future<int> cleanupOrphanedImages(
    Set<String> referencedPaths, {
    String? subdirectory,
  });
}

/// Callback resolving the root directory under which Ok-Agenda stores private media.
typedef MediaRootDirectoryProvider = Future<Directory> Function();

/// File-system backed [LocalMediaStorage] storing images under
/// `<appDocumentsDir>/ok_agenda_media/<subdirectory>/<uuid><ext>`.
final class FileLocalMediaStorage implements LocalMediaStorage {
  FileLocalMediaStorage({
    MediaRootDirectoryProvider? rootDirectoryProvider,
    Uuid? uuid,
  }) : _rootDirectoryProvider =
           rootDirectoryProvider ?? getApplicationDocumentsDirectory,
       _uuid = uuid ?? const Uuid();

  static const String mediaFolderName = 'ok_agenda_media';

  static const Set<String> _allowedExtensions = <String>{
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.gif',
    '.heic',
    '.heif',
    '.bmp',
  };

  final MediaRootDirectoryProvider _rootDirectoryProvider;
  final Uuid _uuid;

  Future<Directory> _resolveMediaRoot() async {
    final baseDir = await _rootDirectoryProvider();
    final mediaDir = Directory(p.join(baseDir.path, mediaFolderName));
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }
    return mediaDir;
  }

  String _sanitizeExtension(String sourcePath) {
    final ext = p.extension(sourcePath).trim().toLowerCase();
    if (_allowedExtensions.contains(ext)) {
      return ext;
    }
    return '.jpg';
  }

  String _sanitizeSubdirectory(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    return cleaned.isEmpty ? 'general' : cleaned;
  }

  @override
  Future<String> copyImageToStorage(
    String sourcePath, {
    String subdirectory = 'events',
  }) async {
    final trimmed = sourcePath.trim();
    if (trimmed.isEmpty) {
      throw const FileSystemException('Source image path is empty');
    }
    final sourceFile = File(trimmed);
    if (!await sourceFile.exists()) {
      throw FileSystemException('Source image does not exist', trimmed);
    }

    final mediaRoot = await _resolveMediaRoot();
    final safeSubdir = _sanitizeSubdirectory(subdirectory);
    final targetDir = Directory(p.join(mediaRoot.path, safeSubdir));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final extension = _sanitizeExtension(trimmed);
    final fileName = '${_uuid.v4()}$extension';
    final destinationPath = p.normalize(p.join(targetDir.path, fileName));
    final copied = await sourceFile.copy(destinationPath);
    return p.normalize(copied.path);
  }

  @override
  Future<bool> deleteImage(String storedPath) async {
    final trimmed = storedPath.trim();
    if (trimmed.isEmpty) {
      return false;
    }

    final mediaRoot = await _resolveMediaRoot();
    final canonicalRoot = p.normalize(mediaRoot.absolute.path);
    final canonicalTarget = p.normalize(File(trimmed).absolute.path);

    // Security guardrail: never delete files outside our managed media root.
    if (!p.isWithin(canonicalRoot, canonicalTarget)) {
      return false;
    }

    final file = File(canonicalTarget);
    if (!await file.exists()) {
      return false;
    }
    try {
      await file.delete();
      return true;
    } on FileSystemException {
      return false;
    }
  }

  @override
  Future<bool> exists(String storedPath) async {
    final trimmed = storedPath.trim();
    if (trimmed.isEmpty) {
      return false;
    }
    return File(trimmed).exists();
  }

  @override
  Future<int> cleanupOrphanedImages(
    Set<String> referencedPaths, {
    String? subdirectory,
  }) async {
    final mediaRoot = await _resolveMediaRoot();
    final targetDir = subdirectory == null
        ? mediaRoot
        : Directory(
            p.join(mediaRoot.path, _sanitizeSubdirectory(subdirectory)),
          );
    if (!await targetDir.exists()) {
      return 0;
    }

    final normalizedRefs = referencedPaths
        .where((path) => path.trim().isNotEmpty)
        .map((path) => p.normalize(File(path).absolute.path))
        .toSet();

    var deletedCount = 0;
    await for (final entity in targetDir.list(
      recursive: true,
      followLinks: false,
    )) {
      if (entity is! File) {
        continue;
      }
      final canonical = p.normalize(entity.absolute.path);
      if (!normalizedRefs.contains(canonical)) {
        try {
          await entity.delete();
          deletedCount++;
        } on FileSystemException {
          // Ignore races with concurrent file deletion.
        }
      }
    }
    return deletedCount;
  }
}
