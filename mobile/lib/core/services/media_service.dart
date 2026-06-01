import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../config/app_config.dart';
import '../network/dio_client.dart';

/// Handles picking images and uploading them via multipart.
/// Uses byte streams (not file paths) so it works on web as well as mobile.
class MediaService {
  MediaService(this._dio);
  final Dio _dio;
  final _picker = ImagePicker();

  Future<List<XFile>> pickImages({bool multiple = true}) async {
    if (multiple) return _picker.pickMultiImage(imageQuality: 80);
    final one = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    return one == null ? <XFile>[] : [one];
  }

  Future<MultipartFile> _toPart(XFile file) async {
    final bytes = await file.readAsBytes();
    return MultipartFile.fromBytes(bytes, filename: file.name);
  }

  /// Generic upload → returns the public URL. (POST /upload, field "file")
  Future<String> uploadSingle(XFile file) async {
    if (AppConfig.useMockData) return file.path; // local preview only
    final form = FormData()..files.add(MapEntry('file', await _toPart(file)));
    final res = await _dio.post('/upload', data: form);
    return res.data['data']['url'] as String;
  }

  /// Upload images directly onto a property. (POST /properties/:id/images, field "images")
  Future<List<String>> uploadToProperty(String propertyId, List<XFile> files) async {
    if (AppConfig.useMockData || files.isEmpty) return const [];
    final form = FormData();
    for (final f in files) {
      form.files.add(MapEntry('images', await _toPart(f)));
    }
    final res = await _dio.post('/properties/$propertyId/images', data: form);
    final list = (res.data['data'] as List).cast<Map<String, dynamic>>();
    return list.map((e) => e['url'] as String).toList();
  }
}

final mediaServiceProvider = Provider<MediaService>(
  (ref) => MediaService(ref.watch(dioProvider)),
);
