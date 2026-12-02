import 'dart:ui' as ui;

import 'package:dienstplan/presentation/widgets/common/glass_sheet_backdrop.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _quadrants() => const Row(
  children: [
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: ColoredBox(color: Color(0xffff0000))),
          Expanded(child: ColoredBox(color: Color(0xff00ff00))),
        ],
      ),
    ),
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: ColoredBox(color: Color(0xff0000ff))),
          Expanded(child: ColoredBox(color: Color(0xffffff00))),
        ],
      ),
    ),
  ],
);

void main() {
  testWidgets('bounds blurred storage without reducing the sharp scene', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: key, child: _quadrants()),
      ),
    );
    await tester.pumpAndSettle();
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    for (final ratio in [.75, 3.0]) {
      final snapshot = (await tester.runAsync(
        () => GlassSheetSnapshot.capture(boundary, ratio),
      ))!;
      try {
        expect(snapshot.original.width, (200 * ratio).ceil());
        expect(snapshot.original.height, (200 * ratio).ceil());
        expect(
          snapshot.blurred.width * snapshot.blurred.height,
          lessThanOrEqualTo(200 * 200),
        );
        expect(
          snapshot.blurred.width,
          lessThanOrEqualTo(snapshot.original.width),
        );
      } finally {
        snapshot.dispose();
      }
    }
  });

  testWidgets('keeps the same logical blur radius across capture densities', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(600, 600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: key, child: _quadrants()),
      ),
    );
    await tester.pumpAndSettle();
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final samples = <List<int>>[];
    for (final ratio in [1.0, 3.0]) {
      final snapshot = (await tester.runAsync(
        () => GlassSheetSnapshot.capture(boundary, ratio),
      ))!;
      try {
        final bytes = (await tester.runAsync(
          () => snapshot.blurred.toByteData(format: ui.ImageByteFormat.rawRgba),
        ))!;
        final density = snapshot.blurred.width / 200;
        samples.add([
          for (final x in [93, 96, 99, 102, 105])
            for (final channel in [0, 2])
              bytes.getUint8(
                (((50.5 * density).floor() * snapshot.blurred.width +
                            ((x + .5) * density).floor()) *
                        4) +
                    channel,
              ),
        ]);
      } finally {
        snapshot.dispose();
      }
    }
    for (var index = 0; index < samples.first.length; index++) {
      expect(samples.last[index], closeTo(samples.first[index], 8));
    }
  });

  testWidgets(
    'cloned backdrop samples the same screen region on a high-DPI sheet',
    (tester) async {
      tester.view.physicalSize = const Size(600, 600);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final sceneKey = GlobalKey();
      final sheetKey = GlobalKey();
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (c) {
              context = c;
              return RepaintBoundary(key: sceneKey, child: _quadrants());
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final boundary =
          sceneKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final snapshot = (await tester.runAsync(
        () => GlassSheetSnapshot.capture(boundary, 3),
      ))!;
      final session = GlassSheetSession(snapshot.clone(), () {});
      snapshot.dispose();
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => GlassSheetScope(
          session: session,
          child: RepaintBoundary(
            key: sheetKey,
            child: const AppGlassSheetBackdrop(
              child: SizedBox(width: 200, height: 80),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final sheet =
          sheetKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = (await tester.runAsync(() => sheet.toImage()))!;
      final bytes = (await tester.runAsync(
        () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
      ))!;
      for (final (x, expected) in [
        (50, [0, 255, 0]),
        (150, [255, 255, 0]),
      ]) {
        final offset = (40 * image.width + x) * 4;
        for (var channel = 0; channel < 3; channel++) {
          expect(
            bytes.getUint8(offset + channel),
            closeTo(expected[channel], 3),
          );
        }
      }
      image.dispose();
      await tester.pumpWidget(const SizedBox());
      session.finish();
    },
  );
}
