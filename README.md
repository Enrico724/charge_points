<!-- 
This README describes the package. If you publish this package to pub.dev,
this README's contents appear on the landing page for your package.

For information about how to write a good package README, see the guide for
[writing package pages](https://dart.dev/guides/libraries/writing-package-pages). 

For general information about developing packages, see the Dart guide for
[creating packages](https://dart.dev/guides/libraries/create-library-packages)
and the Flutter guide for
[developing packages and plugins](https://flutter.dev/developing-packages). 
-->

This Package permits you to operate with https://openchargemap.org.

## Features

Permits you to retrive POIs.

## Getting started

You need the api key. Obtain one from: https://openchargemap.org/site/profile/applications

## Usage

Pass your Open Charge Map API key to this function to look up charging points
in a small area of Rome:

```dart
import 'package:charge_points/charge_points.dart';

Future<List<POI>> findChargingPoints(String apiKey) {
  final client = ChargePointsClient(apiKey);
  final bounds = BoundingBox(
    Corner(41.91, 12.48),
    Corner(41.89, 12.50),
  );
  return client.retrievePoiList(bounds, 'IT', ['IT']);
}
```

You can also find an example in the `/example` folder.

## Additional information

You can contribute to this project, or help me sponsorship on Ko-Fi: https://ko-fi.com/enrico724