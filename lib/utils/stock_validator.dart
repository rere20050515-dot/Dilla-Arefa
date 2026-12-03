class StockValidator {
  // ==========================================
  // VALIDASI NAMA BARANG
  // ==========================================
  static bool isValidName(String name) {
    return name.trim().isNotEmpty;
  }

  // ==========================================
  // VALIDASI JUMLAH STOK
  // ==========================================
  static bool isValidStock(int? stock) {
    return stock != null && stock >= 0;
  }

  // ==========================================
  // VALIDASI PENGURANGAN STOK
  // ==========================================
  static bool canReduceStock(int stock) {
    return stock > 0;
  }

  // ==========================================
  // VALIDASI KESELURUHAN DATA BARANG
  // ==========================================
  static bool isValidItem(String name, int? stock) {
    return isValidName(name) && isValidStock(stock);
  }
}
