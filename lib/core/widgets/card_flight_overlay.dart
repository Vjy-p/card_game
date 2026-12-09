import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui';

import 'package:card_game/core/responsive/get_device.dart';
import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/core/theme/card_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// Shared geometry helpers for resolving table card positions across offline
/// and online games.
abstract final class CardFlightGeometry {
  static const double _handCardWidth = 65.0;
  static const double _handCardAspectRatio = 0.656;

  /// Returns the global center of the widget attached to [key], or `null` if
  /// not mounted or not yet laid out.
  static Offset? centerOf(GlobalKey? key) {
    final renderObject = key?.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    return renderObject.localToGlobal(renderObject.size.center(Offset.zero));
  }

  static ({double startLeft, double step, double handWidth, double handHeight})?
  _handMetrics(GlobalKey handKey, int cardCount) {
    final context = handKey.currentContext;
    final renderObject = context?.findRenderObject();
    if (context == null ||
        renderObject is! RenderBox ||
        !renderObject.hasSize) {
      return null;
    }

    final isMobile = GetDevice.isMobile(context);
    final isTablet = GetDevice.isTablet(context);
    final maxStep = isMobile ? 26.0 : isTablet ? 34.0 : 48.0;
    final handWidth = renderObject.size.width;
    final handHeight = renderObject.size.height;

    final availableSpan = (handWidth - _handCardWidth - 8).clamp(
      0.0,
      double.infinity,
    );
    final step = cardCount <= 1
        ? 0.0
        : (availableSpan / (cardCount - 1)).clamp(12.0, maxStep);
    final totalWidth = cardCount == 0
        ? 0.0
        : _handCardWidth + step * (cardCount - 1);
    final startLeft = ((handWidth - totalWidth) / 2).clamp(
      0.0,
      double.infinity,
    );

    return (
      startLeft: startLeft,
      step: step,
      handWidth: handWidth,
      handHeight: handHeight,
    );
  }

  /// Resolves the target center on the right side of the user's cards (just
  /// above/on the action bar) for incoming drawn cards.
  static Offset? userHandRightTarget({
    required GlobalKey handKey,
    GlobalKey? actionBarKey,
    required int cardCount,
  }) {
    final renderObject = handKey.currentContext?.findRenderObject();
    final metrics = _handMetrics(handKey, cardCount);
    if (renderObject is RenderBox && renderObject.hasSize && metrics != null) {
      final localX = cardCount <= 0
          ? metrics.handWidth * 0.68
          : (metrics.startLeft +
                    (cardCount - 1) * metrics.step +
                    _handCardWidth / 2)
                .clamp(
                  _handCardWidth / 2,
                  math.max<double>(
                    _handCardWidth / 2,
                    metrics.handWidth - _handCardWidth / 2,
                  ),
                );
      final localY = (metrics.handHeight * 0.42).clamp(0.0, metrics.handHeight);
      return renderObject.localToGlobal(Offset(localX, localY));
    }

    final barBox = actionBarKey?.currentContext?.findRenderObject();
    if (barBox is RenderBox && barBox.hasSize) {
      return barBox.localToGlobal(
        Offset(barBox.size.width * 0.72, 0),
      );
    }
    return null;
  }

  /// Resolves the global center of a specific card slot in the user's hand,
  /// accounting for the selected-card lift offset (`top: -40`).
  static Offset? userHandCardCenter({
    required GlobalKey handKey,
    GlobalKey? actionBarKey,
    required int index,
    required int cardCount,
    bool isSelected = true,
  }) {
    final renderObject = handKey.currentContext?.findRenderObject();
    final metrics = _handMetrics(handKey, cardCount);
    if (renderObject is RenderBox &&
        renderObject.hasSize &&
        metrics != null &&
        index >= 0 &&
        index < cardCount) {
      const cardHeight = _handCardWidth / _handCardAspectRatio;
      final localX =
          metrics.startLeft + index * metrics.step + _handCardWidth / 2;
      final localY = (isSelected ? -40.0 : 0.0) + cardHeight / 2;
      return renderObject.localToGlobal(Offset(localX, localY));
    }

    final barBox = actionBarKey?.currentContext?.findRenderObject();
    if (barBox is RenderBox && barBox.hasSize) {
      return barBox.localToGlobal(
        Offset(barBox.size.width * 0.5, 0),
      );
    }
    return centerOf(handKey);
  }
}

