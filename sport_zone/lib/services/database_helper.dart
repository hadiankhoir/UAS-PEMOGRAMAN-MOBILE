import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/product_model.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sport_zone_store.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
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

    final seedProducts = [
      ProductModel(
        name: 'Kaos Dry-Fit Aero Sport Zone',
        category: 'Pakaian & Jersey',
        price: 135000,
        stock: 25,
        sizeInfo: 'S, M, L, XL',
        description: 'Kaos olahraga bahan dry-fit adem dan cepat kering untuk lari, futsal, dan gym.',
      ),
      ProductModel(
        name: 'Jersey Latihan Tim Electric',
        category: 'Pakaian & Jersey',
        price: 175000,
        stock: 18,
        sizeInfo: 'M, L, XL',
        description: 'Jersey berpotongan ergonomis dengan ventilasi udara untuk latihan intensif.',
      ),
      ProductModel(
        name: 'Celana Training Jogger Active',
        category: 'Pakaian & Jersey',
        price: 165000,
        stock: 15,
        sizeInfo: 'M, L, XL',
        description: 'Celana training lentur dengan resleting saku aman saat beraktivitas.',
      ),
      ProductModel(
        name: 'Sepatu Lari Sprint Pro',
        category: 'Sepatu Olahraga',
        price: 650000,
        stock: 12,
        sizeInfo: '39 - 44',
        description: 'Sepatu lari ringan dengan midsole empuk dan traksi stabil di berbagai permukaan.',
      ),
      ProductModel(
        name: 'Sepatu Badminton Court Grip',
        category: 'Sepatu Olahraga',
        price: 540000,
        stock: 10,
        sizeInfo: '39 - 43',
        description: 'Sol karet anti-selip dengan stabilitas samping untuk pergerakan lincah di lapangan.',
      ),
      ProductModel(
        name: 'Raket Badminton Carbon Smash',
        category: 'Bola & Raket',
        price: 390000,
        stock: 14,
        sizeInfo: '4U G5',
        description: 'Raket ringan berbahan karbon dengan tarikan senar responsif untuk smash dan kontrol.',
      ),
      ProductModel(
        name: 'Bola Basket Indoor Grip 7',
        category: 'Bola & Raket',
        price: 260000,
        stock: 16,
        sizeInfo: 'Size 7',
        description: 'Bola basket ukuran standar dengan tekstur grip mantap untuk latihan maupun tanding.',
      ),
      ProductModel(
        name: 'Bola Sepak Match Pro',
        category: 'Bola & Raket',
        price: 220000,
        stock: 14,
        sizeInfo: 'Size 5',
        description: 'Bola sepak tahan lama dengan jahitan kuat untuk latihan rutin di lapangan.',
      ),
      ProductModel(
        name: 'Dumbbell Karet Hex 2x5 kg',
        category: 'Alat Fitness & Gym',
        price: 340000,
        stock: 9,
        sizeInfo: '2 x 5 kg',
        description: 'Sepasang dumbbell berlapis karet pelindung lantai untuk latihan beban di rumah atau gym.',
      ),
      ProductModel(
        name: 'Matras Yoga Anti-Slip 8mm',
        category: 'Alat Fitness & Gym',
        price: 185000,
        stock: 20,
        sizeInfo: '183 x 61 cm',
        description: 'Matras tebal 8mm yang nyaman untuk yoga, pilates, core workout, dan stretching.',
      ),
    ];

    for (final item in seedProducts) {
      await db.insert('products', item.toMap());
    }
  }

  Future<List<ProductModel>> getProducts() async {
    final db = await database;
    final maps = await db.query('products', orderBy: 'id DESC');
    return maps.map((e) => ProductModel.fromMap(e)).toList();
  }

  Future<int> insertProduct(ProductModel product) async {
    final db = await database;
    return db.insert('products', product.toMap());
  }

  Future<int> updateProduct(ProductModel product) async {
    final db = await database;
    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}