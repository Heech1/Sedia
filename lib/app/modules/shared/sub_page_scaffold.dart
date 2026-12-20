import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../widgets/circle_icon_button.dart';

/// Kerangka halaman turunan (bukan tab): tombol kembali bulat + judul.
class SubPageScaffold extends StatelessWidget {
  const SubPageScaffold({
    required this.title,
    required this.body,
    this.actions = const [],
    this.floatingActionButton,
    this.bottomBar,
    super.key,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs),
          child: Center(
            child: CircleIconButton(
              icon: LucideIcons.arrowLeft,
              onPressed: Get.back<void>,
              tooltip: 'Kembali',
              size: 40,
              background: AppColors.surface,
            ),
          ),
        ),
        title: Text(title),
        actions: [
          ...actions,
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      // Isi berhenti di atas tombol navigasi sistem (gesture bar / 3 tombol),
      // kecuali ada bottomBar yang sudah mengurus jarak bawahnya sendiri.
      body: SafeArea(top: false, bottom: bottomBar == null, child: body),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomBar,
    );
  }
}
