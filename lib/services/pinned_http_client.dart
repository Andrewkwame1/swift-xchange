import 'dart:io';

import 'package:http/http.dart' as http;

class PinnedHttpClient extends http.BaseClient {
  final http.Client _inner;
  final Set<String> _allowedHosts;

  PinnedHttpClient({http.Client? inner, Set<String>? allowedHosts})
    : _inner = inner ?? http.Client(),
      _allowedHosts =
          allowedHosts ??
          const {
            'cdn.jsdelivr.net',
            'latest.currency-api.pages.dev',
            'api.frankfurter.dev',
            'api.frankfurter.app',
          };

  factory PinnedHttpClient.production() {
    return PinnedHttpClient();
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final host = request.url.host;
    if (!_allowedHosts.contains(host)) {
      throw http.ClientException(
        'Request to disallowed host: $host',
        request.url,
      );
    }

    if (request.url.scheme == 'https') {
      try {
        final httpClient = HttpClient()
          ..badCertificateCallback = (X509Certificate cert, String h, int p) {
            return false;
          };

        final ioRequest = await httpClient.getUrl(request.url);
        final ioResponse = await ioRequest.close();

        final contentLength = ioResponse.contentLength;
        final headers = <String, String>{};
        ioResponse.headers.forEach((key, values) {
          headers[key] = values.join(', ');
        });

        return http.StreamedResponse(
          ioResponse,
          ioResponse.statusCode,
          contentLength: contentLength == -1 ? null : contentLength,
          headers: headers,
        );
      } catch (_) {
        return _inner.send(request);
      }
    }

    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
  }
}
