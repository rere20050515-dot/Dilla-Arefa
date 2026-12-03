import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'stock_riverpod.dart';
import '../models/item_model.dart';
import '../services/auth_service.dart';
import '../utils/responsive_helper.dart';
import '../widgets/item_form_dialog.dart';

class StockRiverpodScreen extends ConsumerWidget {
  const StockRiverpodScreen({super.key});

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => ItemFormDialog(
        title: 'Tambah Barang Baru',
        stockLabel: 'Stok Awal',
        submitLabel: 'Simpan',
        onSubmit: (name, stock) =>
            ref.read(stockRiverpodProvider.notifier).addNewItem(name, stock),
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref, ItemModel item) {
    showDialog(
      context: context,
      builder: (_) => ItemFormDialog(
        title: 'Edit Barang',
        stockLabel: 'Jumlah Stok',
        submitLabel: 'Perbarui',
        initialName: item.name,
        initialStock: item.stock,
        onSubmit: (name, stock) => ref
            .read(stockRiverpodProvider.notifier)
            .editItem(item.id, name, stock),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Hapus Barang'),
          content: const Text(
            'Apakah Anda yakin ingin menghapus barang ini?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                try {
                  await ref
                      .read(stockRiverpodProvider.notifier)
                      .deleteItem(id);

                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menghapus barang: $e')),
                  );
                }
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildItemCard(
    BuildContext context,
    WidgetRef ref,
    ItemModel item,
    bool isAdmin,
    bool isMobile,
  ) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.deepPurple.shade50,
                  child: const Icon(Icons.inventory, color: Colors.deepPurple),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Semantics(
                        label: 'Jumlah stok barang ${item.name}',
                        value: '${item.stock} unit',
                        child: Text(
                          'Sisa Stok: ${item.stock} unit',
                          style: TextStyle(
                            color: item.stock == 0
                                ? Colors.red.shade700
                                : Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (item.stock == 0)
                  const Chip(
                    label: Text('Habis', style: TextStyle(fontSize: 11)),
                    backgroundColor: Color(0xFFFFE0E0),
                  ),
              ],
            ),
            const Divider(height: 24),
            Wrap(
              alignment: isMobile ? WrapAlignment.center : WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                Tooltip(
                  message: 'Kurangi stok ${item.name}',
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: item.stock > 0
                        ? () async {
                            try {
                              await ref
                                  .read(stockRiverpodProvider.notifier)
                                  .reduceStock(item.id);
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Gagal mengurangi stok: $e'),
                                ),
                              );
                            }
                          }
                        : null,
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: Colors.red,
                    ),
                    label: const Text('Kurangi Stok'),
                  ),
                ),
                if (isAdmin) ...[
                  Tooltip(
                    message: 'Tambah stok ${item.name}',
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () async {
                        try {
                          await ref
                              .read(stockRiverpodProvider.notifier)
                              .addStock(item.id);
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Gagal menambah stok: $e'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: Colors.green,
                      ),
                      label: const Text('Tambah Stok'),
                    ),
                  ),
                  Tooltip(
                    message: 'Edit barang ${item.name}',
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => _showEditDialog(context, ref, item),
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      label: const Text('Edit'),
                    ),
                  ),
                  Tooltip(
                    message: 'Hapus barang ${item.name}',
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => _confirmDelete(context, ref, item.id),
                      icon: const Icon(Icons.delete, color: Colors.red),
                      label: const Text('Hapus'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(stockRiverpodProvider);
    final bool isAdmin = AuthService().isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stok Barang (Riverpod)'),
        backgroundColor: Colors.teal.shade100,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 600;

          if (items.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada data barang',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: ResponsiveHelper.getContentWidth(
                  constraints.maxWidth,
                ),
              ),
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      'Daftar Barang Inventaris',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ...items.map(
                    (item) =>
                        _buildItemCard(context, ref, item, isAdmin, isMobile),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              tooltip: 'Tambah barang baru',
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              onPressed: () => _showAddDialog(context, ref),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
