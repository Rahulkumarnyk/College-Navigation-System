import 'dart:async';
import 'package:flutter_compass/flutter_compass.dart';
import 'location_service.dart';

class CompassService {
  static final CompassService _i = CompassService._();
  factory CompassService() => _i;
  CompassService._();

  StreamSubscription<CompassEvent>? _sub;

  void start() {
    _sub?.cancel();
    _sub = FlutterCompass.events?.listen((CompassEvent e) {
      if (e.heading != null) {
        LocationService().updateHeading(e.heading!);
      }
    });
  }

  void stop() => _sub?.cancel();
}
