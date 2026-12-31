// MediCare REST API. Run from the project folder: dart run server/server.dart
import 'dart:convert';
import 'dart:io';

final _file = File.fromUri(Platform.script.resolve('medicines.json'));

Future<void> main() async {
  final medicines = _file.existsSync()
      ? (jsonDecode(_file.readAsStringSync()) as List)
            .cast<Map<String, dynamic>>()
      : <Map<String, dynamic>>[];
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
  print('MediCare API running on http://localhost:8080/medicines');

  await for (final request in server) {
    final response = request.response;
    response.headers
      ..contentType = ContentType.json
      ..add('Access-Control-Allow-Origin', '*')
      ..add('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS')
      ..add('Access-Control-Allow-Headers', 'Content-Type');
    try {
      final path = request.uri.pathSegments;
      if (request.method == 'OPTIONS') {
        response.statusCode = HttpStatus.noContent;
      } else if (path.isEmpty || path.first != 'medicines') {
        response.statusCode = HttpStatus.notFound;
      } else if (request.method == 'GET' && path.length == 1) {
        response.write(jsonEncode(medicines));
      } else if (request.method == 'POST' && path.length == 1) {
        final body = jsonDecode(
          await utf8.decoder.bind(request).join(),
        ) as Map<String, dynamic>;
        if ('${body['name'] ?? ''}'.trim().isEmpty ||
            '${body['dose'] ?? ''}'.trim().isEmpty) {
          response.statusCode = HttpStatus.badRequest;
        } else {
          body['id'] = DateTime.now().microsecondsSinceEpoch.toString();
          medicines.add(body);
          _file.writeAsStringSync(jsonEncode(medicines));
          response.statusCode = HttpStatus.created;
          response.write(jsonEncode(body));
        }
      } else if ((request.method == 'PUT' || request.method == 'DELETE') &&
          path.length == 2) {
        final index = medicines.indexWhere((m) => m['id'] == path[1]);
        if (index < 0) {
          response.statusCode = HttpStatus.notFound;
        } else {
          if (request.method == 'DELETE') {
            medicines.removeAt(index);
          } else {
            final body = jsonDecode(
              await utf8.decoder.bind(request).join(),
            ) as Map<String, dynamic>;
            medicines[index] = {...body, 'id': path[1]};
          }
          _file.writeAsStringSync(jsonEncode(medicines));
          response.write('{}');
        }
      } else {
        response.statusCode = HttpStatus.methodNotAllowed;
      }
    } catch (error) {
      print('Request failed: $error');
      response.statusCode = HttpStatus.badRequest;
    }
    print('${request.method} ${request.uri.path} -> ${response.statusCode}');
    await response.close();
  }
}
