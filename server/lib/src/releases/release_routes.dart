import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../auth/hex.dart';
import '../json_http.dart';
import '../progress/request_errors.dart';
import 'android_release.dart';
import 'release_store.dart';

const androidReleasePath = '/app/android';
const androidApkPath = '/app/android/kokonotsu.apk';
const _versionParameter = 'version';
const _buildParameter = 'build';
const _apkContentType = 'application/vnd.android.package-archive';

/// Le même chemin sert toutes les versions : un cache garderait l'ancienne.
const _noStore = 'no-store';

/// Un APK est une archive zip, qui commence par ces octets (« PK\x03\x04 »).
const _zipSignature = [0x50, 0x4b, 0x03, 0x04];

/// Publication et téléchargement de l'app Android.
class ReleaseRoutes {
  ReleaseRoutes({required this.store, required this.now});

  final ReleaseStore store;
  final DateTime Function() now;

  void register(Router router) {
    router.get(androidReleasePath, _readRelease);
    router.get(androidApkPath, _downloadApk);
    router.put(androidReleasePath, _publishRelease);
  }

  Future<Response> _readRelease(Request request) async {
    final release = await store.readAndroidRelease();
    if (release == null) {
      return _noReleaseResponse();
    }
    return jsonResponse(HttpStatus.ok, release.toJson());
  }

  Future<Response> _downloadApk(Request request) async {
    final release = await store.readAndroidRelease();
    if (release == null) {
      return _noReleaseResponse();
    }
    return Response.ok(
      store.readAndroidApk(),
      headers: {
        HttpHeaders.contentTypeHeader: _apkContentType,
        HttpHeaders.contentLengthHeader: '${release.size}',
        'content-disposition': 'attachment; filename="${release.fileName}"',
        HttpHeaders.cacheControlHeader: _noStore,
      },
    );
  }

  /// Reçoit l'APK dans le corps, avec `?version=0.2.0&build=2`.
  Future<Response> _publishRelease(Request request) {
    Future<Response> handle() async {
      final versionName = _readVersionName(request);
      final buildNumber = _readBuildNumber(request);
      final currentRelease = await store.readAndroidRelease();
      if (currentRelease != null && currentRelease.buildNumber >= buildNumber) {
        return errorResponse(
          HttpStatus.conflict,
          'Build $buildNumber is not newer than the published build '
          '${currentRelease.buildNumber}.',
        );
      }

      final apk = await _readApk(request);
      final hash = await Sha256().hash(apk);
      final release = AndroidRelease(
        versionName: versionName,
        buildNumber: buildNumber,
        publishedAt: now(),
        size: apk.length,
        sha256: toHex(hash.bytes),
      );
      await store.saveAndroidRelease(release, apk);
      return createdResponse(androidReleasePath, release.toJson());
    }

    return respondWithErrors(handle);
  }

  String _readVersionName(Request request) {
    final versionName = request.url.queryParameters[_versionParameter];
    if (versionName == null || versionName.trim().isEmpty) {
      throw const InvalidRequestException(
        'Query parameter "$_versionParameter" is required.',
      );
    }
    return versionName.trim();
  }

  int _readBuildNumber(Request request) {
    final value = request.url.queryParameters[_buildParameter];
    final buildNumber = int.tryParse(value ?? '');
    if (buildNumber == null || buildNumber <= 0) {
      throw const InvalidRequestException(
        'Query parameter "$_buildParameter" must be a positive number.',
      );
    }
    return buildNumber;
  }

  Future<Uint8List> _readApk(Request request) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in request.read()) {
      builder.add(chunk);
    }
    final apk = builder.takeBytes();
    if (!_startsWithZipSignature(apk)) {
      throw const InvalidRequestException('Request body must be an APK file.');
    }
    return apk;
  }

  bool _startsWithZipSignature(List<int> bytes) {
    if (bytes.length < _zipSignature.length) {
      return false;
    }
    for (var index = 0; index < _zipSignature.length; index++) {
      if (bytes[index] != _zipSignature[index]) {
        return false;
      }
    }
    return true;
  }

  Response _noReleaseResponse() {
    return errorResponse(HttpStatus.notFound, 'No Android release yet.');
  }
}
