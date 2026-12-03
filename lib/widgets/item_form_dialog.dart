import 'package:flutter/material.dart';
import '../utils/stock_validator.dart';

/// Dialog form responsif untuk menambah atau mengubah data barang.
class ItemFormDialog extends StatefulWidget {
  final String title;
  final String stockLabel;
  final String submitLabel;
  final String initialName;
  final int? initialStock;
  final Future<void> Function(String name, int stock) onSubmit;

  const ItemFormDialog({
    super.key,
    required this.title,
    required this.stockLabel,
    required this.submitLabel,
    this.initialName = '',
    this.initialStock,
    required this.onSubmit,
  });

  @override
  State<ItemFormDialog> createState() => _ItemFormDialogState();
}

class _ItemFormDialogState extends State<ItemFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _stockController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _stockController = TextEditingController(
      text: widget.initialStock != null ? widget.initialStock.toString() : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final name = _nameController.text.trim();
    final stock = int.tryParse(_stockController.text.trim());

    if (!StockValidator.isValidItem(name, stock)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data barang tidak valid!')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await widget.onSubmit(name, stock!);
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan data: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Barang',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.inventory_2),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _stockController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: widget.stockLabel,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.numbers),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _handleSubmit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(widget.submitLabel),
        ),
      ],
    );
  }
}
