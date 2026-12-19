import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

final kGMapsBaseUrl = Uri.parse('https://maps.googleapis.com/maps/api/');

abstract class GoogleMapsHTTPService {
  final http.Client _httpClient;

  /// True when this service created [_httpClient] and so must close it.
  final bool _ownsHttpClient;

  late final Uri _url;

  final String? _apiKey;

  final Map<String, String>? _apiHeaders;

  Uri get url => _url;

  http.Client get httpClient => _httpClient;

  String? get apiKey => _apiKey;

  Map<String, String>? get apiHeaders => _apiHeaders;

  GoogleMapsHTTPService({
    required String apiPath,
    this._apiKey,
    String? baseUrl,
    http.Client? httpClient,
    this._apiHeaders,
  })  : _httpClient = httpClient ?? http.Client(),
        _ownsHttpClient = httpClient == null {
    var uri = kGMapsBaseUrl;

    if (baseUrl != null) {
      uri = Uri.parse(baseUrl);
    }

    _url = uri.replace(path: '${uri.path}$apiPath');
  }

  @protected
  Future<http.Response> doGet(String url,
      {Map<String, String>? headers}) async {
    return httpClient.get(Uri.parse(url), headers: headers);
  }

  @protected
  Future<http.Response> doPost(
    String url,
    String body, {
    Map<String, String>? headers,
  }) async {
    final postHeaders = {
      'Content-Type': 'application/json',
      ...?headers,
    };
    return httpClient.post(Uri.parse(url), body: body, headers: postHeaders);
  }

  /// Closes the HTTP client, unless it was passed in from outside.
  void dispose() {
    if (_ownsHttpClient) httpClient.close();
  }
}
