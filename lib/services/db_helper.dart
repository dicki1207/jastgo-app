import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DbHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  static Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'jastgo.db');
    return await openDatabase(
      path,
      version: 5, // Naikkan versi
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE cart (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              product_id INTEGER,
              nama_barang TEXT,
              harga INTEGER,
              jumlah INTEGER
            )
          ''');
        }
        if (oldVersion < 3) {
          try {
            await db.execute('ALTER TABLE cart ADD COLUMN gambar TEXT');
            await db.execute('ALTER TABLE cart ADD COLUMN jastiper_nama TEXT');
          } catch (_) {} // Abaikan jika sudah ada
        }
        if (oldVersion < 4) {
          try {
            await db.execute('ALTER TABLE cart ADD COLUMN user_email TEXT');
          } catch (_) {}
        }
        if (oldVersion < 5) {
          try {
            await db.execute('ALTER TABLE cart ADD COLUMN varian TEXT');
          } catch (_) {}
        }
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE auth (
            id INTEGER PRIMARY KEY,
            token TEXT NOT NULL,
            user_name TEXT,
            user_email TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE cart (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            product_id INTEGER,
            nama_barang TEXT,
            harga INTEGER,
            jumlah INTEGER,
            gambar TEXT,
            jastiper_nama TEXT,
            user_email TEXT,
            varian TEXT
          )
        ''');
      },
    );
  }

  // --- METHODS UNTUK AUTH ---
  static Future<void> saveToken(String token, {String? name, String? email}) async {
    final db = await database;
    await db.delete('auth');
    await clearCart();
    await db.insert('auth', {
      'id': 1,
      'token': token,
      'user_name': name,
      'user_email': email,
    });
  }

  static Future<String?> getToken() async {
    final db = await database;
    final result = await db.query('auth', limit: 1);
    if (result.isNotEmpty) return result.first['token'] as String?;
    return null;
  }

  static Future<String?> getUserEmail() async {
    final db = await database;
    final result = await db.query('auth', limit: 1);
    if (result.isNotEmpty) return result.first['user_email'] as String?;
    return null;
  }

  static Future<void> clearAddresses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = await getUserEmail() ?? 'default';
      await prefs.remove('saved_addresses_$email');
      await prefs.remove('selected_address_$email');
    } catch (_) {}
  }

  static Future<void> deleteToken() async {
    final db = await database;
    await db.delete('auth');
    await clearCart();
  }

  // --- METHODS UNTUK CART (KERANJANG) ---
  static Future<void> addToCart(int productId, String namaBarang, int harga, {String? gambar, String? jastiperNama, int jumlah = 1, String? varian}) async {
    final db = await database;
    final userEmail = await getUserEmail() ?? 'unknown';
    
    try {
      final existing = await db.query(
        'cart', 
        where: 'product_id = ? AND user_email = ? AND (varian = ? OR (varian IS NULL AND ? IS NULL))', 
        whereArgs: [productId, userEmail, varian, varian]
      );
      if (existing.isNotEmpty) {
        int qty = existing.first['jumlah'] as int;
        await db.update('cart', {'jumlah': qty + jumlah}, where: 'id = ?', whereArgs: [existing.first['id']]);
      } else {
        await db.insert('cart', {
          'product_id': productId,
          'nama_barang': namaBarang,
          'harga': harga,
          'jumlah': jumlah,
          'gambar': gambar,
          'jastiper_nama': jastiperNama,
          'user_email': userEmail,
          'varian': varian,
        });
      }
    } catch (e) {
      try {
        await db.execute('ALTER TABLE cart ADD COLUMN user_email TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE cart ADD COLUMN varian TEXT');
      } catch (_) {}
      
      // Retry insert
      try {
        await db.insert('cart', {
          'product_id': productId,
          'nama_barang': namaBarang,
          'harga': harga,
          'jumlah': jumlah,
          'gambar': gambar,
          'jastiper_nama': jastiperNama,
          'user_email': userEmail,
          'varian': varian,
        });
      } catch (innerError) {
        throw Exception("Gagal menambahkan ke keranjang: $innerError");
      }
    }
  }

  static Future<List<Map<String, dynamic>>> getCart() async {
    final db = await database;
    final userEmail = await getUserEmail() ?? 'unknown';
    try {
      return await db.query('cart', where: 'user_email = ?', whereArgs: [userEmail]);
    } catch (e) {
      try {
        await db.execute('ALTER TABLE cart ADD COLUMN user_email TEXT');
        await db.delete('cart'); // Bersihkan cart lama yang tidak valid
      } catch (_) {}
      return [];
    }
  }

  static Future<void> removeFromCart(int id) async {
    final db = await database;
    try {
      await db.delete('cart', where: 'id = ?', whereArgs: [id]);
    } catch (_) {}
  }

  static Future<void> clearCart() async {
    final db = await database;
    final userEmail = await getUserEmail() ?? 'unknown';
    try {
      await db.delete('cart', where: 'user_email = ?', whereArgs: [userEmail]);
    } catch (_) {}
  }

}


