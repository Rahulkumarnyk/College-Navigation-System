import 'dart:math';
import 'package:flutter/material.dart';
import 'room_model.dart';

enum TurnType { start, straight, left, right, arrive }

extension TurnTypeX on TurnType {
  String get hindiText {
    switch (this) {
      case TurnType.start:    return 'Main gate se chalna shuru karo';
      case TurnType.straight: return 'Seedha chalo';
      case TurnType.left:     return 'Left turn lo';
      case TurnType.right:    return 'Right turn lo';
      case TurnType.arrive:   return 'Pahunch gaye!';
    }
  }
  IconData get icon {
    switch (this) {
      case TurnType.start:    return Icons.my_location_rounded;
      case TurnType.straight: return Icons.straight_rounded;
      case TurnType.left:     return Icons.turn_left_rounded;
      case TurnType.right:    return Icons.turn_right_rounded;
      case TurnType.arrive:   return Icons.flag_rounded;
    }
  }
  Color get color {
    switch (this) {
      case TurnType.start:    return const Color(0xFF26A69A);
      case TurnType.straight: return const Color(0xFF42A5F5);
      case TurnType.left:     return const Color(0xFFAB47BC);
      case TurnType.right:    return const Color(0xFFFFA726);
      case TurnType.arrive:   return const Color(0xFF66BB6A);
    }
  }
}

class NavStep {
  final String   instruction;
  final TurnType type;
  final double   distanceM;
  final double   bearingDeg;
  const NavStep({required this.instruction, required this.type,
      required this.distanceM, required this.bearingDeg});
}

class NavResult {
  final List<Offset>  pathCanvas;
  final List<LatLng>  pathGps;
  final List<NavStep> steps;
  final double        totalDistM;
  final bool          found;
  const NavResult({required this.pathCanvas, required this.pathGps,
      required this.steps, required this.totalDistM, required this.found});
  static const empty = NavResult(
      pathCanvas: [], pathGps: [], steps: [], totalDistM: 0, found: false);
}

class NavNode {
  final String       id;
  final double       x, y;
  final List<String> nb;
  const NavNode(this.id, this.x, this.y, this.nb);
  Offset get o => Offset(x, y);
  LatLng get gps {
    final c = cos(kCollegeLat * pi / 180);
    return LatLng(
      kCollegeLat + (0.5 - y / kMapH) * (kMapMetersH / 111320),
      kCollegeLng + (x / kMapW - 0.5) * (kMapMetersW / (111320 * c)));
  }
}

class NavGraph {
  static const List<NavNode> _spine = [
    NavNode('entrance', 858, 720, ['J_entry']),
    NavNode('J_entry',  858, 490, ['entrance','J_main','J_rr']),
    NavNode('J_main',   580, 465, ['J_entry','J_ml','J_mr','J_tpm','J_low']),
    NavNode('J_ml',     395, 465, ['J_main','J_ws','J_tpl','J_lowl','J_hlj']),
    NavNode('J_mr',     742, 465, ['J_main','J_entry','J_rr','J_lowr']),
    NavNode('J_tpl',    395, 160, ['J_ml','J_tpm']),
    NavNode('J_tpm',    495, 160, ['J_tpl','J_tpr','J_main']),
    NavNode('J_tpr',    700, 160, ['J_tpm','J_rr','J_top']),
    NavNode('J_top',    858,  50, ['J_tpr']),
    NavNode('J_ws',     282, 300, ['J_ml','J_tpl','J_ws1','J_ws2','J_ws3','J_wsb']),
    NavNode('J_ws1',    282, 100, ['J_ws']),
    NavNode('J_ws2',    282, 260, ['J_ws']),
    NavNode('J_ws3',    282, 380, ['J_ws']),
    NavNode('J_wsb',    282, 440, ['J_ws','J_hlj']),
    NavNode('J_rr',     845, 310, ['J_tpr','J_entry']),
    NavNode('J_low',    580, 545, ['J_main','J_lowl','J_lowr']),
    NavNode('J_lowl',   395, 545, ['J_low','J_ml','J_lowll']),
    NavNode('J_lowr',   742, 545, ['J_low','J_mr']),
    NavNode('J_lowll',  395, 650, ['J_lowl','J_lowlll']),
    NavNode('J_lowlll', 395, 720, ['J_lowll']),
    NavNode('J_hlj',    282, 535, ['J_wsb','J_ml']),
    NavNode('J_hl',     130, 535, ['J_hlj']),
  ];

