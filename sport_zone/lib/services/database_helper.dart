import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/product_model.dart';

class OrderRecord {
  final int? id;
  final String code;
  final String customerName;
  final String phone;
  final String deliveryMethod;
  final int totalAmount;
  final String summary;
  final String createdAt;

  OrderRecord({
    this.id,
    required this.code,
    required this.customerName,
    required this.phone,
    required this.deliveryMethod,
    required this.totalAmount,
    required this.summary,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'code': code,
        'customer_name': customerName,
        'phone': phone,
        'delivery_method': deliveryMethod,
        'total_amount': totalAmount,
        'summary': summary,
        'created_at': createdAt,
      };

  factory OrderRecord.fromMap(Map<String, dynamic> map) => OrderRecord(
        id: map['id'] as int?,
        code: map['code'] as String,
        customerName: map['customer_name'] as String,
        phone: map['phone'] as String,
        deliveryMethod: map['delivery_method'] as String,
        totalAmount: map['total_amount'] as int,
        summary: map['summary'] as String,
        createdAt: map['created_at'] as String,
      );
}

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;
  static List<ProductModel>? _webProducts;
  static final List<OrderRecord> _webOrders = [];
  static int _webNextId = 100;

  static final List<ProductModel> _seedProducts = [
    ProductModel(
      id: 1,
      name: 'Kaos Dry-Fit Aero Sport Zone',
      category: 'Pakaian & Jersey',
      price: 135000,
      stock: 25,
      sizeInfo: 'S, M, L, XL',
      description: 'Kaos dry-fit ringan dan cepat kering untuk lari, futsal, dan latihan harian.',
    ),
    ProductModel(
      id: 2,
      name: 'Jersey Latihan Tim Electric',
      category: 'Pakaian & Jersey',
      price: 175000,
      stock: 18,
      sizeInfo: 'M, L, XL',
      description: 'Jersey berpotongan ergonomis dengan sirkulasi udara nyaman untuk tim dan latihan.',
    ),
    ProductModel(
      id: 3,
      name: 'Celana Training Jogger Active',
      category: 'Pakaian & Jersey',
      price: 165000,
      stock: 15,
      sizeInfo: 'M, L, XL',
      description: 'Celana training elastis dengan saku beritsleting untuk mobilitas bebas.',
    ),
    ProductModel(
      id: 4,
      name: 'Sepatu Lari Sprint Pro',
      category: 'Sepatu Olahraga',
      price: 650000,
      stock: 12,
      sizeInfo: '39 - 44',
      description: 'Sepatu lari dengan bantalan empuk dan grip stabil untuk latihan jarak dekat maupun jauh.',
    ),
    ProductModel(
      id: 5,
      name: 'Sepatu Badminton Court Grip',
      category: 'Sepatu Olahraga',
      price: 540000,
      stock: 10,
      sizeInfo: '39 - 43',
      description: 'Sol karet anti-selip dengan dukungan stabilitas untuk pergerakan cepat di lapangan.',
    ),
    ProductModel(
      id: 6,
      name: 'Raket Badminton Carbon Smash',
      category: 'Bola & Raket',
      price: 390000,
      stock: 14,
      sizeInfo: '4U G5',
      description: 'Raket ringan berbahan karbon untuk akurasi pukulan dan responsivitas tinggi.',
    ),
    ProductModel(
      id: 7,
      name: 'Bola Basket Indoor Grip 7',
      category: 'Bola & Raket',
      price: 260000,
      stock: 16,
      sizeInfo: 'Size 7',
      description: 'Bola basket ukuran standar dengan tekstur grip mantap untuk latihan dan pertandingan.',
    ),
    ProductModel(
      id: 8,
      name: 'Bola Sepak Match Pro',
      category: 'Bola & Raket',
      price: 220000,
      stock: 14,
      sizeInfo: 'Size 5',
      description: 'Bola sepak kuat dan tahan lama untuk latihan rutin di lapangan.',
    ),
    ProductModel(
      id: 9,
      name: 'Dumbbell Karet Hex 2x5 kg',
      category: 'Alat Fitness & Gym',
      price: 340000,
      stock: 4,
      sizeInfo: '2 x 5 kg',
      description: 'Sepasang dumbbell berlapis karet pelindung lantai untuk home gym maupun fitness.',
    ),
    ProductModel(
      id: 10,
      name: 'Matras Yoga Anti-Slip 8mm',
      category: 'Alat Fitness & Gym',
      price: 185000,
      stock: 20,
      sizeInfo: '183 x 61 cm',
      description: 'Matras tebal 8mm anti-selip yang nyaman untuk yoga, pilates, dan peregangan.',
    ),
  ];

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sport_zone_store.db');

    _database = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _createTables(db);
        for (final item in _seedProducts) {
          await db.insert('products', item.copyWith(id: null).toMap());
        }
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS orders (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              code TEXT NOT NULL,
              customer_name TEXT NOT NULL,
              phone TEXT NOT NULL,
              delivery_method TEXT NOT NULL,
              total_amount INTEGER NOT NULL,
              summary TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');
        }
      },
    );
    return _database!;
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        price INTEGER NOT NULL,
        stock INTEGER NOT NULL,
        size_info TEXT NOT NULL,
        description TEXT NOT NULL,
        is_original INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT NOT NULL,
        customer_name TEXT NOT NULL,
        phone TEXT NOT NULL,
        delivery_method TEXT NOT NULL,
        total_amount INTEGER NOT NULL,
        summary TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  List<ProductModel> get _webCache =>
      _webProducts ??= _seedProducts.map((e) => e.copyWith()).toList();

  Future<List<ProductModel>> getProducts() async {
    if (kIsWeb) return List.from(_webCache.reversed);
    final db = await database;
    final maps = await db.query('products', orderBy: 'id DESC');
    return maps.map((e) => ProductModel.fromMap(e)).toList();
  }

  Future<int> insertProduct(ProductModel product) async {
    if (kIsWeb) {
      final id = ++_webNextId;
      _webCache.add(product.copyWith(id: id));
      return id;
    }
    final db = await database;
    return db.insert('products', product.copyWith(id: null).toMap());
  }

  Future<int> updateProduct(ProductModel product) async {
    if (kIsWeb) {
      final idx = _webCache.indexWhere((e) => e.id == product.id);
      if (idx >= 0) _webCache[idx] = product;
      return 1;
    }
    final db = await database;
    return db.update('products', product.toMap(), where: 'id = ?', whereArgs: [product.id]);
  }

  Future<int> deleteProduct(int id) async {
    if (kIsWeb) {
      _webCache.removeWhere((e) => e.id == id);
      return 1;
    }
    final db = await database;
    return db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<OrderRecord>> getOrders() async {
    if (kIsWeb) return List.from(_webOrders.reversed);
    final db = await database;
    final maps = await db.query('orders', orderBy: 'id DESC');
    return maps.map((e) => OrderRecord.fromMap(e)).toList();
  }

  Future<int> insertOrder(OrderRecord order) async {
    if (kIsWeb) {
      final id = ++_webNextId;
      _webOrders.add(
        OrderRecord(
          id: id,
          code: order.code,
          customerName: order.customerName,
          phone: order.phone,
          deliveryMethod: order.deliveryMethod,
          totalAmount: order.totalAmount,
          summary: order.summary,
          createdAt: order.createdAt,
        ),
      );
      return id;
    }
    final db = await database;
    return db.insert('orders', order.toMap());
  }
}