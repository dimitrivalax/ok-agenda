// SPDX-License-Identifier: EUPL-1.2

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/storage/local_media_storage.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempRoot;
  late Directory appDocsDir;
  late Directory externalDir;
  late FileLocalMediaStorage storage;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('ok_agenda_media_test_');
    appDocsDir = Directory(p.join(tempRoot.path, 'app_docs'));
    externalDir = Directory(p.join(tempRoot.path, 'external'));
    await appDocsDir.create(recursive: true);
    await externalDir.create(recursive: true);
    storage = FileLocalMediaStorage(
      rootDirectoryProvider: () async => appDocsDir,
    );
  });

  tearDown(() async {
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  group('FileLocalMediaStorage', () {
    test(
      'copies image into managed subdirectory preserving extension and bytes',
      () async {
        final source = File(p.join(externalDir.path, 'photo.PNG'));
        final payload = <int>[137, 80, 78, 71, 13, 10, 26, 10, 1, 2, 3, 4];
        await source.writeAsBytes(payload);

        final storedPath = await storage.copyImageToStorage(
          source.path,
          subdirectory: 'events',
        );

        expect(p.extension(storedPath), '.png');
        expect(
          p.isWithin(
            p.join(
              appDocsDir.path,
              FileLocalMediaStorage.mediaFolderName,
              'events',
            ),
            storedPath,
          ),
          isTrue,
        );
        expect(await storage.exists(storedPath), isTrue);
        expect(await File(storedPath).readAsBytes(), payload);
        // Original source file remains untouched.
        expect(await source.exists(), isTrue);
      },
    );

    test('falls back to .jpg for unrecognized extensions and throws on missing source', () async {
      final weirdSource = File(p.join(externalDir.path, 'image.unknownext'));
      await weirdSource.writeAsBytes(<int>[1, 2, 3]);

      final storedPath = await storage.copyImageToStorage(weirdSource.path);
      expect(p.extension(storedPath), '.jpg');

      expect(
        () =>
            storage.copyImageToStorage(p.join(externalDir.path, 'missing.jpg')),
        throwsA(isA<FileSystemException>()),
      );
      expect(
        () => storage.copyImageToStorage('   '),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('deletes managed image cleanly and refuses to delete files outside storage root', () async {
      final source = File(p.join(externalDir.path, 'outside.jpg'));
      await source.writeAsBytes(<int>[9, 8, 7]);

      final storedPath = await storage.copyImageToStorage(source.path);
      expect(await storage.deleteImage(storedPath), isTrue);
      expect(await storage.exists(storedPath), isFalse);
      // Second delete returns false without throwing.
      expect(await storage.deleteImage(storedPath), isFalse);

      // Guardrail: external file MUST NOT be deleted.
      expect(await storage.deleteImage(source.path), isFalse);
      expect(await source.exists(), isTrue);
    });

    test('cleanupOrphanedImages removes unreferenced files while keeping referenced ones', () async {
      final srcA = File(p.join(externalDir.path, 'a.jpg'))
        ..writeAsBytesSync(<int>[1]);
      final srcB = File(p.join(externalDir.path, 'b.jpg'))
        ..writeAsBytesSync(<int>[2]);
      final srcC = File(p.join(externalDir.path, 'c.jpg'))
        ..writeAsBytesSync(<int>[3]);

      final storedA = await storage.copyImageToStorage(
        srcA.path,
        subdirectory: 'events',
      );
      final storedB = await storage.copyImageToStorage(
        srcB.path,
        subdirectory: 'events',
      );
      final storedC = await storage.copyImageToStorage(
        srcC.path,
        subdirectory: 'notes',
      );

      final removed = await storage.cleanupOrphanedImages(<String>{
        storedA,
      }, subdirectory: 'events');

      expect(removed, 1);
      expect(await storage.exists(storedA), isTrue);
      expect(await storage.exists(storedB), isFalse);
      // Other subdirectory is untouched when subdirectory is scoped.
      expect(await storage.exists(storedC), isTrue);
    });
  });
}