/// Describes a single card flight animation to be played by [CardFlightOverlay].
class CardFlightSpec {
  const CardFlightSpec({
    required this.resolveStart,
    required this.resolveEnd,
    required this.frontBuilder,
    required this.backBuilder,
    this.startScale = 1.0,
    this.endScale = 1.0,
    this.startAngle = 0.0,
    this.endAngle = 0.0,
    this.startFaceUp = true,
    this.flipToFront = false,
    this.duration = const Duration(milliseconds: 420),
    this.onStart,
    this.onFinish,
  });

  final Offset? Function() resolveStart;
  final Offset? Function() resolveEnd;
  final WidgetBuilder frontBuilder;
  final WidgetBuilder backBuilder;
  final double startScale;
  final double endScale;
  final double startAngle;
  final double endAngle;
  final bool startFaceUp;
  final bool flipToFront;
  final Duration duration;
  final VoidCallback? onStart;
  final VoidCallback? onFinish;
}

/// Overlay that executes queued [CardFlightSpec] animations along smooth
/// quadratic Bezier arcs with perspective 3D card flips and lift scaling.
class CardFlightOverlay extends StatefulWidget {
  const CardFlightOverlay({
    super.key,
    required this.onRegister,
    required this.onUnregister,
  });

  final void Function(Future<void> Function(CardFlightSpec spec) enqueue)
  onRegister;
  final VoidCallback onUnregister;

  @override
  State<CardFlightOverlay> createState() => _CardFlightOverlayState();
}

