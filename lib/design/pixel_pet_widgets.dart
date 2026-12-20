import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../core/constants/pixel_pets.dart';
import '../core/constants/strings.dart';
import '../core/utils/sound_manager.dart';
import 'desktop_colors.dart';
import 'theme_provider.dart';

Color? _resolveToken(String token, DesktopColors p) {
  switch (token) {
    case '.':
      return null;
    case 'A':
      return p.accent;
    case 'F':
      return p.fg;
    case 'B':
      return p.border;
    case 'W':
      return const Color(0xFFFFFFFF);
    case 'D':
      return const Color(0xFF161616);
    case 'P':
      return const Color(0xFFFF77AA);
    case 'R':
      return const Color(0xFFFF5555);
    case 'G':
      return const Color(0xFF55FF55);
    case 'O':
      return const Color(0xFFFFAA33);
    default:
      return p.accent;
  }
}

class _PetSpritePainter extends CustomPainter {
  final PixelPetDef def;
  final DesktopColors palette;
  final int pixelScale;
  final bool flipX;
  final int frameIdx;

  _PetSpritePainter({
    required this.def,
    required this.palette,
    required this.pixelScale,
    required this.flipX,
    required this.frameIdx,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final frame = def.frames[frameIdx % def.frames.length];
    final paint = Paint()..style = PaintingStyle.fill;
    for (int y = 0; y < 12; y++) {
      final row = y < frame.length ? frame[y] : '';
      for (int x = 0; x < 12; x++) {
        final ch = x < row.length ? row[x] : '.';
        final col = _resolveToken(ch, palette);
        if (col == null) continue;
        paint.color = col;
        final drawX = flipX ? 11 - x : x;
        canvas.drawRect(
          Rect.fromLTWH(
            drawX * pixelScale.toDouble(),
            y * pixelScale.toDouble(),
            pixelScale.toDouble(),
            pixelScale.toDouble(),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PetSpritePainter old) =>
      old.def.id != def.id ||
      old.palette.accent != palette.accent ||
      old.palette.fg != palette.fg ||
      old.palette.border != palette.border ||
      old.pixelScale != pixelScale ||
      old.flipX != flipX ||
      old.frameIdx != frameIdx;
}

class PixelPetSprite extends StatelessWidget {
  final String petType;
  final DesktopColors palette;
  final int pixelScale;
  final bool flipX;
  final int frameIdx;
  final int jumpOffset;

  const PixelPetSprite({
    super.key,
    required this.petType,
    required this.palette,
    this.pixelScale = 2,
    this.flipX = false,
    this.frameIdx = 0,
    this.jumpOffset = 0,
  });

  @override
  Widget build(BuildContext context) {
    final def = PixelPets.get(petType);
    final dim = 12.0 * pixelScale;
    final sprite = CustomPaint(
      size: Size(dim, dim),
      painter: _PetSpritePainter(
        def: def,
        palette: palette,
        pixelScale: pixelScale,
        flipX: flipX,
        frameIdx: frameIdx,
      ),
    );
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, -jumpOffset.toDouble(), 0),
      width: dim,
      height: dim,
      child: sprite,
    );
  }
}

class PixelPetRoamer extends StatefulWidget {
  final String petType;
  final int petSize; // 1..5
  final int petSpeed; // 0..5
  final int reactionSignal;
  final bool compact;
  final VoidCallback? onOpenStudio;

  const PixelPetRoamer({
    super.key,
    required this.petType,
    required this.petSize,
    required this.petSpeed,
    this.reactionSignal = 0,
    this.compact = false,
    this.onOpenStudio,
  });

  @override
  State<PixelPetRoamer> createState() => _PixelPetRoamerState();
}

class _PixelPetRoamerState extends State<PixelPetRoamer>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  Duration? _lastElapsed;
  Timer? _frameTimer;
  Timer? _jumpTimer;
  Timer? _bubbleTimer;

  double _x = 16;
  int _dir = 1;
  int _frame = 0;
  bool _jumping = false;
  String _bubble = '';
  double _trackWidth = 300;

  int get _clampedSize => math.max(1, math.min(5, widget.petSize == 0 ? 2 : widget.petSize));
  int get _clampedSpeed => math.max(0, math.min(5, widget.petSpeed));
  int get _scale => widget.compact ? math.max(1, _clampedSize) : _clampedSize + 1;
  double get _spritePx => 12.0 * _scale;

  @override
  void initState() {
    super.initState();
    _startFrameTimer();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didUpdateWidget(covariant PixelPetRoamer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reactionSignal != widget.reactionSignal &&
        widget.reactionSignal > 0) {
      _triggerReaction('SAVED! ♥');
    }
    if (oldWidget.petSpeed != widget.petSpeed) {
      _startFrameTimer();
    }
    if (oldWidget.petType != widget.petType && _bubble.isNotEmpty) {
      _bubble = '';
    }
  }

  void _startFrameTimer() {
    _frameTimer?.cancel();
    final ms = _clampedSpeed == 0
        ? 520
        : math.max(120, 380 - _clampedSpeed * 50);
    _frameTimer = Timer.periodic(Duration(milliseconds: ms), (_) {
      if (!mounted) return;
      setState(() => _frame = (_frame + 1) % 2);
    });
  }

  void _onTick(Duration elapsed) {
    final last = _lastElapsed;
    _lastElapsed = elapsed;
    if (last == null) return;
    final speed = _clampedSpeed;
    if (speed == 0) return;
    final dt = math.min(0.05, (elapsed - last).inMicroseconds / 1000000.0);
    if (dt <= 0) return;
    const pxPerSec = [0.0, 18.0, 38.0, 65.0, 98.0, 145.0];
    final pps = pxPerSec[speed];
    final maxX = math.max(4.0, _trackWidth - _spritePx - 8);
    var next = _x + _dir * pps * dt;
    var dir = _dir;
    if (next >= maxX) {
      next = maxX;
      dir = -1;
    } else if (next <= 4) {
      next = 4.0;
      dir = 1;
    }
    setState(() {
      _x = next;
      _dir = dir;
    });
  }

  void _triggerReaction([String? customMsg]) {
    final def = PixelPets.get(widget.petType);
    final quote = customMsg ??
        def.quotes[math.Random().nextInt(def.quotes.length)];
    setState(() {
      _bubble = quote;
      _jumping = true;
    });
    SoundManager.playPetChirp(widget.petType);
    _jumpTimer?.cancel();
    _bubbleTimer?.cancel();
    _jumpTimer = Timer(const Duration(milliseconds: 260), () {
      if (mounted) setState(() => _jumping = false);
    });
    _bubbleTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted && _bubble == quote) setState(() => _bubble = '');
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frameTimer?.cancel();
    _jumpTimer?.cancel();
    _bubbleTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = DesktopColors.of(NobaroTheme.of(context).name);
    final def = PixelPets.get(widget.petType);
    final trackHeight =
        math.max(widget.compact ? 26.0 : 30.0, _spritePx + (widget.compact ? 6 : 10));

    return LayoutBuilder(
      builder: (context, constraints) {
        _trackWidth = constraints.maxWidth;
        final maxX = math.max(4.0, _trackWidth - _spritePx - 8);
        final left = _x.clamp(0.0, maxX).toDouble();
        return Container(
          height: trackHeight,
          decoration: BoxDecoration(
            color: p.bg,
            border: Border(top: BorderSide(color: p.border)),
          ),
          clipBehavior: Clip.hardEdge,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: left,
                bottom: 2,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _triggerReaction(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      PixelPetSprite(
                        petType: widget.petType,
                        palette: p,
                        pixelScale: _scale,
                        flipX: _dir == -1,
                        frameIdx: _frame,
                        jumpOffset: _jumping ? 6 : 0,
                      ),
                      if (_bubble.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(left: 6, bottom: 2),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          constraints: const BoxConstraints(maxWidth: 150),
                          decoration: BoxDecoration(
                            color: p.bgEdit,
                            border: Border.all(color: p.accent),
                          ),
                          child: Text(
                            _bubble,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: kMono,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: p.accent,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (widget.onOpenStudio != null)
                Positioned(
                  right: 6,
                  top: 1,
                  child: GestureDetector(
                    onTap: widget.onOpenStudio,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: p.bgBtn,
                        border: Border.all(color: p.border.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        '[${Strings.t(def.nameKey)}]',
                        style: TextStyle(
                          fontFamily: kMono,
                          fontSize: 10,
                          color: p.fgDim,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}


