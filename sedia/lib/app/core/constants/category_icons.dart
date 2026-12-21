import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Pemetaan kunci ikon (disimpan di database) ke [IconData].
///
/// Kunci disimpan sebagai teks agar data tetap valid walau paket ikon berganti.
abstract final class CategoryIcons {
  static const Map<String, IconData> all = {
    'wheat': LucideIcons.wheat,
    'droplet': LucideIcons.droplet,
    'candy': LucideIcons.candy,
    'soup': LucideIcons.soup,
    'cookie': LucideIcons.cookie,
    'cupSoda': LucideIcons.cupSoda,
    'egg': LucideIcons.egg,
    'milk': LucideIcons.milk,
    'cigarette': LucideIcons.cigarette,
    'flame': LucideIcons.flame,
    'coffee': LucideIcons.coffee,
    'sparkles': LucideIcons.sparkles,
    'shoppingCart': LucideIcons.shoppingCart,
    'package': LucideIcons.package,
  };

  static IconData of(String? key) => all[key] ?? LucideIcons.package;
}
