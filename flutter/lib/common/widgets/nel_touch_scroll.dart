import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

/// NelDesk: turns finger movement into smooth remote scrolling, with the
/// inertia of an iPad list. It knows nothing about the session: [send] gets
/// whole remote points.
class NelTouchScroller {
  NelTouchScroller(this.send);

  final void Function(int x, int y) send;

  // UIScrollView's normal deceleration: speed kept per millisecond.
  static const double _keepPerMs = 0.998;
  static const int _tickMs = 16;
  static const double _minFling = 80; // points per second
  static const double _maxFling = 5000;
  static const double _stopSpeed = 15;
  // One axis wins when it is clearly stronger, so lists do not drift sideways.
  static const double _axisLockRatio = 1.6;

  Offset _unsent = Offset.zero;
  Offset _speed = Offset.zero;
  Timer? _timer;

  bool get isFlinging => _timer != null;

  /// Returns true if the content was still moving.
  bool stop() {
    final was = isFlinging;
    _timer?.cancel();
    _timer = null;
    _speed = Offset.zero;
    _unsent = Offset.zero;
    return was;
  }

  void drag(Offset delta) => _push(_lockAxis(delta));

  void fling(Offset pointsPerSecond) {
    var v = _lockAxis(pointsPerSecond);
    if (v.distance < _minFling) return;
    if (v.distance > _maxFling) v = v / v.distance * _maxFling;
    _timer?.cancel();
    _speed = v;
    _timer = Timer.periodic(const Duration(milliseconds: _tickMs), (_) {
      _push(_speed * (_tickMs / 1000));
      _speed *= pow(_keepPerMs, _tickMs).toDouble();
      if (_speed.distance < _stopSpeed) stop();
    });
  }

  Offset _lockAxis(Offset d) {
    if (d.dy.abs() >= d.dx.abs() * _axisLockRatio) return Offset(0, d.dy);
    if (d.dx.abs() >= d.dy.abs() * _axisLockRatio) return Offset(d.dx, 0);
    return d;
  }

  void _push(Offset d) {
    _unsent += d;
    final x = _unsent.dx.truncate();
    final y = _unsent.dy.truncate();
    if (x == 0 && y == 0) return;
    _unsent -= Offset(x.toDouble(), y.toDouble());
    send(x, y);
  }
}
