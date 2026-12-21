import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/debouncer.dart';
import '../../../data/models/product.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/product_tile.dart';
import '../../../widgets/state_views.dart';
import '../../scanner/scanner_launcher.dart';

/// Bottom sheet pencarian barang untuk form mutasi.
abstract final class ProductPickerSheet {
  static Future<Product?> show({
    required Future<List<Product>> Function(String query) search,
    required Future<Product?> Function(String barcode) findByBarcode,
  }) {
    return AppBottomSheet.show<Product>(
      title: 'Pilih barang',
      scrollable: false,
      child: _PickerBody(search: search, findByBarcode: findByBarcode),
    );
  }
}

class _PickerBody extends StatefulWidget {
  const _PickerBody({required this.search, required this.findByBarcode});

  final Future<List<Product>> Function(String query) search;
  final Future<Product?> Function(String barcode) findByBarcode;

  @override
  State<_PickerBody> createState() => _PickerBodyState();
}

class _PickerBodyState extends State<_PickerBody> {
  final _debouncer = Debouncer(AppConstants.searchDebounce);
  final _searchController = TextEditingController();
  late Future<List<Product>> _results = widget.search('');

  void _onChanged(String value) {
    _debouncer.run(() {
      if (mounted) setState(() => _results = widget.search(value));
    });
  }

  /// Scan barcode: kalau barangnya ada langsung dipilih, kalau tidak
  /// kodenya ditampilkan di kolom pencarian (hasil kosong = belum terdaftar).
  Future<void> _scan() async {
    final code = await pickBarcode();
    if (code == null || code.isEmpty || !mounted) return;
    final found = await widget.findByBarcode(code);
    if (found != null) {
      Get.back(result: found);
      return;
    }
    _searchController.text = code;
    setState(() => _results = widget.search(code));
  }

  @override
  void dispose() {
    _debouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.6,
      child: Column(
        children: [
          AppSearchField(
            controller: _searchController,
            onChanged: _onChanged,
            autofocus: true,
            onScan: _scan,
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _results,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data ?? const [];
                if (items.isEmpty) {
                  return const EmptyState(
                    title: 'Barang tidak ditemukan',
                    message:
                        'Coba kata kunci lain. Barcode yang belum terdaftar bisa ditambahkan di menu Barang.',
                    compact: true,
                  );
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (_, i) => ProductTile(
                    product: items[i],
                    onTap: () => Get.back(result: items[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
