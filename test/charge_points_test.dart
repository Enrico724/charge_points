import 'dart:io';

import 'package:charge_points/charge_points.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

/// A made-up key: no test needs a real one, and none reaches the network.
const key = 'test-key-0123456789';

/// A POI list in the shape of an Open Charge Map v3 reply, with made-up data.
String poiListFixture() {
  return File('test/fixtures/poi_list.json').readAsStringSync();
}

/// A client whose every request is answered by a mock with [body] and
/// [status]. The requests it receives are added to [requests].
ChargePointsClient clientAnswering(
  String body,
  int status, {
  String contentType = 'application/json',
  List<http.Request>? requests,
}) {
  final mock = MockClient((request) async {
    requests?.add(request);
    return http.Response(
      body,
      status,
      headers: {'content-type': '$contentType; charset=utf-8'},
    );
  });
  return ChargePointsClient(key, httpClient: mock);
}

Future<List<POI>> retrieve(ChargePointsClient client) {
  final boundingBox = BoundingBox(Corner(90, -180), Corner(-90, 180));
  return client.retrievePoiList(boundingBox, 'IT', ['IT']);
}

/// Matches a future that fails with a [ChargePointsException] carrying
/// [statusCode] and [body], and whose text does not contain the key.
Matcher failsWith(int statusCode, Object body) {
  final error = isA<ChargePointsException>()
      .having((e) => e.statusCode, 'statusCode', statusCode)
      .having((e) => e.body, 'body', body)
      .having((e) => e.toString(), 'toString()', isNot(contains(key)));
  return throwsA(error);
}

Map<String, dynamic> connectionJson([Map<String, dynamic> extra = const {}]) {
  return {
    'ID': 1,
    'ConnectionTypeID': 25,
    'ConnectionType': {'ID': 25, 'Title': 'Type 2 (Socket Only)'},
    ...extra,
  };
}

