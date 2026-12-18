import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../services/database_helper.dart';

enum SortOption { newest, priceAsc, priceDesc, stockDesc }

class StoreProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<ProductModel> _products = [];
  final List<CartItemModel> _cart = [];
  final Set<int> _wishlistIds = {};
  List<OrderRecord> _orders = [];

  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  SortOption _sortOption = SortOption.newest;
  bool _onlyWishlist = false;

  static const List<String> categories = [
    'Semua',
    'Pakaian & Jersey',
    'Sepatu Olahraga',
    'Bola & Raket',
    'Alat Fitness & Gym',
  ];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  SortOption get sortOption => _sortOption;
  bool get onlyWishlist => _onlyWishlist;

  List<CartItemModel> get cartItems => List.unmodifiable(_cart);
  List<OrderRecord> get orders => List.unmodifiable(_orders);

  int get totalProducts => _products.length;
  int get totalStock => _products.fold(0, (sum, item) => sum + item.stock);
  int get cartCount => _cart.fold(0, (sum, item) => sum + item.quantity);
  int get cartTotalPrice => _cart.fold(0, (sum, item) => sum + item.subtotal);

  bool isWishlisted(int? id) => id != null && _wishlistIds.contains(id);

  int stockValueByCategory(String category) {
    return _products
        .where((p) => p.category == category)
        .fold(0, (sum, p) => sum + (p.price * p.stock));
  }

  int get totalStockValue {
    return _products.fold(0, (sum, p) => sum + (p.price * p.stock));
  }

  List<ProductModel> get filteredProducts {
    final list = _products.where((product) {
      final matchesCategory =
          _selectedCategory == 'Semua' || product.category == _selectedCategory;
      final query = _searchQuery.trim().toLowerCase();
      final matchesSearch = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
      final matchesWish = !_onlyWishlist || isWishlisted(product.id);
      return matchesCategory && matchesSearch && matchesWish;
    }).toList();

    switch (_sortOption) {
      case SortOption.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.stockDesc:
        list.sort((a, b) => b.stock.compareTo(a.stock));
      case SortOption.newest:
        break;
    }
    return list;
  }

  ProductModel? findProductById(int id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void toggleOnlyWishlist() {
    _onlyWishlist = !_onlyWishlist;
    notifyListeners();
  }

  void toggleWishlist(int id) {
    if (_wishlistIds.contains(id)) {
      _wishlistIds.remove(id);
    } else {
      _wishlistIds.add(id);
    }
    notifyListeners();
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _dbHelper.getProducts();
      _orders = await _dbHelper.getOrders();
    } catch (e) {
      _errorMessage = 'Gagal memuat data toko: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addProduct(ProductModel product) async {
    _errorMessage = null;
    try {
      await _dbHelper.insertProduct(product);
      await loadProducts();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah produk: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    _errorMessage = null;
    try {
      await _dbHelper.updateProduct(product);
      await loadProducts();
      _syncCartWithProducts();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui produk: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    _errorMessage = null;
    try {
      await _dbHelper.deleteProduct(id);
      _wishlistIds.remove(id);
      _cart.removeWhere((item) => item.product.id == id);
      await loadProducts();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus produk: $e';
      notifyListeners();
      return false;
    }
  }

  void _syncCartWithProducts() {
    for (var i = _cart.length - 1; i >= 0; i--) {
      final updated = findProductById(_cart[i].product.id ?? -1);
      if (updated == null || updated.stock <= 0) {
        _cart.removeAt(i);
      } else {
        _cart[i] = CartItemModel(
          product: updated,
          quantity: _cart[i].quantity.clamp(1, updated.stock),
        );
      }
    }
    notifyListeners();
  }

  String? addToCart(ProductModel product) {
    if (product.stock <= 0) return 'Stok produk sedang habis';
    final index = _cart.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      final currentQty = _cart[index].quantity;
      if (currentQty >= product.stock) {
        return 'Jumlah melebihi stok tersedia (${product.stock})';
      }
      _cart[index].quantity = currentQty + 1;
    } else {
      _cart.add(CartItemModel(product: product, quantity: 1));
    }
    notifyListeners();
    return null;
  }

  void incrementCartItem(int productId) {
    final index = _cart.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;
    if (_cart[index].quantity < _cart[index].product.stock) {
      _cart[index].quantity++;
      notifyListeners();
    }
  }

  void decrementCartItem(int productId) {
    final index = _cart.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;
    if (_cart[index].quantity > 1) {
      _cart[index].quantity--;
    } else {
      _cart.removeAt(index);
    }
    notifyListeners();
  }

  Future<bool> checkoutWithDetails({
    required String customerName,
    required String phone,
    required String deliveryMethod,
  }) async {
    if (_cart.isEmpty) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final summaryParts = <String>[];
      final total = cartTotalPrice;

      for (final item in _cart) {
        final current = findProductById(item.product.id!);
        if (current == null || current.stock < item.quantity) {
          throw Exception('Stok ${item.product.name} tidak mencukupi');
        }
        await _dbHelper.updateProduct(
          current.copyWith(stock: current.stock - item.quantity),
        );
        summaryParts.add('${current.name} x${item.quantity}');
      }

      final now = DateTime.now();
      final ms = now.millisecondsSinceEpoch.toString();
      final code =
          'SZ-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${ms.substring(ms.length - 4)}';

      await _dbHelper.insertOrder(
        OrderRecord(
          code: code,
          customerName: customerName.trim(),
          phone: phone.trim(),
          deliveryMethod: deliveryMethod,
          totalAmount: total,
          summary: summaryParts.join(', '),
          createdAt:
              '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
        ),
      );

      _cart.clear();
      await loadProducts();
      return true;
    } catch (e) {
      _errorMessage = 'Checkout gagal: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}