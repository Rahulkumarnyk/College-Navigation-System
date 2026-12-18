import 'dart:async';
import 'package:flutter/material.dart';
import '../models/room_model.dart';
import '../models/college_data.dart';
import '../models/nav_graph.dart';
import '../services/location_service.dart';
import '../services/nav_engine.dart';
import '../utils/app_colors.dart';
import '../widgets/map_painter.dart';
import '../widgets/vr_view.dart';
import '../widgets/room_sheet.dart';

class MapScreen extends StatefulWidget {
  final RoomModel? destination;
  const MapScreen({super.key, this.destination});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen>
    with TickerProviderStateMixin {

  NavResult?    _nav;
  RoomModel?    _sel;
  LocationState _loc  = const LocationState();
  LiveNavState  _live = LiveNavState.idle;
  bool          _showVR = false;

  late AnimationController _pulseCtrl;
  late Animation<double>   _pulse;
  final _transformCtrl = TransformationController();

  late StreamSubscription<LocationState> _locSub;
  late StreamSubscription<LiveNavState>  _navSub;

  // Canvas dimensions - lowerCamelCase names to avoid lint warnings
  static const double canvasW = kMapW;
  static const double canvasH = kMapH;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _locSub = LocationService().stream.listen((s) {
      setState(() => _loc = s);
      if (s.position != null) NavEngine().updatePosition(s.position!);
    });
    _loc = LocationService().current;

    _navSub = NavEngine().stream.listen((s) {
      setState(() => _live = s);
      if (s.currentStep != null && !s.arrived && !_showVR) {
        setState(() => _showVR = true);
      }
    });

    if (widget.destination != null) {
      WidgetsBinding.instance.addPostFrameCallback(
          (_) => _navigateTo(widget.destination!));
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _transformCtrl.dispose();
    _locSub.cancel();
    _navSub.cancel();
    super.dispose();
  }

  void _navigateTo(RoomModel room) {
    final result = NavGraph.navigate(room.nodeId);
    setState(() { _sel = room; _nav = result; _showVR = false; });
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) _showSheet(room, result);
    });
  }

  void _showSheet(RoomModel room, NavResult result) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder: (_) => RoomSheet(
        room: room,
        result: result,
        onClose: () { Navigator.pop(context); _stopNav(); },
        onSteps: () {
          Navigator.pop(context);
          StepsSheet.show(context, room: room, result: result);
        },
        onNavigate: () {
          Navigator.pop(context);
          NavEngine().start(result);
          setState(() => _showVR = true);
        },
      ),
    );
  }

  void _stopNav() {
    NavEngine().stop();
    setState(() {
      _sel    = null;
      _nav    = null;
      _live   = LiveNavState.idle;
      _showVR = false;
    });
  }

  // Precise tap detection using rect hit-test
  void _onMapTap(TapDownDetails d, BoxConstraints box) {
    final inv     = Matrix4.inverted(_transformCtrl.value);
    final local   = MatrixUtils.transformPoint(inv, d.localPosition);
    final displayH = box.maxWidth * canvasH / canvasW;
    final mapPos  = Offset(
      local.dx * canvasW / box.maxWidth,
      local.dy * canvasH / displayH,
    );

    // 1 - exact rect hit
    RoomModel? hit;
    for (final r in CollegeData.rooms) {
      if (r.mapW < 5 || r.mapH < 5) continue;
      if (r.rect.inflate(3).contains(mapPos)) {
        if (hit == null || r.mapW * r.mapH < hit.mapW * hit.mapH) {
          hit = r;
        }
      }
    }
    if (hit != null) { _navigateTo(hit); return; }

    // 2 - nearest centre fallback (50 px)
    RoomModel? best;
    double bestD = 50;
    for (final r in CollegeData.rooms) {
      if (r.mapW < 5 || r.mapH < 5) continue;
      final dist = (r.center - mapPos).distance;
      if (dist < bestD) { bestD = dist; best = r; }
    }
    if (best != null) _navigateTo(best);
  }

  @override
  Widget build(BuildContext context) {
    final navActive = NavEngine().isActive || _live.arrived;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: C.bg2,
        foregroundColor: Colors.white,
        title: Text(
          _sel != null
              ? '${_sel!.roomNo} - ${_sel!.shortName}'
              : 'GECB Ground Floor',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        actions: [
          _GpsBadge(state: _loc),
          if (navActive)
            IconButton(
              icon: Icon(
                _showVR ? Icons.map_rounded : Icons.view_in_ar_rounded,
                color: _showVR ? C.cyan : Colors.white,
              ),
              onPressed: () => setState(() => _showVR = !_showVR),
              tooltip: _showVR ? 'Map view' : 'VR view',
            ),
          if (_sel != null)
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: _stopNav,
              tooltip: 'Clear',
            ),
          IconButton(
            icon: const Icon(Icons.zoom_out_map_rounded),
            onPressed: () => _transformCtrl.value = Matrix4.identity(),
            tooltip: 'Reset zoom',
          ),
        ],
      ),
      body: Column(children: [
        // VR panel
        if (navActive && _showVR)
          VRView(
            state: _live,
            onClose: () => setState(() {
              _showVR = false;
              if (_live.arrived) _stopNav();
            }),
          ),

        // Map
        Expanded(
          child: Stack(children: [
            LayoutBuilder(builder: (ctx, box) {
              return GestureDetector(
                onTapDown: (d) => _onMapTap(d, box),
                child: InteractiveViewer(
                  transformationController: _transformCtrl,
                  boundaryMargin: const EdgeInsets.all(120),
                  minScale: 0.3,
                  maxScale: 8.0,
                  child: SizedBox(
                    width:  box.maxWidth,
                    height: box.maxWidth * canvasH / canvasW,
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, __) => CustomPaint(
                        painter: GECBMapPainter(
                          navResult:    _nav,
                          selectedRoom: _sel,
                          pulse:        _pulse.value,
                          livePos:      _loc.canvasPos,
                          heading:      _loc.headingDeg,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),

            // Legend
            Positioned(top: 10, left: 10, child: _Legend()),

            // Zoom hint
            Positioned(
              top: 10, right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0x9E000000),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.pinch_rounded,
                      color: Color(0x88FFFFFF), size: 13),
                  SizedBox(width: 4),
                  Text('Pinch to zoom',
                      style: TextStyle(
                          color: Color(0x88FFFFFF), fontSize: 10)),
                ]),
              ),
            ),

            // VR FAB
            if (navActive && !_showVR)
              Positioned(
                bottom: 80, right: 12,
                child: FloatingActionButton.small(
                  onPressed: () => setState(() => _showVR = true),
                  backgroundColor: C.blue,
                  child: const Icon(Icons.view_in_ar_rounded,
                      color: Colors.white),
                ),
              ),

            // Tap hint
            if (_sel == null && !navActive)
              Positioned(
                bottom: 20, left: 0, right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      color: const Color(0xB8000000),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                      Icon(Icons.touch_app_rounded,
                          color: Color(0x99FFFFFF), size: 16),
                      SizedBox(width: 8),
                      Text('Kisi bhi room par tap karo!',
                          style: TextStyle(
                              color: Colors.white, fontSize: 13)),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _GpsBadge extends StatelessWidget {
  final LocationState state;
  const _GpsBadge({required this.state});
  @override
  Widget build(BuildContext context) {
    final Color  c;
    final String label;
    if (state.isReady) {
      c     = Colors.greenAccent;
      label = '+/-${state.accuracyM?.round() ?? '?'}m';
    } else if (state.error != null) {
      c     = Colors.redAccent;
      label = 'No GPS';
    } else {
      c     = Colors.orangeAccent;
      label = 'Locating';
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 11),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
          color: c.withAlpha(35),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.withAlpha(127)),
        ),
        child: Row(children: [
          Icon(
            state.isReady ? Icons.gps_fixed : Icons.gps_not_fixed,
            color: c, size: 13,
          ),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: c, fontSize: 10, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

class _Legend extends StatefulWidget {
  @override
  State<_Legend> createState() => _LegendState();
}

class _LegendState extends State<_Legend> {
  bool _open = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _open = !_open),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xC7000000),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0x18FFFFFF)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              const Text('Legend',
                  style: TextStyle(
                      color: Color(0xBBFFFFFF),
                      fontSize: 10,
                      fontWeight: FontWeight.bold)),
              const SizedBox(width: 6),
              Icon(_open ? Icons.expand_less : Icons.expand_more,
                  color: const Color(0x66FFFFFF), size: 14),
            ]),
            if (_open) ...[
              const SizedBox(height: 6),
              for (final t in RoomType.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 10, height: 10,
                      decoration: BoxDecoration(
                          color: t.color,
                          borderRadius: BorderRadius.circular(3)),
                    ),
                    const SizedBox(width: 6),
                    Text(t.fullLabel,
                        style: const TextStyle(
                            color: Color(0xBBFFFFFF), fontSize: 10)),
                  ]),
                ),
              const Row(mainAxisSize: MainAxisSize.min, children: [
                CircleAvatar(radius: 5, backgroundColor: C.you),
                SizedBox(width: 6),
                Text('You',
                    style: TextStyle(
                        color: Color(0xBBFFFFFF), fontSize: 10)),
              ]),
              const SizedBox(height: 3),
              const Row(mainAxisSize: MainAxisSize.min, children: [
                CircleAvatar(radius: 5, backgroundColor: C.dest),
                SizedBox(width: 6),
                Text('Destination',
                    style: TextStyle(
                        color: Color(0xBBFFFFFF), fontSize: 10)),
              ]),
            ],
          ],
        ),
      ),
    );
  }
}
