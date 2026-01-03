import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../Models/Product_buy_Model/cart_Model.dart';
import '../../Models/Product_buy_Model/product_Buy_Post_Model.dart';

const _cartKey = 'cart_items';

final currencyINR = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

class CartTotals {
  final double price; // sum of unit price * qty
  final double tax;   // sum of unit tax * qty
  final double fee;   // sum of unit fee * qty
  final double grand; // sum of unitTotal * qty

  const CartTotals({
    required this.price,
    required this.tax,
    required this.fee,
    required this.grand,
  });
}

class CartController extends StateNotifier<AsyncValue<List<CartItem>>> {
  CartController() : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cartKey);
      if (raw == null || raw.isEmpty) {
        state = const AsyncValue.data([]);
        return;
      }
      final items = CartItem.listFromJsonString(raw);
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() => _load();

  Future<void> _save(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cartKey, CartItem.listToJsonString(items));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
    state = const AsyncValue.data([]);
  }

  Future<void> setQty(String productCode, int qty) async {
    if (qty < 1) return;
    final current = state.value ?? [];
    final idx = current.indexWhere((e) => e.productCode == productCode);
    if (idx < 0) return;
    final updated = [...current];
    updated[idx] = updated[idx].copyWith(qty: qty);
    state = AsyncValue.data(updated);
    await _save(updated);
  }

  Future<void> increment(String productCode) async {
    final current = state.value ?? [];
    final idx = current.indexWhere((e) => e.productCode == productCode);
    if (idx < 0) return;
    final item = current[idx];
    await setQty(productCode, item.qty + 1);
  }

  Future<void> decrement(String productCode) async {
    final current = state.value ?? [];
    final idx = current.indexWhere((e) => e.productCode == productCode);
    if (idx < 0) return;
    final item = current[idx];
    if (item.qty <= 1) return;
    await setQty(productCode, item.qty - 1);
  }

  Future<void> remove(String productCode) async {
    final current = state.value ?? [];
    final updated = current.where((e) => e.productCode != productCode).toList();
    state = AsyncValue.data(updated);
    await _save(updated);
  }

  // Totals --------------------------------------------------------------------
  CartTotals computeTotals() {
    final items = state.value ?? [];
    double p = 0, t = 0, f = 0, g = 0;
    for (final i in items) {
      p += i.price * i.qty;
      t += i.tax * i.qty;
      f += i.platformFee * i.qty;
      g += i.unitTotal * i.qty;
    }
    return CartTotals(price: p, tax: t, fee: f, grand: g);
  }

  EkartOrder buildOrder({
    required int userId,
    required String address,
    double shipping = 0.0,
    double discount = 0.0,
    String paymentStatus = 'Pending',
    String orderStatus = 'New',
    bool isActive = true,
  }) {

    final t = computeTotals();
    final items = state.value ?? [];

    final deviceList = items
        .map((i) => DeviceItem(
      edgeId: i.edgeid,
      productName: i.productName,
      price: i.price,
      quantity: i.qty,
      manufacturer: 'Rax Tech International', // fill if available
    )).toList();

    return EkartOrder(
      ekartId: 0,
      userId: userId,
      orderId: '', // let server generate
      price: t.price,
      shipping: shipping,
      totalPrice: t.grand + shipping - discount,
      discount: discount,
      paymentStatus: paymentStatus,
      orderStatus: orderStatus,
      orderPlacedOn: DateTime.now(),
      address: address,
      deviceList: deviceList,
      isActive: isActive,
    );
  }

  int _edgeIdFromCode(String productCode) {
    // TODO: Map your productCode -> EdgeId if needed.
    return 0;
  }
}

final cartProvider = StateNotifierProvider<CartController, AsyncValue<List<CartItem>>>((ref) => CartController(),);

final cartTotalsProvider = Provider<CartTotals>((ref) {
  final items = ref.watch(cartProvider).value ?? [];
  double p = 0, t = 0, f = 0, g = 0;
  for (final i in items) {
    p += i.price * i.qty;
    t += i.tax * i.qty;
    f += i.platformFee * i.qty;
    g += i.unitTotal * i.qty;
  }
  return CartTotals(price: p, tax: t, fee: f, grand: g);
});
