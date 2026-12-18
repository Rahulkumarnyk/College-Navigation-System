import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/room_model.dart';
import '../models/nav_graph.dart';

class LiveNavState {
  final NavStep? currentStep;
  final NavStep? nextStep;
  final double   distToNextM;
  final double   distToDestM;
  final double   totalDistM;
  final int      stepIdx;
  final bool     arrived;
  final double   bearingDeg;
  final int      progressPct;

  const LiveNavState({
    this.currentStep,
    this.nextStep,
    required this.distToNextM,
    required this.distToDestM,
    required this.totalDistM,
    required this.stepIdx,
    required this.arrived,
    required this.bearingDeg,
    required this.progressPct,
  });

  static const idle = LiveNavState(
    distToNextM: 0, distToDestM: 0, totalDistM: 0,
    stepIdx: 0, arrived: false, bearingDeg: 0, progressPct: 0,
  );

  String get distanceText {
    if (distToDestM >= 1000) {
      return '${(distToDestM / 1000).toStringAsFixed(1)} km';
    }
    return '${distToDestM.round()} m';
  }

  String get distToNextText {
    if (distToNextM >= 1000) {
      return '${(distToNextM / 1000).toStringAsFixed(1)} km';
    }
    return '${distToNextM.round()} m';
  }
}

class NavEngine {
  static final NavEngine _i = NavEngine._();
  factory NavEngine() => _i;
  NavEngine._();

  NavResult? _result;
  int    _stepIdx   = 0;
  bool   _active    = false;
  double _totalDist = 0;

  final _ctrl = StreamController<LiveNavState>.broadcast();
  Stream<LiveNavState> get stream => _ctrl.stream;
  LiveNavState _live = LiveNavState.idle;
  LiveNavState get current => _live;
  bool get isActive => _active;

  void start(NavResult result) {
    _result    = result;
    _stepIdx   = 0;
    _active    = true;
    _totalDist = result.totalDistM;
    _emitStep();
  }

  void stop() {
    _active  = false;
    _result  = null;
    _live    = LiveNavState.idle;
    _ctrl.add(_live);
  }

  void _emitStep() {
    final result = _result;
    if (result == null) return;
    final steps  = result.steps;
    final canvas = result.pathCanvas;

    const mpp = kMapMetersW / kMapW;
    double rem = 0;
    for (int i = _stepIdx; i < canvas.length - 1; i++) {
      final dx = canvas[i+1].dx - canvas[i].dx;
      final dy = canvas[i+1].dy - canvas[i].dy;
      rem += sqrt(dx*dx + dy*dy) * mpp;
    }

    double distNext = 0;
    if (_stepIdx < canvas.length - 1) {
      final dx = canvas[_stepIdx+1].dx - canvas[_stepIdx].dx;
      final dy = canvas[_stepIdx+1].dy - canvas[_stepIdx].dy;
      distNext = sqrt(dx*dx + dy*dy) * mpp;
    }

    final prog = _totalDist > 0
        ? (100 - rem / _totalDist * 100).clamp(0.0, 100.0).round()
        : 0;

    _live = LiveNavState(
      currentStep:  _stepIdx < steps.length ? steps[_stepIdx] : null,
      nextStep:     _stepIdx + 1 < steps.length ? steps[_stepIdx + 1] : null,
      distToNextM:  distNext,
      distToDestM:  rem,
      totalDistM:   _totalDist,
      stepIdx:      _stepIdx,
      arrived:      false,
      bearingDeg:   _stepIdx < result.pathGps.length - 1
                      ? result.pathGps[_stepIdx].bearingTo(result.pathGps[_stepIdx+1])
                      : 0,
      progressPct:  prog,
    );
    _ctrl.add(_live);
  }

  void updatePosition(LatLng pos) {
    if (!_active || _result == null) return;
    final canvas = _result!.pathCanvas;
    if (canvas.isEmpty) return;

    final userC = pos.canvasPos;
    if (userC == null) return;

    final dest = canvas.last;
    final ad = sqrt((dest.dx - userC.dx) * (dest.dx - userC.dx) +
                    (dest.dy - userC.dy) * (dest.dy - userC.dy));
    if (ad < 30.0) {
      _active = false;
      final steps = _result!.steps;
      _live = LiveNavState(
        currentStep:  steps.isNotEmpty ? steps.last : null,
        distToNextM:  0, distToDestM: 0,
        totalDistM:   _totalDist, stepIdx: _stepIdx,
        arrived:      true, bearingDeg: 0, progressPct: 100,
      );
      _ctrl.add(_live);
      return;
    }

    double minD = double.infinity;
    int nearest = _stepIdx;
    for (int i = _stepIdx; i < canvas.length; i++) {
      final d = sqrt((canvas[i].dx - userC.dx) * (canvas[i].dx - userC.dx) +
                     (canvas[i].dy - userC.dy) * (canvas[i].dy - userC.dy));
      if (d < minD) { minD = d; nearest = i; }
    }
    if (nearest > _stepIdx || minD < 40.0) {
      _stepIdx = (nearest + 1).clamp(0, canvas.length - 1);
    }
    _emitStep();
  }

  void dispose() => _ctrl.close();
}
