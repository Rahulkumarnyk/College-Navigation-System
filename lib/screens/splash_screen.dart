import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../services/location_service.dart';
import '../services/compass_service.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _ring, _logo, _text, _bar;

  @override
  void initState() {
    super.initState();
    _ring = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 2400))..repeat();
    _logo = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 1000));
    _text = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 700));
    _bar  = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 2200));
    _logo.forward();
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _text.forward();
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _bar.forward();
    });
    LocationService().init();
    CompassService().start();
    Future.delayed(const Duration(milliseconds: 3200), () {
      if (!mounted) return;
      Navigator.pushReplacement(context, PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionDuration: const Duration(milliseconds: 600),
        transitionsBuilder: (_, a, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
          child: child)));
    });
  }

  @override
  void dispose() {
    _ring.dispose(); _logo.dispose(); _text.dispose(); _bar.dispose();
    super.dispose();
  }

  Widget _ring_(double r, double t, Color col, double op) {
    return Transform.scale(
      scale: 0.4 + t * 0.6,
      child: Opacity(opacity: op * (1 - t),
        child: Container(width: r*2, height: r*2,
          decoration: BoxDecoration(shape: BoxShape.circle,
            border: Border.all(color: col, width: 1.5)))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: AnimatedBuilder(
        animation: Listenable.merge([_ring, _logo, _text, _bar]),
        builder: (_, __) => Stack(children: [
          // Rings
          Center(child: Stack(alignment: Alignment.center, children: [
            _ring_(200, _ring.value           % 1.0, C.cyan, 0.05),
            _ring_(150, (_ring.value + 0.33)  % 1.0, C.blue, 0.07),
            _ring_( 95, (_ring.value + 0.66)  % 1.0, C.cyan, 0.06),
          ])),
          Center(child: FadeTransition(
            opacity: CurvedAnimation(parent: _logo, curve: Curves.easeIn),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.55, end: 1.0).animate(
                  CurvedAnimation(parent: _logo, curve: Curves.elasticOut)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                // Logo circle
                Container(
                  width: 96, height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1565C0), Color(0xFF00B4D8)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight),
                    boxShadow: [
                      BoxShadow(color: C.cyan.withAlpha(90),
                          blurRadius: 30, spreadRadius: 4),
                      BoxShadow(color: C.blue.withAlpha(55),
                          blurRadius: 60, spreadRadius: 10),
                    ]),
                  child: const Icon(Icons.navigation_rounded,
                      color: Colors.white, size: 46)),
                const SizedBox(height: 26),
                FadeTransition(
                  opacity: CurvedAnimation(parent: _text, curve: Curves.easeIn),
                  child: SlideTransition(
                    position: Tween<Offset>(
                        begin: const Offset(0, 0.3), end: Offset.zero)
                        .animate(CurvedAnimation(
                            parent: _text, curve: Curves.easeOut)),
                    child: const Column(children: [
                      Text('GECB Navigate',
                          style: TextStyle(color: Colors.white, fontSize: 26,
                              fontWeight: FontWeight.bold, letterSpacing: 0.4)),
                      SizedBox(height: 6),
                      Text('Govt. Engineering College Bilaspur',
                          style: TextStyle(color: Color(0x88FFFFFF), fontSize: 12)),
                      SizedBox(height: 4),
                      Text('Smart Campus Navigation',
                          style: TextStyle(color: C.cyan, fontSize: 11,
                              letterSpacing: 2.5, fontWeight: FontWeight.w500)),
                    ]))),
                const SizedBox(height: 52),
                FadeTransition(
                  opacity: CurvedAnimation(parent: _text, curve: Curves.easeIn),
                  child: SizedBox(width: 170, child: Column(children: [
                    ClipRRect(borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _bar.value,
                        backgroundColor: const Color(0x12FFFFFF),
                        valueColor: const AlwaysStoppedAnimation<Color>(C.cyan),
                        minHeight: 3)),
                    const SizedBox(height: 9),
                    Text(
                      _bar.value < 0.5
                          ? 'Loading campus data...'
                          : 'Initializing navigation...',
                      style: const TextStyle(
                          color: Color(0x44FFFFFF), fontSize: 11)),
                  ]))),
              ])))),
          // Version
          const Positioned(bottom: 24, left: 0, right: 0,
            child: Text('v6.0  -  Ground Floor  -  47 Rooms',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0x22FFFFFF),
                    fontSize: 10, letterSpacing: 1))),
        ])));
  }
}
