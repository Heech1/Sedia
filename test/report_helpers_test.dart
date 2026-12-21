import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sedia/app/data/models/report_models.dart';
import 'package:sedia/app/modules/shared/flow_chart.dart';
import 'package:sedia/app/services/report_exporter.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  List<DailyFlow> days(int n) => List.generate(
    n,
    (i) => DailyFlow(date: DateTime(2026, 12, 2).add(Duration(days: i)), inQty: 1, outQty: 2),
  );

  group('flowChartGroups', () {
    test('7 hari: satu batang per hari', () {
      final groups = flowChartGroups(days(7));
      expect(groups, hasLength(7));
      expect(groups.first.primary, 1);
      expect(groups.first.secondary, 2);
    });

    test('30 hari diringkas per minggu, sisa hari jadi batang terakhir', () {
      final groups = flowChartGroups(days(30));
      expect(groups, hasLength(5)); // 7+7+7+7+2
      expect(groups.first.primary, 7);
      expect(groups.first.secondary, 14);
      expect(groups.last.primary, 2);
    });

    test('kosong tetap aman', () => expect(flowChartGroups(const []), isEmpty));
  });

  test('nama file ekspor memakai tanggal tanpa spasi', () {
    final name = ReportExporter.fileName('sedia-stok');
    expect(name, startsWith('sedia-stok-'));
    expect(name, endsWith('.csv'));
    expect(name.contains(' '), isFalse);
  });
}
