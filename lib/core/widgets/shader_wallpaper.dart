import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// An interactive fragment-shader wallpaper that reacts to the mouse position
/// and click ripples. [variant] selects one of three bundled shaders; the four
/// colors are passed through as uniforms so each effect follows the app theme.
class ShaderWallpaper extends StatefulWidget {
  const ShaderWallpaper({
    super.key,
    required this.variant,
    required this.colorA,
    required this.colorB,
    required this.colorC,
    required this.background,
    this.child,
  });

  /// 0 = plasma, 1 = orbs, 2 = grid.
  final int variant;
  final Color colorA;
  final Color colorB;
  final Color colorC;
  final Color background;

  /// Optional content painted on top of the wallpaper. Pointer tracking is
  /// done at this (ancestor) level so the wallpaper still reacts to the mouse
  /// even though the content sits in front of it — and the content stays fully
  /// interactive (hover/clicks are observed, not consumed).
  final Widget? child;

  static const List<String> assets = [
    'shaders/wallpaper_plasma.frag',
    'shaders/wallpaper_orbs.frag',
    'shaders/wallpaper_grid.frag',
  ];

  @override
  State<ShaderWallpaper> createState() => _ShaderWallpaperState();
}

class _ShaderWallpaperState extends State<ShaderWallpaper>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  ui.FragmentShader? _shader;
  late final Ticker _ticker;

  final ValueNotifier<double> _time = ValueNotifier<double>(0);
  final ValueNotifier<Offset> _mouse = ValueNotifier<Offset>(
    const Offset(0.5, 0.5),
  );
  final ValueNotifier<int> _clickSignal = ValueNotifier<int>(0);

  Offset _clickPos = const Offset(0.5, 0.5);
  double _clickStart = -10;
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadShader();
    _ticker = createTicker((elapsed) {
      _time.value = elapsed.inMicroseconds / 1e6;
    })..start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Returning from another app can invalidate the GPU shader (it would
      // otherwise paint nothing → a white screen). Recreate it and resume the
      // animation.
      if (!_ticker.isActive) _ticker.start();
      _loadShader();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.inactive) {
      if (_ticker.isActive) _ticker.stop();
    }
  }

  Future<void> _loadShader() async {
    try {
      final index = widget.variant.clamp(0, ShaderWallpaper.assets.length - 1);
      final program = await ui.FragmentProgram.fromAsset(
        ShaderWallpaper.assets[index],
      );
      if (!mounted) return;
      setState(() {
        _shader?.dispose();
        _shader = program.fragmentShader();
      });
    } catch (e) {
      // Never leave the screen blank if the shader fails to (re)compile —
      // fall back to the themed gradient (handled by a null shader in build).
      debugPrint('ShaderWallpaper load failed: $e');
      if (!mounted) return;
      setState(() {
        _shader?.dispose();
        _shader = null;
      });
    }
  }

  @override
  void didUpdateWidget(ShaderWallpaper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.variant != widget.variant) {
      _loadShader();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _shader?.dispose();
    _time.dispose();
    _mouse.dispose();
    _clickSignal.dispose();
    super.dispose();
  }

  void _updateMouse(Offset local) {
    if (_size.width <= 0 || _size.height <= 0) return;
    _mouse.value = Offset(
      (local.dx / _size.width).clamp(0.0, 1.0),
      (local.dy / _size.height).clamp(0.0, 1.0),
    );
  }

  void _onTap(Offset local) {
    if (_size.width <= 0 || _size.height <= 0) return;
    _clickPos = Offset(
      (local.dx / _size.width).clamp(0.0, 1.0),
      (local.dy / _size.height).clamp(0.0, 1.0),
    );
    _clickStart = _time.value;
    _clickSignal.value++;
  }

  double _clickIntensity() {
    final dt = _time.value - _clickStart;
    return (1.0 - dt / 0.8).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = constraints.biggest;
        final shader = _shader;
        final Widget wallpaper = shader == null
            // Themed fallback until the shader compiles / loads.
            ? DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.background,
                      widget.colorA.withValues(alpha: 0.3),
                    ],
                  ),
                ),
              )
            : CustomPaint(
                size: Size.infinite,
                painter: _ShaderPainter(
                  shader: shader,
                  time: _time,
                  mouse: _mouse,
                  clickSignal: _clickSignal,
                  clickIntensity: _clickIntensity,
                  clickPos: () => _clickPos,
                  colorA: widget.colorA,
                  colorB: widget.colorB,
                  colorC: widget.colorC,
                  background: widget.background,
                ),
              );

        // Observe hover + clicks at the top without consuming them, so the
        // wallpaper reacts to the mouse while front content stays interactive.
        return MouseRegion(
          opaque: false,
          onHover: (e) => _updateMouse(e.localPosition),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (e) => _onTap(e.localPosition),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(child: wallpaper),
                if (widget.child != null) Positioned.fill(child: widget.child!),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ShaderPainter extends CustomPainter {
  _ShaderPainter({
    required this.shader,
    required this.time,
    required this.mouse,
    required this.clickSignal,
    required this.clickIntensity,
    required this.clickPos,
    required this.colorA,
    required this.colorB,
    required this.colorC,
    required this.background,
  }) : super(repaint: Listenable.merge([time, mouse, clickSignal]));

  final ui.FragmentShader shader;
  final ValueListenable<double> time;
  final ValueListenable<Offset> mouse;
  final Listenable clickSignal;
  final double Function() clickIntensity;
  final Offset Function() clickPos;
  final Color colorA;
  final Color colorB;
  final Color colorC;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final m = mouse.value;
    final cp = clickPos();

    var i = 0;
    shader.setFloat(i++, size.width);
    shader.setFloat(i++, size.height);
    shader.setFloat(i++, time.value);
    shader.setFloat(i++, m.dx);
    shader.setFloat(i++, m.dy);
    shader.setFloat(i++, clickIntensity());
    shader.setFloat(i++, cp.dx);
    shader.setFloat(i++, cp.dy);
    i = _setColor(i, colorA);
    i = _setColor(i, colorB);
    i = _setColor(i, colorC);
    i = _setColor(i, background);

    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  int _setColor(int i, Color c) {
    shader.setFloat(i++, c.r);
    shader.setFloat(i++, c.g);
    shader.setFloat(i++, c.b);
    return i;
  }

  @override
  bool shouldRepaint(_ShaderPainter oldDelegate) =>
      oldDelegate.shader != shader ||
      oldDelegate.colorA != colorA ||
      oldDelegate.colorB != colorB ||
      oldDelegate.colorC != colorC ||
      oldDelegate.background != background;
}
