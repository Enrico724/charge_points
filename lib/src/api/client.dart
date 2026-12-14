import 'dart:convert';

import 'package:charge_points/src/api/charge_points_exception.dart';
import 'package:charge_points/src/api/endpoint.dart';
import 'package:charge_points/src/model/bounding_box.dart';
import 'package:charge_points/src/model/poi.dart';

import 'package:http/http.dart' as http;

class ChargePointsClient {
  /// The most characters of a reply body kept in a [ChargePointsException].
  static const int _maxErrorBodyLength = 200;

  /// API Key for requesting data
  final String key;

  final http.Client? _httpClient;

  /// Creates a client that sends [key] with every request.
  ///
  /// Requests go through [httpClient] when one is given, for example a
  /// `MockClient` in a test or a client the caller configures and closes.
  /// Without it, each request uses a client of its own, as before.
  ChargePointsClient(this.key, {http.Client? httpClient})
      : _httpClient = httpClient;

  /// Endpoint for requesting POI List
  ///
  /// Throws a [ChargePointsException] when the reply is not a successful JSON
  /// list: a status outside 2xx (a rejected key, for example), a body that is
  /// not JSON, or JSON that is not a list.
  Future<List<POI>> retrievePoiList(
    BoundingBox boundingBox,
    String countryCode,
    List<String> countryID, {
    String chargepointid = '',
    bool compact = false,
    List<int> connectionTypeID = const [],
  }) async {
    final params = {
      'boundingbox': boundingBox.toString(),
      'chargepointid': chargepointid,
      'client': 'app',
      'countrycode': countryCode,
      'countryid': countryID.toString(),
      'compact': compact.toString(),
      'connectiontypeid': connectionTypeID.toString(),
    };
    final uri = Uri.https(Endpoint.domain, Endpoint.restrivePoiList, params);
    final headers = {
      'X-API-Key': key,
      'Accept': 'application/json',
      'User-Agent': 'Chrome'
    };
    final httpClient = _httpClient;
    final response = httpClient == null
        ? await http.get(uri, headers: headers)
        : await httpClient.get(uri, headers: headers);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _exception(
        'Open Charge Map answered with an error status',
        response,
      );
    }
    final data = _decodeJson(response);
    if (data is! List) {
      throw _exception('Open Charge Map did not answer with a list', response);
    }
    List<POI> list = data.map((e) => POI.fromJson(e)).toList();
    return list;
  }

  Object? _decodeJson(http.Response response) {
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw _exception('Open Charge Map did not answer with JSON', response);
    }
  }

  ChargePointsException _exception(String message, http.Response response) {
    var body = response.body;
    if (key.isNotEmpty) {
      body = body.replaceAll(key, '<api-key>');
    }
    if (body.length > _maxErrorBodyLength) {
      body = '${body.substring(0, _maxErrorBodyLength)}...';
    }
    return ChargePointsException(
      message,
      statusCode: response.statusCode,
      body: body,
    );
  }
}
