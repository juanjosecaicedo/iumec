import 'dart:io';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/cache/news_image_cache.dart';

String signed(String name, int signature) =>
    'https://bucket.s3.amazonaws.com/uploads/$name.jpg?X-Amz-Date=2026122$signature&X-Amz-Signature=$signature';

/// Remembers what was downloaded instead of storing it.
class _Files implements BaseCacheManager {
  final stored = <String>{};
  final downloads = <String>[];
  bool fails = false;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getFileFromCache) {
      return Future<FileInfo?>.value(stored.contains(invocation.positionalArguments.first) ? _FileInfo() : null);
    }
    if (invocation.memberName == #downloadFile) {
      if (fails) return Future<FileInfo>.error(const SocketException('offline'));
      final key = invocation.namedArguments[#key] as String;
      stored.add(key);
      downloads.add(key);
      return Future<FileInfo>.value(_FileInfo());
    }
    return super.noSuchMethod(invocation);
  }
}

class _FileInfo implements FileInfo {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Files files;
  setUp(() => NewsImageCache.files = files = _Files());

  test('a picture signed again is the same picture', () {
    expect(NewsImageCache.keyFor(signed('a', 1)), NewsImageCache.keyFor(signed('a', 2)));
    expect(NewsImageCache.keyFor(signed('a', 1)), isNot(NewsImageCache.keyFor(signed('b', 1))));
    expect(NewsImageCache.provider(signed('a', 1)), NewsImageCache.provider(signed('a', 2)));
  });

  test('each picture is downloaded once', () async {
    await NewsImageCache.warm([signed('a', 1), null, '', signed('b', 1)]);
    await NewsImageCache.warm([signed('a', 2), signed('c', 1)]);
    expect(files.downloads.map((k) => k.split('/').last), ['a.jpg', 'b.jpg', 'c.jpg']);
  });

  test('one that failed is tried again later', () async {
    files.fails = true;
    await NewsImageCache.warm([signed('a', 1)]);
    files.fails = false;
    await NewsImageCache.warm([signed('a', 1)]);
    expect(files.downloads, hasLength(1));
  });

  test('the post is decoded at its width and the viewer gets the original', () {
    final post = NewsImageCache.provider(signed('a', 1), width: 1080);
    expect(post, isA<ResizeImage>().having((r) => r.width, 'width', 1080));
    expect((post as ResizeImage).imageProvider, NewsImageCache.provider(signed('a', 1)));
  });
}