class _CardFlightOverlayState extends State<CardFlightOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final Queue<_QueuedFlight> _queue = Queue<_QueuedFlight>();
  final GlobalKey _overlayKey = GlobalKey();

  _ActiveFlight? _active;
  bool _processing = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    widget.onRegister(_enqueue);
  }

  @override
  void dispose() {
    _isDisposed = true;
    widget.onUnregister();
    for (final item in _queue) {
      item.spec.onFinish?.call();
      if (!item.completer.isCompleted) {
        item.completer.complete();
      }
    }
    _queue.clear();
    _active?.spec.onFinish?.call();
    _active = null;
    _controller.dispose();
    super.dispose();
  }

  Future<void> _enqueue(CardFlightSpec spec) {
    if (!mounted) {
      spec.onFinish?.call();
      return Future.value();
    }
    final completer = Completer<void>();
    _queue.add(_QueuedFlight(spec: spec, completer: completer));
    if (!_processing) {
      _processQueue();
    }
    return completer.future;
  }

  Offset? _toLocalOverlay(Offset? globalOffset) {
    if (globalOffset == null) return null;
    final renderObject = _overlayKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return globalOffset;
    }
    return renderObject.globalToLocal(globalOffset);
  }

  Future<void> _processQueue() async {
    _processing = true;
    while (_queue.isNotEmpty && mounted) {
      final item = _queue.removeFirst();
      final spec = item.spec;
      spec.onStart?.call();

      if (!mounted) break;
      final disabledAnimations =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      final start = _toLocalOverlay(spec.resolveStart());
      final end = _toLocalOverlay(spec.resolveEnd());

      if (disabledAnimations || start == null || end == null) {
        spec.onFinish?.call();
        if (!item.completer.isCompleted) {
          item.completer.complete();
        }
        continue;
      }

      // Speed up slightly when multiple flights are backlogged so catch-up
      // feels responsive.
      final effectiveDuration = _queue.length >= 2
          ? Duration(milliseconds: (spec.duration.inMilliseconds * 0.68).round())
          : spec.duration;
      _controller.duration = effectiveDuration;

      final control = _computeControlPoint(start, end);
      _active = _ActiveFlight(
        spec: spec,
        start: start,
        end: end,
        control: control,
      );
      if (mounted) setState(() {});

      try {
        await _controller.forward(from: 0.0).orCancel;
      } catch (_) {
        // Ignore ticker cancellation on dispose.
      } finally {
        if (!_isDisposed) {
          _controller.reset();
          _active = null;
          spec.onFinish?.call();
          if (mounted) setState(() {});
        }
        if (!item.completer.isCompleted) {
          item.completer.complete();
        }
      }
    }
    _processing = false;
  }

  Offset _computeControlPoint(Offset start, Offset end) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final dist = math.sqrt(dx * dx + dy * dy);
    final arcLift = (dist * 0.18).clamp(34.0, 92.0);
    final mid = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
    final topArcY = math.min(start.dy, end.dy) - arcLift;

    // Avoid arcing off the top edge when a top-seat card travels downward.
    if (topArcY < 24.0 && dx.abs() < 80.0) {
      return Offset(mid.dx + arcLift * 0.65, mid.dy);
    }
    return Offset(mid.dx, topArcY);
  }

  Offset _bezier(_ActiveFlight flight, double t) {
    final p0 = flight.start;
    final p1 = flight.control;
    final p2 = flight.end;
    final u = 1.0 - t;
    return Offset(
      u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
      u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardWidth = CardDimensions.width(context);
    final cardHeight = CardDimensions.height(context);

    return IgnorePointer(
      child: SizedBox.expand(
        key: _overlayKey,
        child: _active == null
            ? const SizedBox.shrink()
            : RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final active = _active;
                    if (active == null) return const SizedBox.shrink();

                    final t = Curves.easeOutCubic.transform(
                      _controller.value.clamp(0.0, 1.0),
                    );
                    final pos = _bezier(active, t);
                    final spec = active.spec;

                    final baseScale = lerpDouble(
                      spec.startScale,
                      spec.endScale,
                      t,
                    )!;
                    final liftScale = 1.0 + 0.12 * math.sin(math.pi * t);
                    final scale = baseScale * liftScale;

                    final tiltDirection = active.end.dx >= active.start.dx
                        ? 0.08
                        : -0.08;
                    final rotation =
                        lerpDouble(spec.startAngle, spec.endAngle, t)! +
                        math.sin(math.pi * t) * tiltDirection;

                    final opacity = Curves.easeOut.transform(
                      (_controller.value / 0.14).clamp(0.0, 1.0),
                    );

                    bool showFront = spec.startFaceUp;
                    double flipAngle = 0.0;
                    if (spec.flipToFront) {
                      const flipStart = 0.28;
                      const flipEnd = 0.72;
                      if (t <= flipStart) {
                        showFront = false;
                        flipAngle = 0.0;
                      } else if (t >= flipEnd) {
                        showFront = true;
                        flipAngle = 0.0;
                      } else {
                        final flipT = (t - flipStart) / (flipEnd - flipStart);
                        if (flipT < 0.5) {
                          showFront = false;
                          flipAngle = flipT * math.pi;
                        } else {
                          showFront = true;
                          flipAngle = (flipT - 1.0) * math.pi;
                        }
                      }
                    }

                    final faceWidget = showFront
                        ? spec.frontBuilder(context)
                        : spec.backBuilder(context);

                    final flipTransform = Matrix4.identity()
                      ..setEntry(3, 2, 0.0015)
                      ..rotateY(flipAngle);

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: pos.dx - cardWidth / 2,
                          top: pos.dy - cardHeight / 2,
                          child: Opacity(
                            opacity: opacity,
                            child: Transform.rotate(
                              angle: rotation,
                              alignment: Alignment.center,
                              child: Transform.scale(
                                scale: scale,
                                alignment: Alignment.center,
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: flipTransform,
                                  child: Material(
                                    color: AppColors.transparent,
                                    elevation: 10 + 6 * math.sin(math.pi * t),
                                    borderRadius: BorderRadius.circular(10),
                                    child: SizedBox(
                                      width: cardWidth,
                                      height: cardHeight,
                                      child: faceWidget,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
      ),
    );
  }
}

class _QueuedFlight {
  const _QueuedFlight({required this.spec, required this.completer});

  final CardFlightSpec spec;
  final Completer<void> completer;
}

class _ActiveFlight {
  const _ActiveFlight({
    required this.spec,
    required this.start,
    required this.end,
    required this.control,
  });

  final CardFlightSpec spec;
  final Offset start;
  final Offset end;
  final Offset control;
}