  static const List<NavNode> _leaves = [
    NavNode('g96',  183,  63, ['J_ws1']), NavNode('g97',  183, 139, ['J_ws1']),
    NavNode('g92',   68, 139, ['J_ws1']), NavNode('g93',   68, 217, ['J_ws2']),
    NavNode('g94',   68, 294, ['J_ws2']), NavNode('g95',   68, 368, ['J_ws3']),
    NavNode('g99',  204, 256, ['J_ws2']), NavNode('g84',  288, 368, ['J_ws3']),
    NavNode('g89',  104, 435, ['J_wsb']),
    NavNode('g29',  389, 124, ['J_tpl']), NavNode('g27',  389, 201, ['J_tpl']),
    NavNode('g38',  389, 278, ['J_tpl']), NavNode('g50',  389, 348, ['J_tpl']),
    NavNode('g51',  389, 415, ['J_ml']),
    NavNode('g17',  490, 127, ['J_tpm']), NavNode('g16',  490, 204, ['J_tpm']),
    NavNode('g15',  490, 281, ['J_tpm']), NavNode('g14',  490, 358, ['J_tpm']),
    NavNode('g21',  490, 415, ['J_ml']),
    NavNode('g32',  594,  43, ['J_tpr']), NavNode('g18',  630,  84, ['J_tpr']),
    NavNode('g10',  668, 236, ['J_tpr']),
    NavNode('g9',   846, 183, ['J_rr']),  NavNode('g8',   846, 249, ['J_rr']),
    NavNode('g6',   846, 313, ['J_rr']),  NavNode('g4',   854, 391, ['J_rr']),
    NavNode('g5g3', 941, 236, ['J_rr']),  NavNode('g49',  994, 411, ['J_rr']),
    NavNode('g12',  592, 476, ['J_main']), NavNode('g13',  691, 476, ['J_main']),
    NavNode('g22',  788, 476, ['J_mr']),
    NavNode('g24',  592, 545, ['J_low']),  NavNode('g23',  691, 545, ['J_low']),
    NavNode('g11',  788, 545, ['J_lowr']),
    NavNode('g39',  389, 500, ['J_lowl']), NavNode('g41',  389, 590, ['J_lowl']),
    NavNode('g63',  490, 593, ['J_lowl']),
    NavNode('g64',  490, 671, ['J_lowll']), NavNode('g56',  389, 664, ['J_lowll']),
    NavNode('g68',  439, 724, ['J_lowlll']),
    NavNode('g57',  785,  45, ['J_top']),  NavNode('g55',  785, 117, ['J_top']),
    NavNode('g35',  911,  43, ['J_top']),  NavNode('g36',  911, 107, ['J_top']),
    NavNode('g52', 1029,  68, ['J_top']),  NavNode('g53', 1029, 155, ['J_top']),
    NavNode('g70',  129, 533, ['J_hl']),
  ];

  // FIXED: bidirectional adjacency map
  // Each edge A->B is stored as BOTH A->B and B->A so BFS can traverse in both directions
  static final Map<String, Set<String>> _bidir = _buildBidir();

  static Map<String, Set<String>> _buildBidir() {
    final m = <String, Set<String>>{};
    for (final n in [..._spine, ..._leaves]) { m[n.id] = {}; }
    for (final n in [..._spine, ..._leaves]) {
      for (final nb in n.nb) {
        m[n.id]!.add(nb);
        m.putIfAbsent(nb, () => {}).add(n.id);
      }
    }
    return m;
  }

  static final Map<String, NavNode> _nodeMap = {
    for (final n in [..._spine, ..._leaves]) n.id: n,
  };

  static List<String> _bfs(String start, String end) {
    if (start == end) return [start];
    final queue = <List<String>>[[start]];
    final seen  = <String>{};
    while (queue.isNotEmpty) {
      final path = queue.removeAt(0);
      final cur  = path.last;
      if (cur == end) return path;
      if (seen.contains(cur)) continue;
      seen.add(cur);
      for (final nb in _bidir[cur] ?? <String>{}) {
        if (!seen.contains(nb)) queue.add([...path, nb]);
      }
    }
    return [];
  }

  static NavResult navigate(String roomNodeId) {
    final raw = _bfs('entrance', roomNodeId);
    if (raw.isEmpty) return NavResult.empty;

    final nodes  = raw.map((id) => _nodeMap[id]).whereType<NavNode>().toList();
    final canvas = nodes.map((n) => n.o).toList();
    final gps    = nodes.map((n) => n.gps).toList();

    const mpp = kMapMetersW / kMapW;
    final segs = <double>[];
    for (int i = 0; i < nodes.length - 1; i++) {
      final dx = nodes[i+1].x - nodes[i].x;
      final dy = nodes[i+1].y - nodes[i].y;
      segs.add(sqrt(dx*dx + dy*dy) * mpp);
    }
    final total = segs.fold(0.0, (a, b) => a + b);

    final steps = <NavStep>[];
    for (int i = 0; i < nodes.length; i++) {
      TurnType turn;
      if (i == 0) {
        turn = TurnType.start;
      } else if (i == nodes.length - 1) {
        turn = TurnType.arrive;
      } else {
        final p = nodes[i-1], c = nodes[i], n = nodes[i+1];
        final cross = (c.x-p.x)*(n.y-c.y) - (c.y-p.y)*(n.x-c.x);
        turn = cross.abs() < 500
            ? TurnType.straight
            : cross > 0 ? TurnType.right : TurnType.left;
      }
      final dist    = i < segs.length ? segs[i] : 0.0;
      final bearing = i < gps.length - 1 ? gps[i].bearingTo(gps[i+1])
                    : i > 0 ? gps[i-1].bearingTo(gps[i]) : 0.0;
      steps.add(NavStep(instruction: turn.hindiText, type: turn,
          distanceM: dist, bearingDeg: bearing));
    }

    return NavResult(pathCanvas: canvas, pathGps: gps,
        steps: steps, totalDistM: total, found: true);
  }

  static NavNode? nodeById(String id) => _nodeMap[id];
}
