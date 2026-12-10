import 'cart_item_model.dart';

class CartService {
  final Map<int, CartItemModel> _items = {};

  List<CartItemModel> get items => _items.values.toList();

  int get itemCount =>
      _items.values.fold(0, (total, item) => total + item.quantity);

  double get totalPrice =>
      _items.values.fold(0.0, (total, item) => total + item.subtotal);

  bool get isEmpty => _items.isEmpty;

  void addItem(CartItemModel item) {
    final id = item.product.id;

    if (_items.containsKey(id)) {
      _items[id]!.quantity += item.quantity;
    } else {
      _items[id] = item;
    }
  }

  void updateQuantity(int productId, int quantity) {
    if (!_items.containsKey(productId)) return;

    if (quantity <= 0) {
      _items.remove(productId);
    } else {
      _items[productId]!.quantity = quantity;
    }
  }

  void removeItem(int productId) {
    _items.remove(productId);
  }

  void clear() {
    _items.clear();
  }
}
