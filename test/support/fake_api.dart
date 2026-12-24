import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// API falsa: responde em memória e registra as requisições recebidas.
class FakeApi {
  FakeApi(this._respond);

  final FutureOr<http.Response> Function(http.Request request) _respond;

  final requests = <http.Request>[];

  /// Requisições de escrita no formato `POST /rota/`, na ordem recebida.
  List<String> get writes => [
        for (final request in requests)
          if (request.method != 'GET') '${request.method} ${request.url.path}',
      ];

  http.Request _lastWrite(String path) =>
      requests.lastWhere((r) => r.method != 'GET' && r.url.path == path);

  /// Corpo da última escrita em [path].
  Map<String, dynamic> bodyOf(String path) => _bodyOf(_lastWrite(path));

  /// Campos de texto do último upload (`multipart/form-data`) em [path].
  Map<String, String> uploadFieldsOf(String path) => {
        for (final field in RegExp(r'name="(\w+)"\r\n\r\n(.*)\r\n')
            .allMatches(latin1.decode(_lastWrite(path).bodyBytes)))
          field[1]!: field[2]!,
      };

  /// Executa [body] com todo o tráfego do `ApiClient` desviado para cá.
  Future<T> run<T>(Future<T> Function() body) {
    FlutterSecureStorage.setMockInitialValues({});
    return http.runWithClient(
      body,
      () => MockClient((request) async {
        requests.add(request);
        return _respond(request);
      }),
    );
  }
}

http.Response jsonResponse(Object body, {int status = 200}) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// Criação bem-sucedida: devolve o corpo recebido com um [id].
http.Response createdResponse(http.Request request, int? id) =>
    jsonResponse({..._bodyOf(request), 'id': id}, status: 201);

/// Upload bem-sucedido: URLs das três variantes da imagem.
http.Response uploadResponse() => jsonResponse({
      'url_small': 'https://cdn.exemplo.org/small.webp',
      'url_medium': 'https://cdn.exemplo.org/medium.webp',
      'url_large': 'https://cdn.exemplo.org/large.webp',
    }, status: 201);

Map<String, dynamic> _bodyOf(http.Request request) =>
    jsonDecode(request.body) as Map<String, dynamic>;

/// Página de listagem da API (`{data, total}`), respeitando `page` e `take`.
http.Response pageResponse(http.Request request, List<Object> items) {
  final page = int.parse(request.url.queryParameters['page'] ?? '1');
  final take = int.parse(request.url.queryParameters['take'] ?? '10');
  return jsonResponse({
    'total': items.length,
    'data': items.skip((page - 1) * take).take(take).toList(),
  });
}
