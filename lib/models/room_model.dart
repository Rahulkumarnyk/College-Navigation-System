import 'dart:math';
import 'package:flutter/material.dart';

const double kCollegeLat = 22.0844;
const double kCollegeLng = 82.1521;
const double kMapMetersW = 220.0;
const double kMapMetersH = 160.0;
const double kMapW       = 1100.0;
const double kMapH       = 750.0;

enum RoomType { lab, classroom, workshop, office, store, other }

extension RoomTypeX on RoomType {
  String get label {
    switch (this) {
      case RoomType.lab:       return 'Lab';
      case RoomType.classroom: return 'Classroom';
      case RoomType.workshop:  return 'Workshop';
      case RoomType.office:    return 'Office';
      case RoomType.store:     return 'Store';
      case RoomType.other:     return 'Other';
    }
  }

  String get fullLabel {
    switch (this) {
      case RoomType.lab:       return 'Laboratory';
      case RoomType.classroom: return 'Class Room';
      case RoomType.workshop:  return 'Workshop';
      case RoomType.office:    return 'Office';
      case RoomType.store:     return 'Store Room';
      case RoomType.other:     return 'Other';
    }
  }

  // No emoji here - use String getter for display
  String get emojiStr {
    switch (this) {
      case RoomType.lab:       return 'Lab';
      case RoomType.classroom: return 'Class';
      case RoomType.workshop:  return 'WS';
      case RoomType.office:    return 'Off';
      case RoomType.store:     return 'Str';
      case RoomType.other:     return 'Oth';
    }
  }

  Color get color {
    switch (this) {
      case RoomType.lab:       return const Color(0xFF00897B);
      case RoomType.classroom: return const Color(0xFF1E88E5);
      case RoomType.workshop:  return const Color(0xFFF4511E);
      case RoomType.office:    return const Color(0xFF7B1FA2);
      case RoomType.store:     return const Color(0xFF546E7A);
      case RoomType.other:     return const Color(0xFF0097A7);
    }
  }

  IconData get iconData {
    switch (this) {
      case RoomType.lab:       return Icons.science_rounded;
      case RoomType.classroom: return Icons.menu_book_rounded;
      case RoomType.workshop:  return Icons.build_rounded;
      case RoomType.office:    return Icons.business_rounded;
      case RoomType.store:     return Icons.inventory_2_rounded;
      case RoomType.other:     return Icons.location_on_rounded;
    }
  }
}

class LatLng {
  final double lat, lng;
  const LatLng(this.lat, this.lng);

  double distanceTo(LatLng o) {
    const R = 6371000.0;
    final dLat = (o.lat - lat) * pi / 180;
    final dLng = (o.lng - lng) * pi / 180;
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(lat * pi / 180) * cos(o.lat * pi / 180) *
        sin(dLng / 2) * sin(dLng / 2);
    return R * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double bearingTo(LatLng o) {
    final dLng = (o.lng - lng) * pi / 180;
    final y = sin(dLng) * cos(o.lat * pi / 180);
    final x = cos(lat * pi / 180) * sin(o.lat * pi / 180) -
        sin(lat * pi / 180) * cos(o.lat * pi / 180) * cos(dLng);
    return (atan2(y, x) * 180 / pi + 360) % 360;
  }

  Offset? get canvasPos {
    final cosLat = cos(kCollegeLat * pi / 180);
    final fx = 0.5 + (lng - kCollegeLng) * (111320 * cosLat) / kMapMetersW;
    final fy = 0.5 - (lat - kCollegeLat) * 111320 / kMapMetersH;
    if (fx < -0.2 || fx > 1.2 || fy < -0.2 || fy > 1.2) return null;
    return Offset(fx * kMapW, fy * kMapH);
  }
}

class RoomModel {
  final String   id;
  final String   roomNo;
  final String   name;
  final String   shortName;
  final RoomType type;
  final double   mapX, mapY, mapW, mapH;
  final String   nodeId;
  final String   description;
  final String?  dimensions;
  final String?  building;

  const RoomModel({
    required this.id,
    required this.roomNo,
    required this.name,
    required this.shortName,
    required this.type,
    required this.mapX,
    required this.mapY,
    required this.mapW,
    required this.mapH,
    required this.nodeId,
    required this.description,
    this.dimensions,
    this.building,
  });

  Rect   get rect   => Rect.fromLTWH(mapX, mapY, mapW, mapH);
  Offset get center => rect.center;
}
