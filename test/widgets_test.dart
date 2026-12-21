import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sedia/app/data/models/enums.dart';
import 'package:sedia/app/widgets/state_views.dart';
import 'package:sedia/app/widgets/stock_status_badge.dart';
import 'package:sedia/app/widgets/stock_status_bar.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('StockStatusBadge menampilkan label status', (tester) async {
    await tester.pumpWidget(_wrap(const StockStatusBadge(status: StockStatus.low)));
    expect(find.text('Menipis'), findsOneWidget);
  });

  testWidgets('EmptyState menjalankan aksi saat tombol ditekan', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        EmptyState(
          title: 'Belum ada barang',
          message: 'Tambahkan barang pertama.',
          actionLabel: 'Tambah barang',
          onAction: () => tapped = true,
        ),
      ),
    );
    expect(find.text('Belum ada barang'), findsOneWidget);
    await tester.tap(find.text('Tambah barang'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('StockStatusBar menggambar segmen sesuai porsi dan terlihat', (tester) async {
    await tester.pumpWidget(
      _wrap(const SizedBox(width: 300, child: StockStatusBar(safe: 3, low: 1, empty: 0))),
    );
    final segmentFinder = find.descendant(of: find.byType(StockStatusBar), matching: find.byType(ColoredBox));
    final segments = tester.widgetList<ColoredBox>(segmentFinder).toList();
    // 3 aman + 1 menipis → 2 segmen (habis = 0 tidak digambar).
    expect(segments.map((b) => b.color), [StockStatus.safe.color, StockStatus.low.color]);
    for (final segment in segments) {
      expect(tester.getSize(find.byWidget(segment)).height, 10);
    }
    final safeWidth = tester.getSize(find.byWidget(segments[0])).width;
    final lowWidth = tester.getSize(find.byWidget(segments[1])).width;
    expect(safeWidth, closeTo(lowWidth * 3, 1));
  });
}
