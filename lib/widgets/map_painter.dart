import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/room_model.dart';
import '../models/college_data.dart';
import '../models/nav_graph.dart';
import '../utils/app_colors.dart';

class GECBMapPainter extends CustomPainter {
  final NavResult?  navResult;
  final RoomModel?  selectedRoom;
  final double      pulse;
  final Offset?     livePos;
  final double?     heading;
  final String?     searchQuery;

  static const double canvasW = kMapW;
  static const double canvasH = kMapH;

  const GECBMapPainter({
    this.navResult,
    this.selectedRoom,
    required this.pulse,
    this.livePos,
    this.heading,
    this.searchQuery,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width  / canvasW;
    final sy = size.height / canvasH;
    canvas.save();
    canvas.scale(sx, sy);
    _bg(canvas);
    _corridors(canvas);
    _rooms(canvas);
    _path(canvas);
    _userDot(canvas);
    _destPin(canvas);
    canvas.restore();
  }

  void _bg(Canvas canvas) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, canvasW, canvasH),
      Paint()..color = const Color(0xFF07111F),
    );
    final gp = Paint()
      ..color = const Color(0x0CFFFFFF)
      ..strokeWidth = 0.5;
    for (double x = 0; x < canvasW; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, canvasH), gp);
    }
    for (double y = 0; y < canvasH; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(canvasW, y), gp);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4, 4, canvasW - 8, canvasH - 8),
        const Radius.circular(4)),
      Paint()
        ..color = const Color(0x26FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    _txt(canvas, 'GECB Bilaspur - Ground Floor',
        Offset(canvasW / 2, canvasH - 14), 8,
        const Color(0x4DFFFFFF), bold: true);
  }

  void _corridors(Canvas canvas) {
    final fill   = Paint()..color = const Color(0xFF14274A);
    final border = Paint()
      ..color = const Color(0x3D64A0FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    const cors = [
      [275.0, 10.0,  32.0, 735.0],
      [10.0,  148.0, 1080.0, 28.0],
      [10.0,  460.0, 1080.0, 30.0],
      [10.0,  530.0, 1080.0, 25.0],
      [535.0, 10.0,  32.0, 138.0],
      [675.0, 148.0, 32.0, 314.0],
      [838.0, 10.0,  32.0, 450.0],
      [440.0, 460.0, 240.0, 95.0],
    ];
    for (final c in cors) {
      final rr = RRect.fromRectAndRadius(
          Rect.fromLTWH(c[0], c[1], c[2], c[3]),
          const Radius.circular(2));
      canvas.drawRRect(rr, fill);
      canvas.drawRRect(rr, border);
    }

    _txt(canvas, 'WORKSHOP WING', const Offset(145, 20), 9,
        const Color(0x73FF9800), bold: true);
    _txt(canvas, 'LAB BLOCK',     const Offset(470, 20), 9,
        const Color(0x734CAF50), bold: true);
    _txt(canvas, 'ADMIN/STAGE',   const Offset(875, 20), 9,
        const Color(0x739C27B0), bold: true);

    // Entrance arrow
    final ep = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(858, canvasH - 4), const Offset(858, 498), ep);
    canvas.drawPath(
      Path()
        ..moveTo(848, 504)
        ..lineTo(858, 486)
        ..lineTo(868, 504)
        ..close(),
      Paint()..color = Colors.greenAccent,
    );
    _txt(canvas, 'ENTRANCE', Offset(858, canvasH - 14), 8,
        Colors.greenAccent, bold: true);
  }

  void _rooms(Canvas canvas) {
    for (final r in CollegeData.rooms) {
      if (r.mapW < 5 || r.mapH < 5) continue;
      final isSel = r.id == selectedRoom?.id;
      final c     = r.type.color;
      final q     = searchQuery;
      bool dim    = false;
      if (q != null && q.isNotEmpty) {
        dim = !(r.name.toLowerCase().contains(q.toLowerCase()) ||
                r.roomNo.toLowerCase().contains(q.toLowerCase()) ||
                r.type.label.toLowerCase().contains(q.toLowerCase()));
      }
      final op = dim ? 0.12 : 1.0;
      final rr = RRect.fromRectAndRadius(r.rect, const Radius.circular(5));

      if (isSel) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(r.rect.inflate(10 + 8 * pulse),
              const Radius.circular(10)),
          Paint()
            ..color = c.withAlpha(((0.28 * (1 - pulse + 0.2)) * 255).toInt())
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
        );
      }

      canvas.drawRRect(rr,
          Paint()..color = c.withAlpha(
              ((isSel ? 0.42 : 0.22) * op * 255).toInt()));
      canvas.drawRRect(rr,
          Paint()
            ..color = c.withAlpha(
                ((isSel ? 1.0 : 0.62) * op * 255).toInt())
            ..style = PaintingStyle.stroke
            ..strokeWidth = isSel ? 2.2 : 1.1);

      if (r.mapW > 26 && r.mapH > 16) {
        final nfs    = math.min(11.5, r.mapW / 6.5);
        final hasN   = r.mapH > 36 && r.mapW > 46;
        _txt(canvas, r.roomNo,
            Offset(r.center.dx, r.center.dy + (hasN ? -6 : 0)),
            nfs, c.withAlpha((0.96 * op * 255).toInt()), bold: true);
        if (hasN) {
          final nfs2 = math.min(9.0, r.mapW / 9.0);
          final nm   = r.shortName.length >
                  (r.mapW / (nfs2 * 0.58)).floor() - 2
              ? '${r.shortName.substring(0, (r.mapW / (nfs2 * 0.58)).floor() - 3)}..'
              : r.shortName;
          _txt(canvas, nm, Offset(r.center.dx, r.center.dy + 7),
              nfs2, Colors.white.withAlpha((0.78 * op * 255).toInt()));
        }
      }
    }
  }

  void _path(Canvas canvas) {
    final r = navResult;
    if (r == null || !r.found || r.pathCanvas.length < 2) return;
    final pts  = r.pathCanvas;
    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (int i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    // Glow
    canvas.drawPath(path, Paint()
      ..color = const Color(0x5529B6F6)
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke);
    // Main
    canvas.drawPath(path, Paint()
      ..color = C.path
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke);
    // Dashes
    _dashes(canvas, pts);
    // Junction dots
    for (int i = 1; i < pts.length - 1; i++) {
      canvas.drawCircle(pts[i], 3.5,
          Paint()..color = Colors.white.withAlpha(160));
      canvas.drawCircle(pts[i], 3.5, Paint()
        ..color = C.path.withAlpha(127)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2);
    }
  }

  void _dashes(Canvas canvas, List<Offset> pts) {
    final p = Paint()
      ..color = Colors.white.withAlpha(140)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const dash = 10.0, gap = 6.0;
    double rem = 0; bool draw = true;
    for (int i = 0; i < pts.length - 1; i++) {
      final s = pts[i], e = pts[i+1];
      final dx = e.dx - s.dx, dy = e.dy - s.dy;
      final len = math.sqrt(dx*dx + dy*dy);
      double t = 0;
      while (t < len) {
        final need = draw ? dash - rem : gap - rem;
        final step = math.min(need, len - t);
        if (draw) {
          canvas.drawLine(
            Offset(s.dx + dx * t / len, s.dy + dy * t / len),
            Offset(s.dx + dx * (t + step) / len, s.dy + dy * (t + step) / len),
            p,
          );
        }
        rem += step; t += step;
        if (rem >= (draw ? dash : gap)) { rem = 0; draw = !draw; }
      }
    }
  }

  void _userDot(Canvas canvas) {
    final pos = livePos ?? const Offset(858, 490);
    final h   = heading ?? 0;
    canvas.drawCircle(pos, 20 + 5 * pulse,
        Paint()..color = C.you.withAlpha(35));
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(h * math.pi / 180);
    canvas.drawPath(
      Path()
        ..moveTo(0, -30)
        ..lineTo(-12, 6)
        ..lineTo(12, 6)
        ..close(),
      Paint()..color = C.you.withAlpha(82),
    );
    canvas.restore();
    canvas.drawCircle(pos, 13 + 2 * pulse,
        Paint()..color = C.you.withAlpha(71));
    canvas.drawCircle(pos, 11, Paint()..color = C.you);
    canvas.drawCircle(pos, 11, Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5);
    _txt(canvas, 'YOU', pos, 6, Colors.white, bold: true);
  }

  void _destPin(Canvas canvas) {
    final room = selectedRoom;
    if (room == null || navResult?.found != true) return;
    final px = room.center.dx;
    final py = room.center.dy;
    canvas.drawCircle(Offset(px, py), 26 + 8 * pulse,
        Paint()..color = C.dest.withAlpha(((0.12 * (1.3 - pulse)) * 255).toInt()));
    canvas.drawCircle(Offset(px, py), 16, Paint()
      ..color = C.dest.withAlpha(64)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
    canvas.drawCircle(Offset(px, py), 12, Paint()..color = C.dest);
    canvas.drawCircle(Offset(px, py), 12, Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5);
    canvas.drawCircle(Offset(px, py), 4, Paint()..color = Colors.white);
    _txt(canvas, room.roomNo, Offset(px, py - 24), 7.5, C.dest, bold: true);
  }

  void _txt(Canvas canvas, String text, Offset c, double fs, Color color,
      {bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color, fontSize: fs,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(GECBMapPainter o) =>
      o.navResult     != navResult     ||
      o.selectedRoom  != selectedRoom  ||
      o.pulse         != pulse         ||
      o.livePos       != livePos       ||
      o.heading       != heading       ||
      o.searchQuery   != searchQuery;
}
