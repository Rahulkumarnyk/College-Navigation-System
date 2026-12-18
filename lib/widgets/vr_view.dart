import 'dart:math';
import 'package:flutter/material.dart';
import '../models/nav_graph.dart';
import '../services/nav_engine.dart';
import '../utils/app_colors.dart';

class VRView extends StatefulWidget {
  final LiveNavState state;
  final VoidCallback onClose;
  const VRView({super.key, required this.state, required this.onClose});
  @override
  State<VRView> createState() => _VRViewState();
}

class _VRViewState extends State<VRView> with TickerProviderStateMixin {
  late AnimationController _arrow, _pulse, _floor, _scan;

  @override
  void initState() {
    super.initState();
    _arrow = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1300))
      ..repeat(reverse: true);
    _floor = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat();
    _scan = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat();
  }

  @override
  void dispose() {
    _arrow.dispose(); _pulse.dispose();
    _floor.dispose(); _scan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.state.arrived) return _arrivedBanner();
    final step = widget.state.currentStep;
    if (step == null) return const SizedBox.shrink();
    return Column(children: [_corridor(step), _infoBar(step)]);
  }

  Widget _corridor(NavStep step) {
    return AnimatedBuilder(
      animation: Listenable.merge([_arrow, _pulse, _floor, _scan]),
      builder: (_, __) => Container(
        height: 240,
        color: C.vrBg,
        child: Stack(fit: StackFit.expand, children: [
          CustomPaint(painter: _CorridorPainter(
            step.type, _arrow.value, _pulse.value, _floor.value)),
          // Scan line
          Positioned(
            top: _scan.value * 240, left: 0, right: 0,
            child: Container(
              height: 1.5,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  Colors.transparent,
                  C.vrCyan.withAlpha(97),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          // Turn badge
          Positioned(
            top: 12, left: 12,
            child: _TurnBadge(step: step, pulse: _pulse.value),
          ),
          // Close button
          Positioned(
            top: 12, right: 12,
            child: GestureDetector(
              onTap: widget.onClose,
              child: Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(165),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0x40FFFFFF)),
                ),
                child: const Icon(Icons.close,
                    color: Colors.white, size: 16),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _infoBar(NavStep step) {
    final prog = widget.state.totalDistM > 0
        ? ((widget.state.totalDistM - widget.state.distToDestM) /
                widget.state.totalDistM)
            .clamp(0.0, 1.0)
        : 0.0;
    return Container(
      color: C.card,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: step.type.color.withAlpha(46),
              shape: BoxShape.circle,
              border: Border.all(color: step.type.color, width: 1.5),
            ),
            child: Icon(step.type.icon, color: step.type.color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(step.instruction,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
              if (widget.state.distToNextM > 0)
                Text(widget.state.distToNextText,
                    style: const TextStyle(
                        color: C.cyan, fontSize: 12)),
            ],
          )),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Text(widget.state.distanceText,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold)),
          const SizedBox(width: 10),
          Expanded(child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: prog,
              backgroundColor: const Color(0x1FFFFFFF),
              valueColor: const AlwaysStoppedAnimation<Color>(C.cyanGlow),
              minHeight: 6,
            ),
          )),
          const SizedBox(width: 10),
          Text('${widget.state.progressPct}%',
              style: const TextStyle(color: C.t2, fontSize: 12)),
        ]),
        if (widget.state.nextStep != null) ...[
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0x0FFFFFFF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(children: [
              const Icon(Icons.fast_forward_rounded,
                  color: Color(0x66FFFFFF), size: 14),
              const SizedBox(width: 7),
              Text('Then: ${widget.state.nextStep!.instruction}',
                  style: const TextStyle(
                      color: Color(0x88FFFFFF), fontSize: 11)),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _arrivedBanner() {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, __) => Container(
        color: C.card,
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.green.withAlpha(
                  ((0.15 + _pulse.value * 0.08) * 255).toInt()),
              border: Border.all(
                color: Colors.green.withAlpha(
                    ((0.6 + _pulse.value * 0.4) * 255).toInt()),
                width: 3,
              ),
            ),
            child: const Icon(Icons.check_rounded,
                color: Colors.green, size: 44),
          ),
          const SizedBox(height: 14),
          const Text('Pahunch Gaye!',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          const Text('Aap apni destination par hain',
              style: TextStyle(color: C.t2, fontSize: 13)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: widget.onClose,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Done'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                  horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ]),
      ),
    );
  }
}

class _TurnBadge extends StatelessWidget {
  final NavStep step;
  final double  pulse;
  const _TurnBadge({required this.step, required this.pulse});
  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 0.94 + pulse * 0.06,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: step.type.color.withAlpha(224),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0x4DFFFFFF)),
          boxShadow: [
            BoxShadow(
              color: step.type.color.withAlpha(102), blurRadius: 12),
          ],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(step.type.icon, color: Colors.white, size: 18),
          const SizedBox(width: 6),
          Text(step.instruction,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}

