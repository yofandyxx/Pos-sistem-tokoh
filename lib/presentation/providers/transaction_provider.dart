// ==========================================
// FILE: lib/presentation/providers/transaction_provider.dart
// ==========================================
import 'package:flutter/material.dart';

class TransactionProvider extends ChangeNotifier {
  List<Map<String, dynamic>> cart = [];

  // ============== TAMBAH KE CART ==============
  void addToCart(Map<String, dynamic> product) {
    int index = cart.indexWhere((e) => e['id'] == product['id']);
    int stock = _toInt(product['stock']);
    
    // Jika stok habis
    if (stock <= 0) return;
    
    if (index >= 0) {
      int currentQty = _toInt(cart[index]['qty']);
      // Tidak boleh melebihi stok
      if (currentQty >= stock) return;
      cart[index]['qty'] = currentQty + 1;
    } else {
      cart.add({
        ...product,
        'qty': 1,
      });
    }
    notifyListeners();
  }

  // =============== TAMBAH QTY ===============
  void increaseQty(int index) {
    int stock = _toInt(cart[index]['stock']);
    int qty = _toInt(cart[index]['qty']);
    if (qty >= stock) return;
    cart[index]['qty'] = qty + 1;
    notifyListeners();
  }

  // =============== KURANG QTY ===============
  void decreaseQty(int index) {
    int qty = _toInt(cart[index]['qty']);
    if (qty > 1) {
      cart[index]['qty'] = qty - 1;
    } else {
      cart.removeAt(index);
    }
    notifyListeners();
  }

  // ============== HAPUS ITEM ==============
  void removeItem(int index) {
    cart.removeAt(index);
    notifyListeners();
  }

  // ============== TOTAL ==============
  int get total {
    return cart.fold<int>(
      0,
      (sum, item) => sum + _toInt(item['price']) * _toInt(item['qty']),
    );
  }

  // ============== CLEAR ==============
  void clear() {
    cart.clear();
    notifyListeners();
  }

  // ============== HELPER ==============
  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}