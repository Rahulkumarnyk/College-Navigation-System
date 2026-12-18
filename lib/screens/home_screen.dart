import 'package:flutter/material.dart';
import '../models/room_model.dart';
import '../models/college_data.dart';
import '../utils/app_colors.dart';
import 'map_screen.dart';

class _FItem {
  final RoomType? type;
  final String    label;
  final IconData  icon;
  const _FItem(this.type, this.label, this.icon);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeState();
}

class _HomeState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final _sc = TextEditingController();
  String    _q = '';
  RoomType? _f;
  late AnimationController _ac;

  static const List<_FItem> _tabs = [
    _FItem(null,               'All',      Icons.apps_rounded),
    _FItem(RoomType.lab,       'Lab',      Icons.science_rounded),
    _FItem(RoomType.classroom, 'Class',    Icons.menu_book_rounded),
    _FItem(RoomType.workshop,  'Workshop', Icons.build_rounded),
    _FItem(RoomType.office,    'Office',   Icons.business_rounded),
    _FItem(RoomType.store,     'Store',    Icons.inventory_2_rounded),
    _FItem(RoomType.other,     'Other',    Icons.location_on_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 550))..forward();
  }

  @override
  void dispose() { _sc.dispose(); _ac.dispose(); super.dispose(); }

  Color _tc(RoomType t) {
    switch (t) {
      case RoomType.lab:       return C.lab;
      case RoomType.classroom: return C.classroom;
      case RoomType.workshop:  return C.workshop;
      case RoomType.office:    return C.office;
      case RoomType.store:     return C.store;
      case RoomType.other:     return C.other;
    }
  }

  List<RoomModel> get _rooms {
    var list = _f == null ? CollegeData.rooms
        : CollegeData.rooms.where((r) => r.type == _f).toList();
    if (_q.isNotEmpty) list = list.where((r) =>
      r.name.toLowerCase().contains(_q) ||
      r.roomNo.toLowerCase().contains(_q) ||
      r.type.label.toLowerCase().contains(_q) ||
      (r.building?.toLowerCase().contains(_q) ?? false)).toList();
    return list;
  }

  void _go(RoomModel r) {
    FocusScope.of(context).unfocus();
    Navigator.push(context, MaterialPageRoute(builder: (_) => MapScreen(destination: r)));
  }

  @override
  Widget build(BuildContext context) {
    final rooms = _rooms;
    return Scaffold(
      backgroundColor: C.bg,
      body: FadeTransition(
        opacity: _ac,
        child: CustomScrollView(slivers: [
          _appBar(context),
          SliverToBoxAdapter(child: _banner()),
          SliverToBoxAdapter(child: _stats()),
          SliverToBoxAdapter(child: _chips()),
          SliverToBoxAdapter(child: _label(rooms.length)),
          rooms.isEmpty
              ? SliverToBoxAdapter(child: _empty())
              : SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14,0,14,110),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, mainAxisExtent: 148,
                      mainAxisSpacing: 10, crossAxisSpacing: 10),
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _Card(room: rooms[i], color: _tc(rooms[i].type),
                          onTap: () => _go(rooms[i])),
                      childCount: rooms.length))),
        ])));
  }

  // App bar with header + search
  SliverAppBar _appBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 170,
      pinned: true,
      stretch: true,
      backgroundColor: const Color(0xFF07111F),
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.fadeTitle],
        background: Stack(fit: StackFit.expand, children: [
          // Deep dark bg
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0A1A30), Color(0xFF050E1A)],
                begin: Alignment.topLeft, end: Alignment.bottomRight))),
          // Glow top-right
          Positioned(right: -40, top: -40, child: Container(
              width: 240, height: 240,
              decoration: BoxDecoration(shape: BoxShape.circle,
                  color: C.cyan.withAlpha(12)))),
          // Glow bottom-left
          Positioned(left: -50, bottom: -10, child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(shape: BoxShape.circle,
                  color: C.blue.withAlpha(16)))),
          SafeArea(child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Column(children: [
              // Top row
              Row(children: [
                // Logo box
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                        colors: [Color(0xFF1565C0), Color(0xFF00B4D8)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight),
                    boxShadow: [BoxShadow(
                        color: C.cyan.withAlpha(70), blurRadius: 14,
                        offset: const Offset(0, 4))]),
                  child: const Icon(Icons.navigation_rounded,
                      color: Colors.white, size: 26)),
                const SizedBox(width: 12),
                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('GECB Navigate',
                      style: TextStyle(color: Colors.white, fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  Text('Govt. Engineering College Bilaspur',
                      style: TextStyle(color: Color(0x88FFFFFF), fontSize: 11)),
                  Text('Ground Floor  -  GPS + VR Navigation',
                      style: TextStyle(color: Color(0x55FFFFFF), fontSize: 10)),
                ])),
                // Live badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0x14FFFFFF),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0x20FFFFFF))),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    CircleAvatar(radius: 3, backgroundColor: Color(0xFF00E676)),
                    SizedBox(width: 5),
                    Text('Live', style: TextStyle(color: Colors.white,
                        fontSize: 10, fontWeight: FontWeight.w600)),
                  ])),
                const SizedBox(width: 8),
                // Map button
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const MapScreen())),
                  child: Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0x14FFFFFF),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: const Color(0x20FFFFFF))),
                    child: const Icon(Icons.map_outlined,
                        color: Colors.white, size: 19))),
              ]),
              const SizedBox(height: 12),
              // Search bar
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0x14FFFFFF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x1EFFFFFF))),
                child: TextField(
                  controller: _sc,
                  onChanged: (v) => setState(() => _q = v.toLowerCase()),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search room, lab, department...',
                    hintStyle: const TextStyle(color: Color(0x55FFFFFF), fontSize: 13),
                    prefixIcon: const Icon(Icons.search_rounded, color: C.cyan, size: 20),
                    suffixIcon: _q.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded,
                                color: Color(0x88FFFFFF), size: 18),
                            onPressed: () { _sc.clear(); setState(() => _q = ''); })
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13)))),
            ]))),
        ])));
  }

  // Gradient map banner
  Widget _banner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 0),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MapScreen()),
        ),
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF0D47A1), Color(0xFF006064)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: C.blue.withAlpha(80),
                blurRadius: 18,
                offset: const Offset(0, 5),
              )
            ],
          ),
          child: Stack(
            children: [
              // Shine on right
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 180,
                child: Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Color(0x16FFFFFF)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0x24FFFFFF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.map_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),

                    const Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Open Campus Map',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Interactive 2D  -  GPS  -  VR Navigation',
                            style: TextStyle(
                              color: Color(0xCCFFFFFF),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Color(0xBBFFFFFF),
                      size: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  // Stat cards
  Widget _stats() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Row(children: [
        _st('${CollegeData.rooms.length}', 'Rooms',   Icons.meeting_room_rounded, C.cyan),
        const SizedBox(width: 8),
        _st('${RoomType.values.length}',   'Types',   Icons.category_rounded,     C.lab),
        const SizedBox(width: 8),
        _st('47',                          'Mapped',  Icons.location_on_rounded,  C.dest),
        const SizedBox(width: 8),
        _st('G',                           'Floor',   Icons.layers_rounded,       C.office),
      ]));
  }

  Widget _st(String v, String l, IconData ic, Color col) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFF0C1A2E),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0x14FFFFFF))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(ic, color: col, size: 18),
        const SizedBox(height: 5),
        Text(v, style: const TextStyle(color: Colors.white,
            fontSize: 16, fontWeight: FontWeight.bold)),
        Text(l, style: const TextStyle(color: Color(0x66FFFFFF),
            fontSize: 9, letterSpacing: 0.3)),
      ])));

  // Filter chips
  Widget _chips() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Padding(padding: EdgeInsets.fromLTRB(16,16,16,10),
          child: Text('Browse by Category',
              style: TextStyle(color: Colors.white, fontSize: 14,
                  fontWeight: FontWeight.bold))),
      SizedBox(height: 36, child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: _tabs.length,
        itemBuilder: (_, i) {
          final t = _tabs[i];
          final active = _f == t.type;
          final col = t.type == null ? C.cyan : _tc(t.type!);
          return GestureDetector(
            onTap: () => setState(() => _f = t.type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: active ? col.withAlpha(38) : const Color(0xFF0C1A2E),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: active ? col : const Color(0x18FFFFFF),
                    width: active ? 1.5 : 1)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(t.icon, size: 13,
                    color: active ? col : const Color(0x88FFFFFF)),
                const SizedBox(width: 5),
                Text(t.label, style: TextStyle(
                    color: active ? col : const Color(0x88FFFFFF),
                    fontSize: 12,
                    fontWeight: active ? FontWeight.bold : FontWeight.normal)),
              ])));
        })),
    ]);
  }

  Widget _label(int n) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
    child: Row(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: C.blue.withAlpha(34),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: C.blue.withAlpha(68))),
        child: Text('$n locations', style: const TextStyle(
            color: C.cyan, fontSize: 11, fontWeight: FontWeight.bold))),
      const Spacer(),
      if (_f != null || _q.isNotEmpty)
        GestureDetector(
          onTap: () => setState(() { _f = null; _q = ''; _sc.clear(); }),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x16FF5252),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0x36FF5252))),
            child: const Text('Clear', style: TextStyle(
                color: Colors.redAccent, fontSize: 11,
                fontWeight: FontWeight.w600)))),
    ]));

  Widget _empty() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 60),
    child: Column(children: [
      Icon(Icons.search_off_rounded, size: 46, color: Color(0x28FFFFFF)),
      SizedBox(height: 12),
      Text('Koi room nahi mila',
          style: TextStyle(color: Color(0x44FFFFFF), fontSize: 14)),
    ]));
}