// 3D Corridor Painter
class _CorridorPainter extends CustomPainter {
  final TurnType turn;
  final double   arrow, pulse, floor;
  const _CorridorPainter(this.turn, this.arrow, this.pulse, this.floor);

  @override
  void paint(Canvas canvas, Size size) {
    final W = size.width, H = size.height;
    final cx = W / 2, hy = H * 0.42, hw = W * 0.27;
    final lE = cx - hw, rE = cx + hw;

    // Sky
    canvas.drawRect(Rect.fromLTWH(0, 0, W, hy),
        Paint()..color = const Color(0xFF060E1A));
    // Floor
    canvas.drawRect(Rect.fromLTWH(0, hy, W, H),
        Paint()..color = const Color(0xFF040B16));
    // Left wall
    canvas.drawPath(
      Path()..moveTo(0,0)..lineTo(lE,hy)..lineTo(lE,H)..lineTo(0,H)..close(),
      Paint()..color = const Color(0xFF091522),
    );
    // Right wall
    canvas.drawPath(
      Path()..moveTo(W,0)..lineTo(rE,hy)..lineTo(rE,H)..lineTo(W,H)..close(),
      Paint()..color = const Color(0xFF091522),
    );
    // Ceiling
    canvas.drawPath(
      Path()..moveTo(0,0)..lineTo(W,0)..lineTo(rE,hy)..lineTo(lE,hy)..close(),
      Paint()..color = const Color(0xFF0C1D2E),
    );

    // Neon borders
    final neon = Paint()
      ..color = C.vrCyan.withAlpha(71)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(lE, hy), Offset(lE, H), neon);
    canvas.drawLine(Offset(rE, hy), Offset(rE, H), neon);
    canvas.drawLine(Offset(lE, hy), Offset(rE, hy), neon);
    canvas.drawLine(Offset.zero, Offset(lE, hy),
        neon..color = C.vrCyan.withAlpha(25));
    canvas.drawLine(Offset(W, 0), Offset(rE, hy),
        neon..color = C.vrCyan.withAlpha(25));

    // Floor grid
    final gp = Paint()
      ..color = C.vrCyan.withAlpha(25)
      ..strokeWidth = 0.8;
    for (int i = 0; i <= 8; i++) {
      final t  = ((i / 8.0) + floor) % 1.0;
      final y  = hy + (H - hy) * (t * t);
      final xl = lE * (1 - t * 0.8);
      final xr = rE + (W - rE) * t * 0.8;
      canvas.drawLine(Offset(xl, y), Offset(xr, y), gp);
    }
    for (int i = 0; i <= 5; i++) {
      canvas.drawLine(
          Offset(lE + (i / 5.0) * (rE - lE), H), Offset(cx, hy), gp);
    }

    // Ceiling lights
    for (int i = 1; i <= 4; i++) {
      final t  = i / 5.0;
      final lw = W * 0.06 * (1 - t);
      canvas.drawLine(Offset(cx - lw, hy * t), Offset(cx + lw, hy * t),
          Paint()
            ..color = C.vrCyan.withAlpha((46 * (1 - t)).toInt())
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round);
    }

