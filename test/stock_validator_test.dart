import 'package:flutter_test/flutter_test.dart';
import 'package:latihan_pert3/utils/stock_validator.dart';

void main() {
  group('PENGUJIAN STOCK VALIDATOR', () {
    // ==========================================
    // TEST 1: VALIDASI NAMA BARANG
    // ==========================================
    test('Nama barang harus diisi', () {
      expect(
        StockValidator.isValidName('Buku Tulis'),
        true,
      );

      expect(
        StockValidator.isValidName(''),
        false,
      );

      expect(
        StockValidator.isValidName(' '),
        false,
      );
    });

    // ==========================================
    // TEST 2: VALIDASI JUMLAH STOK
    // ==========================================
    test('Stok tidak boleh negatif', () {
      expect(
        StockValidator.isValidStock(20),
        true,
      );

      expect(
        StockValidator.isValidStock(0),
        true,
      );

      expect(
        StockValidator.isValidStock(-5),
        false,
      );

      expect(
        StockValidator.isValidStock(null),
        false,
      );
    });

    // ==========================================
    // TEST 3: VALIDASI PENGURANGAN STOK
    // ==========================================
    test('Stok hanya dapat dikurangi jika lebih dari nol', () {
      expect(
        StockValidator.canReduceStock(10),
        true,
      );

      expect(
        StockValidator.canReduceStock(1),
        true,
      );

      expect(
        StockValidator.canReduceStock(0),
        false,
      );
    });

    // ==========================================
    // TEST 4: VALIDASI KESELURUHAN BARANG
    // ==========================================
    test('Data barang harus memenuhi seluruh validasi', () {
      expect(
        StockValidator.isValidItem('Pulpen', 15),
        true,
      );

      expect(
        StockValidator.isValidItem('', 15),
        false,
      );

      expect(
        StockValidator.isValidItem('Pulpen', -2),
        false,
      );

      expect(
        StockValidator.isValidItem('', -2),
        false,
      );
    });
  });
}
