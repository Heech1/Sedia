import '../../core/utils/formatters.dart';
import '../../data/models/report_models.dart';
import '../../widgets/app_bar_chart.dart';

/// Ubah arus stok harian menjadi batang grafik (Beranda dan Laporan).
///
/// Sampai 7 hari: satu batang per hari. Lebih dari itu (mis. 30 hari)
/// diringkas per minggu agar batang tetap terbaca.
List<BarGroup> flowChartGroups(List<DailyFlow> flow) {
  if (flow.length <= 7) {
    return flow
        .map((d) => BarGroup(label: Formatters.dayName(d.date), primary: d.inQty, secondary: d.outQty))
        .toList();
  }
  final weeks = <BarGroup>[];
  for (var i = 0; i < flow.length; i += 7) {
    final week = flow.sublist(i, (i + 7).clamp(0, flow.length));
    weeks.add(
      BarGroup(
        label: Formatters.dateShort(week.first.date),
        primary: week.fold(0, (sum, d) => sum + d.inQty),
        secondary: week.fold(0, (sum, d) => sum + d.outQty),
      ),
    );
  }
  return weeks;
}