void main() {
  group('ChargePointsClient', () {
    test('is still built from the key alone', () {
      final client = ChargePointsClient(key);
      expect(client.key, key);
    });

    test('parses a POI list reply into POI objects', () async {
      final pois = await retrieve(clientAnswering(poiListFixture(), 200));
      expect(pois, hasLength(2));

      final poi = pois.first;
      expect(poi.id, 100001);
      expect(poi.uuid, '00000000-0000-4000-8000-000000000001');
      expect(poi.isRecentlyVerified, isTrue);
      expect(poi.dateLastVerified, DateTime.utc(2024, 3, 2, 9, 15));
      expect(poi.dateCreated, DateTime.utc(2023, 11, 20, 14));
      expect(poi.usageCost, '0.45 EUR/kWh');
      expect(poi.numberOfPoints, 2);
      expect(poi.addressInfo.title, 'Example Car Park');
      expect(poi.addressInfo.town, 'Roma');
      expect(poi.addressInfo.country.isoCode, 'IT');
      expect(poi.addressInfo.latitude, 41.9028);
      expect(poi.addressInfo.longitude, 12.4964);
      expect(poi.dataProvider.title, 'Open Charge Map Contributors');
      expect(poi.operatorInfo?.title, 'Example Charging Network');
      expect(poi.usageType?.isPayAtLocation, isTrue);
      expect(poi.statusType?.isOperational, isTrue);
      expect(poi.submissionStatus.id, 200);
      expect(poi.userComments.single.userName, 'example-user');
      expect(poi.userComments.single.checkinStatusType?.isPositive, isTrue);
      final media = poi.mediaItems.single;
      expect(media.itemURL, 'https://example.com/media/501.jpg');
      expect(media.user.username, 'example-user');
      expect(poi.connections.map((c) => c.powerKw), [22.0, 7.4, null]);
      final connection = poi.connections.first;
      expect(connection.connectionType.title, 'Type 2 (Socket Only)');
      expect(connection.level?.isFastChargeCapable, isFalse);
      expect(connection.currentType?.title, 'AC (Three-Phase)');
    });

    test('reads the keys Open Charge Map sends (CP-3)', () async {
      final pois = await retrieve(clientAnswering(poiListFixture(), 200));

      final poi = pois.first;
      expect(poi.statusTypeId, 50);
      expect(poi.submissionStatusTypeId, 200);
      expect(poi.submissionStatus.isLive, isTrue);
      expect(
        poi.dataProvider.dataProviderStatusType.description,
        'Manual Data Entry',
      );
      final commentType = poi.userComments.single.userCommentType;
      expect(commentType?.id, 10);
      expect(commentType?.title, 'General Comment');
    });

    test('parses a POI that has only the required fields', () async {
      final pois = await retrieve(clientAnswering(poiListFixture(), 200));

      final poi = pois.last;
      expect(poi.id, 100002);
      expect(poi.userComments, isEmpty);
      expect(poi.mediaItems, isEmpty);
      expect(poi.connections, isEmpty);
      expect(poi.operatorInfo, isNull);
      expect(poi.usageType, isNull);
      expect(poi.statusType, isNull);
      expect(poi.usageCost, isNull);
      expect(poi.statusTypeId, isNull);
      expect(poi.submissionStatusTypeId, isNull);
      expect(poi.datePlanned, isNull);
      expect(poi.addressInfo.town, isNull);
      expect(poi.addressInfo.title, 'Example Roadside Charger');
    });

    test('sends the key only in the X-API-Key header', () async {
      final requests = <http.Request>[];
      final client = clientAnswering('[]', 200, requests: requests);

      expect(await retrieve(client), isEmpty);

      final request = requests.single;
      expect(request.method, 'GET');
      expect(request.url.scheme, 'https');
      expect(request.url.host, 'api.openchargemap.io');
      expect(request.url.path, '/v3/poi');
      expect(request.headers['X-API-Key'], key);
      expect(request.url.toString(), isNot(contains(key)));
      expect(request.body, isEmpty);
      final otherHeaders = Map.of(request.headers)
        ..removeWhere((name, _) => name.toLowerCase() == 'x-api-key');
      expect(otherHeaders.values, everyElement(isNot(contains(key))));
    });
  });

  group('ChargePointsClient errors', () {
    test('a rejected key gives a ChargePointsException', () async {
      final client = clientAnswering(
        'Invalid API key.',
        403,
        contentType: 'text/plain',
      );
      await expectLater(retrieve(client), failsWith(403, 'Invalid API key.'));
    });

    test('a successful reply that is not JSON gives the same error', () async {
      final client = clientAnswering('<html>busy</html>', 200);
      await expectLater(retrieve(client), failsWith(200, '<html>busy</html>'));
    });

    test('a JSON reply that is not a list gives the same error', () async {
      final client = clientAnswering('{"error": "busy"}', 200);
      await expectLater(retrieve(client), failsWith(200, '{"error": "busy"}'));
    });

    test('a reply that echoes the key does not leak it', () async {
      final client = clientAnswering('Key $key was rejected.', 401);
      await expectLater(
        retrieve(client),
        failsWith(401, 'Key <api-key> was rejected.'),
      );
    });

    test('a long reply is cut short in the error', () async {
      final client = clientAnswering('x' * 5000, 500);
      await expectLater(retrieve(client), failsWith(500, hasLength(203)));
    });
  });

  group('ConnectionInfo.fromJson reads PowerKW', () {
    test('when it is absent', () {
      final connection = ConnectionInfo.fromJson(connectionJson());
      expect(connection.powerKw, isNull);
    });

    test('when it is null', () {
      final connection = ConnectionInfo.fromJson(
        connectionJson({'PowerKW': null}),
      );
      expect(connection.powerKw, isNull);
    });

    test('when it is an integer', () {
      final connection = ConnectionInfo.fromJson(
        connectionJson({'PowerKW': 22}),
      );
      expect(connection.powerKw, isA<double>());
      expect(connection.powerKw, 22.0);
    });

    test('when it is a decimal', () {
      final connection = ConnectionInfo.fromJson(
        connectionJson({'PowerKW': 7.4}),
      );
      expect(connection.powerKw, 7.4);
    });
  });
}
