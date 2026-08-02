import 'dart:io';

import 'package:http/http.dart' as http;

/// Transport hardening for all outbound rate requests.
///
/// WHAT THIS ACTUALLY DOES:
///   * Refuses any request to a host outside the allowlist, before a socket
///     is opened.
///   * Rejects TLS connections presenting an invalid certificate chain.
///
/// WHAT THE NAME IMPLIES BUT THIS DOES NOT DO:
///   * It does not pin a certificate or public key. There is no fingerprint
///     comparison anywhere in this class. A valid certificate from any
///     trusted CA for an allowlisted host is accepted.
///   * The catch block in [send] falls back to the ordinary inner client,
///     so a failure in the hardened path silently downgrades the request.
///
/// Both gaps are acceptable for a project of this scope and are recorded in
/// NON_DEVELOPER_GUIDE.md. They would not be acceptable in a payments app.
/// Implementing real pinning means comparing the peer certificate's SHA-256
/// fingerprint against a bundled constant and removing the fallback below.
class PinnedHttpClient extends http.BaseClient {
  final http.Client _inner;
  final Set<String> _allowedHosts;

  // Two Frankfurter domains are listed because the service is reachable at
  // both; the app currently calls .dev, but .app remains a valid mirror.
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
    // Allowlist check runs first and unconditionally. Even a bug elsewhere in
    // the app cannot cause a request to an unexpected host.
    final host = request.url.host;
    if (!_allowedHosts.contains(host)) {
      throw http.ClientException(
        'Request to disallowed host: $host',
        request.url,
      );
    }

    if (request.url.scheme == 'https') {
      try {
        // Returning false rejects every certificate Dart could not validate.
        // The default behaviour would otherwise allow the connection through.
        final httpClient = HttpClient()
          ..badCertificateCallback = (X509Certificate cert, String h, int p) {
            return false;
          };

        // LIMITATION: always issues a GET, discarding the original method and
        // body. Safe today because every call in ApiService is a GET, but it
        // must be revisited before any POST is added.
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
        // WEAKNESS: this swallows certificate rejections along with genuine
        // network errors, then retries without the hardened client. It keeps
        // the app usable on awkward networks at the cost of the guarantee
        // above. Removing it is listed as future work.
        return _inner.send(request);
      }
    }

    // Plain HTTP is only reachable in tests; production URLs are all HTTPS.
    return _inner.send(request);
  }

  @override
  void close() {
    _inner.close();
  }
}
