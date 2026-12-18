import 'package:flutter/material.dart';
import '../models/room_model.dart';
import '../models/nav_graph.dart';
import '../utils/app_colors.dart';

class RoomSheet extends StatelessWidget {
  final RoomModel    room;
  final NavResult    result;
  final VoidCallback onClose;
  final VoidCallback onSteps;
  final VoidCallback onNavigate;

  const RoomSheet({
    super.key,
    required this.room,
    required this.result,
    required this.onClose,
    required this.onSteps,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final c    = room.type.color;
    final dist = result.found
        ? '${result.totalDistM.round()} metres away'
        : 'Route not found';

    return Container(
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border.all(color: C.border),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          margin: const EdgeInsets.only(top: 10, bottom: 6),
          width: 38, height: 4,
          decoration: BoxDecoration(
            color: const Color(0x40FFFFFF),
            borderRadius: BorderRadius.circular(2)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: c.withAlpha(46),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.withAlpha(127), width: 1.5),
                ),
                child: Icon(room.type.iconData, color: c, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: c.withAlpha(51),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(room.roomNo,
                        style: TextStyle(
                            color: c,
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 4),
                  Text(room.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              )),
              IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded,
                    color: Color(0x88FFFFFF), size: 22),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ]),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 6, children: [
              if (room.building != null)
                _chip(Icons.business_rounded, room.building!, C.cyan),
              _chip(Icons.category_rounded, room.type.fullLabel, c),
              if (room.dimensions != null)
                _chip(Icons.straighten_rounded, room.dimensions!,
                    const Color(0x88FFFFFF)),
              _chip(Icons.layers_rounded, 'Ground Floor',
                  const Color(0x88FFFFFF)),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.bg2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: C.border),
              ),
              child: Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: C.cyan.withAlpha(38),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.directions_walk_rounded,
                      color: C.cyan, size: 22),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(dist,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                  if (result.found)
                    Text('${result.steps.length} steps to navigate',
                        style: const TextStyle(
                            color: C.t2, fontSize: 11)),
                ]),
                const Spacer(),
                if (result.found)
                  Icon(Icons.check_circle_rounded,
                      color: Colors.greenAccent.withAlpha(204), size: 22),
              ]),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: OutlinedButton.icon(
                onPressed: result.found ? onSteps : null,
                icon: const Icon(Icons.list_alt_rounded, size: 18),
                label: const Text('Steps'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.cyan,
                  side: BorderSide(color: C.cyan.withAlpha(127)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              )),
              const SizedBox(width: 10),
              Expanded(flex: 2, child: ElevatedButton.icon(
                onPressed: result.found ? onNavigate : null,
                icon: const Icon(Icons.navigation_rounded, size: 18),
                label: const Text('Start Navigation'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: C.blue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  textStyle: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
              )),
            ]),
            const SizedBox(height: 16),
          ]),
        ),
      ]),
    );
  }

  Widget _chip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(64)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(
            color: color, fontSize: 11, fontWeight: FontWeight.w500)),
      ]),
    );
  }
}

class StepsSheet extends StatelessWidget {
  final RoomModel room;
  final NavResult result;
  const StepsSheet({super.key, required this.room, required this.result});

  static Future<void> show(BuildContext ctx,
      {required RoomModel room, required NavResult result}) {
    return showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StepsSheet(room: room, result: result),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.25,
      maxChildSize: 0.92,
      expand: false,
      builder: (ctx, sc) => Container(
        decoration: BoxDecoration(
          color: C.bg2,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          border: Border.all(color: C.border),
        ),
        child: Column(children: [
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            width: 38, height: 4,
            decoration: BoxDecoration(
                color: const Color(0x40FFFFFF),
                borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: C.blue.withAlpha(51),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.directions_rounded,
                    color: C.cyan, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Directions to',
                      style: TextStyle(color: C.t2, fontSize: 11)),
                  Text('${room.roomNo} - ${room.name}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              )),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: C.blue.withAlpha(51),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('${result.totalDistM.round()} m',
                    style: const TextStyle(
                        color: C.cyan,
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Divider(color: C.border, height: 1),
          ),
          Expanded(child: ListView.builder(
            controller: sc,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
            itemCount: result.steps.length,
            itemBuilder: (_, i) => _StepRow(
              step:    result.steps[i],
              isFirst: i == 0,
              isLast:  i == result.steps.length - 1,
            ),
          )),
        ]),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final NavStep step;
  final bool isFirst, isLast;
  const _StepRow({
    required this.step, required this.isFirst, required this.isLast});
  @override
  Widget build(BuildContext context) {
    final c = step.type.color;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(width: 44, child: Column(children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: c.withAlpha(38),
              shape: BoxShape.circle,
              border: Border.all(color: c, width: 1.5),
            ),
            child: Icon(step.type.icon, color: c, size: 16),
          ),
          if (!isLast)
            Expanded(child: Container(
              width: 2,
              margin: const EdgeInsets.symmetric(vertical: 2),
              color: const Color(0x1AFFFFFF),
            )),
        ])),
        Expanded(child: Padding(
          padding: const EdgeInsets.only(bottom: 14, top: 5),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(step.instruction,
                style: TextStyle(
                  color: isLast
                      ? const Color(0xFF66BB6A)
                      : Colors.white,
                  fontWeight: (isFirst || isLast)
                      ? FontWeight.bold
                      : FontWeight.normal,
                  fontSize: 13, height: 1.5,
                )),
            if (step.distanceM > 0 && !isLast)
              Text('${step.distanceM.round()} m',
                  style: const TextStyle(
                      color: C.cyan,
                      fontSize: 11,
                      fontWeight: FontWeight.w500)),
          ]),
        )),
      ]),
    );
  }
}
