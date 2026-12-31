import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../domain/entities/medicine_entity.dart';
import 'medicine_local_data_source.dart';

/// REST API data source. The server is in server/server.dart.
class HttpMedicineDataSource implements MedicineLocalDataSource {
  static const _customUrl = String.fromEnvironment('API_URL');

  static String get _baseUrl {
    if (_customUrl.isNotEmpty) return _customUrl;
    return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8080'
        : 'http://localhost:8080';
  }

  static const _headers = {'Content-Type': 'application/json'};

  Uri _uri([String id = '']) =>
      Uri.parse('$_baseUrl/medicines${id.isEmpty ? '' : '/$id'}');

  Future<http.Response> _send(Future<http.Response> request) async {
    final response = await request.timeout(const Duration(seconds: 8));
    if (response.statusCode >= 300) {
      throw Exception('Server error ${response.statusCode}');
    }
    return response;
  }

  @override
  Future<List<MedicineEntity>> getAll() async {
    final response = await _send(http.get(_uri()));
    return (jsonDecode(response.body) as List)
        .map((json) => MedicineEntity.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> add(MedicineEntity medicine) => _send(
    http.post(_uri(), headers: _headers, body: jsonEncode(medicine.toJson())),
  );

  @override
  Future<void> update(MedicineEntity medicine) => _send(
    http.put(
      _uri(medicine.id),
      headers: _headers,
      body: jsonEncode(medicine.toJson()),
    ),
  );

  @override
  Future<void> delete(String id) => _send(http.delete(_uri(id)));
}
