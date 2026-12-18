import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/room_model.dart';

class LocationState {
  final LatLng? position;
  final double? headingDeg;
  final double? accuracyM;
  final bool    hasPermission;
  final String? error;

  const LocationState({
    this.position,
    this.headingDeg,
    this.accuracyM,
    this.hasPermission = false,
    this.error,
  });

  bool get isReady => position != null && hasPermission && error == null;

  Offset? get canvasPos {
    if (position == null) return null;
    final cosLat = cos(kCollegeLat * pi / 180);
    final fx = 0.5 + (position!.lng - kCollegeLng) * (111320 * cosLat) / kMapMetersW;
    final fy = 0.5 - (position!.lat - kCollegeLat) * 111320 / kMapMetersH;
    if (fx < -0.2 || fx > 1.2 || fy < -0.2 || fy > 1.2) return null;
    return Offset(fx * kMapW, fy * kMapH);
  }

  LocationState copyWith({
    LatLng?  position,
    double?  headingDeg,
    double?  accuracyM,
    bool?    hasPermission,
    String?  error,
    bool     clearError = false,
  }) {
    return LocationState(
      position:      position      ?? this.position,
      headingDeg:    headingDeg    ?? this.headingDeg,
      accuracyM:     accuracyM     ?? this.accuracyM,
      hasPermission: hasPermission ?? this.hasPermission,
      error:         clearError ? null : (error ?? this.error),
    );
  }
}

class LocationService {
  static final LocationService _i = LocationService._();
  factory LocationService() => _i;
  LocationService._();

  final _ctrl = StreamController<LocationState>.broadcast();
  Stream<LocationState> get stream => _ctrl.stream;
  StreamSubscription<Position>? _sub;
  LocationState _state = const LocationState();
  LocationState get current => _state;

  Future<bool> init() async {
    var status = await Permission.location.status;
    if (status.isDenied || status.isRestricted) {
      status = await Permission.location.request();
    }
    if (!status.isGranted) {
      _emit(_state.copyWith(
        hasPermission: false,
        error: 'Location permission denied.',
      ));
      return false;
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      _emit(_state.copyWith(
        hasPermission: true,
        error: 'GPS off. Enable location in phone settings.',
      ));
      return false;
    }
    _emit(_state.copyWith(hasPermission: true, clearError: true));
    _startStream();
    return true;
  }

  void _startStream() {
    _sub?.cancel();
    _sub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 1,
      ),
    ).listen(
      (p) => _emit(_state.copyWith(
        position:   LatLng(p.latitude, p.longitude),
        accuracyM:  p.accuracy,
        clearError: true,
      )),
      onError: (e) => _emit(_state.copyWith(error: 'GPS error: $e')),
    );
  }

  void updateHeading(double deg) => _emit(_state.copyWith(headingDeg: deg));

  void _emit(LocationState s) {
    _state = s;
    if (!_ctrl.isClosed) _ctrl.add(s);
  }

  void dispose() {
    _sub?.cancel();
    _ctrl.close();
  }
}
