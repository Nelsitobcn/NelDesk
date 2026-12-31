import 'package:flutter/widgets.dart';
import 'package:flutter_hbb/common/widgets/nel_touch_scroll.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late int x, y, calls;
  late NelTouchScroller s;
  setUp(() {
    x = y = calls = 0;
    s = NelTouchScroller((dx, dy) {
      x += dx;
      y += dy;
      calls++;
    });
  });

  test('slow movement loses no fractions', () {
    for (var i = 0; i < 100; i++) {
      s.drag(const Offset(0, 0.25));
    }
    expect(y, 25);
    expect(x, 0);
  });

  test('a mostly vertical slide does not drift sideways', () {
    for (var i = 0; i < 20; i++) {
      s.drag(const Offset(3, -10));
    }
    expect(x, 0);
    expect(y, -200);
  });

  testWidgets('fling keeps direction, slows down and ends', (t) async {
    s.fling(const Offset(0, -1000));
    await t.pump(const Duration(milliseconds: 200));
    final first = y;
    expect(first, lessThan(-100));
    await t.pump(const Duration(milliseconds: 200));
    expect((y - first).abs(), lessThan(first.abs()));
    await t.pump(const Duration(seconds: 5));
    expect(s.isFlinging, isFalse);
    expect(y, inInclusiveRange(-520, -400));
  });

  testWidgets('touching again stops the content at once', (t) async {
    s.fling(const Offset(0, 2000));
    await t.pump(const Duration(milliseconds: 100));
    expect(s.stop(), isTrue);
    final at = calls;
    await t.pump(const Duration(seconds: 1));
    expect(calls, at);
    expect(s.stop(), isFalse);
  });

  testWidgets('a slow release has no inertia', (t) async {
    s.fling(const Offset(0, 40));
    expect(s.isFlinging, isFalse);
  });
}
