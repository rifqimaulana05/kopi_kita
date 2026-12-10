import 'package:flutter/foundation.dart';
import '../models/menu_item.dart';

class CartLine {
  final MenuItem menu;
  int quantity;
  CartLine(this.menu, this.quantity);
  int get subtotal => menu.price * quantity;
}

/// Keranjang belanja sementara (di memori) sebelum di-checkout jadi transaksi.
class CartService extends ChangeNotifier {
  CartService._();
  static final CartService instance = CartService._();

  final List<CartLine> _lines = [];

  List<CartLine> get lines => List.unmodifiable(_lines);
  bool get isEmpty => _lines.isEmpty;
  int get count => _lines.fold(0, (sum, l) => sum + l.quantity);
  int get total => _lines.fold(0, (sum, l) => sum + l.subtotal);

  void add(MenuItem menu, {int quantity = 1}) {
    final i = _lines.indexWhere((l) => l.menu.id == menu.id);
    if (i >= 0) {
      _lines[i].quantity += quantity;
    } else {
      _lines.add(CartLine(menu, quantity));
    }
    notifyListeners();
  }

  void setQuantity(CartLine line, int quantity) {
    if (quantity <= 0) {
      _lines.remove(line);
    } else {
      line.quantity = quantity;
    }
    notifyListeners();
  }

  void remove(CartLine line) {
    _lines.remove(line);
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}
