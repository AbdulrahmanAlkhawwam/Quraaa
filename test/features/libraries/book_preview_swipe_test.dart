import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quraaa/features/libraries/presentation/widget/book_preview.dart';

void main() {
  Future<PageController> pump(
    WidgetTester tester, {
    TextDirection direction = TextDirection.ltr,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: direction,
          child: const BookPreviewViewer(
            title: 'Book',
            pages: <String>['a', 'b', 'c'],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    return tester.widget<PageView>(find.byType(PageView)).controller!;
  }

  testWidgets('one large swipe event turns the page', (tester) async {
    final PageController pages = await pump(tester);
    final TestGesture finger = await tester.startGesture(
      const Offset(780, 300),
    );
    await finger.moveBy(const Offset(-300, 0));
    await finger.moveBy(const Offset(-450, 0));
    await finger.up();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(pages.page!.round(), 1);
  });

  testWidgets('swiping left goes forward in Arabic too', (tester) async {
    final PageController pages = await pump(
      tester,
      direction: TextDirection.rtl,
    );
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1200);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(pages.page!.round(), 1);
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1200);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(pages.page!.round(), 0);
  });

  testWidgets('pinching still zooms', (tester) async {
    await pump(tester);
    final TestGesture a = await tester.startGesture(const Offset(380, 300));
    final TestGesture b = await tester.startGesture(const Offset(420, 300));
    await tester.pump();
    for (int i = 0; i < 6; i++) {
      await a.moveBy(const Offset(-20, 0));
      await b.moveBy(const Offset(20, 0));
    }
    await tester.pump();
    final InteractiveViewer viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer).first,
    );
    expect(
      viewer.transformationController!.value.getMaxScaleOnAxis(),
      greaterThan(1.2),
    );
    await a.up();
    await b.up();
    await tester.pump(const Duration(seconds: 1));
  });
}