// ============================================================
//  Beautiful Room Card
// ============================================================
class _Card extends StatefulWidget {
  final RoomModel room;
  final Color     color;
  final VoidCallback onTap;
  const _Card({required this.room, required this.color, required this.onTap});
  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> {
  bool _p = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.color;

    return GestureDetector(
      onTapDown: (_) => setState(() => _p = true),
      onTapUp: (_) {
        setState(() => _p = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _p = false),

      child: AnimatedScale(
        scale: _p ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),

        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0C1A2E),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: c.withAlpha(50)),
          ),

          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                    gradient: LinearGradient(
                      colors: [
                        c.withAlpha(0),
                        c.withAlpha(200),
                        c.withAlpha(0),
                      ],
                    ),
                  ),
                ),
              ),

              Positioned(
                top: 10,
                left: 0,
                bottom: 10,
                child: Container(
                  width: 3,
                  decoration: BoxDecoration(
                    color: c.withAlpha(180),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(3),
                      bottomRight: Radius.circular(3),
                    ),
                  ),
                ),
              ),

              Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: LinearGradient(
                      colors: [c.withAlpha(14), Colors.transparent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: c.withAlpha(28),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: c.withAlpha(55)),
                          ),
                          child: Icon(
                            widget.room.type.iconData,
                            color: c,
                            size: 18,
                          ),
                        ),
                        const Spacer(),

                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: c.withAlpha(28),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            widget.room.type.label,
                            style: TextStyle(
                              color: c,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Text(
                      widget.room.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const Spacer(),

                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0x10FFFFFF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.room.roomNo,
                            style: const TextStyle(
                              color: Color(0x70FFFFFF),
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),

                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: c.withAlpha(32),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: c.withAlpha(65)),
                          ),
                          child: Icon(
                            Icons.navigation_rounded,
                            color: c,
                            size: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// 🔥 THIS WAS MISSING
}