    // Arrows
    switch (turn) {
      case TurnType.start:
      case TurnType.straight: _straight(canvas, W, H, cx, hy); break;
      case TurnType.left:     _turnArrow(canvas, W, H, cx, hy, lE, rE, true); break;
      case TurnType.right:    _turnArrow(canvas, W, H, cx, hy, lE, rE, false); break;
      case TurnType.arrive:   _arrived(canvas, W, H, cx, hy); break;
    }
  }

  void _straight(Canvas canvas, double W, double H, double cx, double hy) {
    for (int i = 0; i < 4; i++) {
      final t  = ((i / 4.0) + arrow * 0.25) % 1.0;
      final y  = hy + (H - hy) * (0.12 + t * 0.72);
      final sz = 22.0 * (0.28 + t * 0.85) * pulse;
      final a  = (0.2 + t * 0.8).clamp(0.0, 1.0);
      final p  = Paint()..color = C.vrCyan.withAlpha((a * 255).toInt());
      canvas.drawPath(
        Path()
          ..moveTo(cx, y - sz)
          ..lineTo(cx + sz * 0.55, y + sz * 0.38)
          ..lineTo(cx, y + sz * 0.08)
          ..lineTo(cx - sz * 0.55, y + sz * 0.38)
          ..close(),
        p,
      );
    }
  }

  void _turnArrow(Canvas canvas, double W, double H, double cx,
      double hy, double lE, double rE, bool isLeft) {
    final color = isLeft
        ? const Color(0xFFCE93D8)
        : const Color(0xFFFFB74D);
    final dirX  = isLeft ? -1.0 : 1.0;
    final fm    = hy + (H - hy) * 0.5;

    if (isLeft) {
      canvas.drawRect(Rect.fromLTWH(0, hy, lE, H - hy),
          Paint()..color = color.withAlpha(
              ((0.07 + arrow * 0.05) * 255).toInt()));
    } else {
      canvas.drawRect(Rect.fromLTWH(rE, hy, W - rE, H - hy),
          Paint()..color = color.withAlpha(
              ((0.07 + arrow * 0.05) * 255).toInt()));
    }

    final path = Path()
      ..moveTo(cx, H - 25)
      ..cubicTo(cx, fm + 20, cx + dirX * 55, fm,
          cx + dirX * (W * 0.20), hy + (H - hy) * 0.22);

    canvas.drawPath(path, Paint()
      ..color = color.withAlpha(46)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    canvas.drawPath(path, Paint()
      ..color = color.withAlpha(
          ((0.55 + arrow * 0.35) * 255).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7 * pulse
      ..strokeCap = StrokeCap.round);

    // Arrowhead
    final ex = cx + dirX * (W * 0.20);
    final ey = hy + (H - hy) * 0.22;
    canvas.save();
    canvas.translate(ex, ey);
    canvas.rotate((isLeft ? -90.0 : 90.0) * pi / 180);
    final sz = 22.0 * pulse;
    canvas.drawPath(
      Path()
        ..moveTo(0, -sz)
        ..lineTo(sz * 0.6, sz * 0.35)
        ..lineTo(0, 0)
        ..lineTo(-sz * 0.6, sz * 0.35)
        ..close(),
      Paint()..color = color.withAlpha(230),
    );
    canvas.restore();

    _drawText(canvas, isLeft ? '<-- LEFT' : 'RIGHT -->', cx, H - 48,
        color.withAlpha(((0.85 + arrow * 0.15) * 255).toInt()),
        16 * pulse);
  }

  void _arrived(Canvas canvas, double W, double H, double cx, double hy) {
    final fm = hy + (H - hy) * 0.52;
    const green = Color(0xFF66BB6A);
    for (int i = 0; i < 4; i++) {
      canvas.drawCircle(Offset(cx, fm), (15 + i * 18.0) * pulse,
          Paint()
            ..color = green.withAlpha(
                (((0.45 - i * 0.09) * arrow) * 255).toInt())
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
    }
    canvas.drawCircle(Offset(cx, fm), 18 * pulse,
        Paint()..color = green.withAlpha(224));
    final ck = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    final r = 18 * pulse;
    canvas.drawLine(
        Offset(cx - r * 0.45, fm), Offset(cx - r * 0.08, fm + r * 0.42), ck);
    canvas.drawLine(
        Offset(cx - r * 0.08, fm + r * 0.42),
        Offset(cx + r * 0.55, fm - r * 0.35), ck);
    _drawText(canvas, 'PAHUNCH GAYE!', cx, H - 46,
        green.withAlpha(230), 16 * pulse);
  }

  void _drawText(Canvas canvas, String text, double cx, double y,
      Color color, double fs) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fs,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, y - tp.height / 2));
  }

  @override
  bool shouldRepaint(_CorridorPainter o) =>
      o.turn != turn || o.arrow != arrow ||
      o.pulse != pulse || o.floor != floor;
}
