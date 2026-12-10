import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/order_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('amasanderia.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pedidos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cliente TEXT NOT NULL,
        contacto TEXT NOT NULL,
        fecha TEXT NOT NULL,
        hora TEXT NOT NULL,
        tipoMasa TEXT NOT NULL,
        medidaMasa TEXT NOT NULL,
        cantidad INTEGER NOT NULL,
        estadoPago TEXT NOT NULL,
        estadoEntrega TEXT NOT NULL DEFAULT 'Por retirar',
        total INTEGER NOT NULL,
        creadoPor TEXT NOT NULL DEFAULT 'Sistema',
        editadoPor TEXT,
        estadoSync TEXT NOT NULL DEFAULT 'sincronizado'
      )
    ''');

    await db.execute('''
      CREATE TABLE cola_eliminados (
        id INTEGER PRIMARY KEY
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE pedidos ADD COLUMN estadoEntrega TEXT NOT NULL DEFAULT 'Por retirar'",
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        "ALTER TABLE pedidos ADD COLUMN creadoPor TEXT NOT NULL DEFAULT 'Sistema'",
      );
      await db.execute(
        "ALTER TABLE pedidos ADD COLUMN editadoPor TEXT",
      );
    }
    if (oldVersion < 4) {
      await db.execute(
        "ALTER TABLE pedidos ADD COLUMN estadoSync TEXT NOT NULL DEFAULT 'sincronizado'",
      );
      await db.execute('''
        CREATE TABLE IF NOT EXISTS cola_eliminados (
          id INTEGER PRIMARY KEY
        )
      ''');
    }
  }

  Future<int> insertPedido(
    Order pedido, {
    String estadoSync = 'sincronizado',
  }) async {
    final db = await instance.database;
    final data = pedido.toMap();
    data['estadoSync'] = estadoSync;
    return await db.insert(
      'pedidos',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Order>> getPedidos() async {
    final db = await instance.database;
    await _marcarVencidosComoNoRetirados(db);
    final result = await db.query(
      'pedidos',
      where: "estadoSync != 'pendiente_eliminar'",
    );
    return result.map((map) => Order.fromMap(map)).toList();
  }

  Future<void> _marcarVencidosComoNoRetirados(Database db) async {
    final pendientes = await db.query(
      'pedidos',
      where: "estadoEntrega = ? AND estadoSync != 'pendiente_eliminar'",
      whereArgs: ['Por retirar'],
    );

    final ahora = DateTime.now();

    for (final map in pendientes) {
      final int? id = map['id'] as int?;
      final String fechaStr = (map['fecha'] as String?) ?? '';
      final String horaStr = (map['hora'] as String?) ?? '20:00';
      if (id == null) continue;

      final fechaRetiro = _combinarFechaYHora(fechaStr, horaStr);
      if (fechaRetiro != null &&
          ahora.isAfter(fechaRetiro.add(const Duration(days: 2)))) {
        await db.update(
          'pedidos',
          {'estadoEntrega': 'No retirado'},
          where: 'id = ?',
          whereArgs: [id],
        );
      }
    }
  }

  DateTime? _combinarFechaYHora(String fechaStr, String horaStr) {
    final partesFecha = fechaStr.trim().split('/');
    if (partesFecha.length != 3) return null;

    final dia = int.tryParse(partesFecha[0]);
    final mes = int.tryParse(partesFecha[1]);
    final anio = int.tryParse(partesFecha[2]);
    if (dia == null || mes == null || anio == null) return null;

    final partesHora = horaStr.trim().split(':');
    final hora =
        partesHora.isNotEmpty ? (int.tryParse(partesHora[0]) ?? 20) : 20;
    final minuto =
        partesHora.length > 1 ? (int.tryParse(partesHora[1]) ?? 0) : 0;

    return DateTime(anio, mes, dia, hora, minuto);
  }

  Future<int> updatePedido(
    Order pedido, {
    String? estadoSync,
  }) async {
    final db = await instance.database;
    final data = pedido.toMap();
    if (estadoSync != null) {
      final actual = await db.query(
        'pedidos',
        columns: ['estadoSync'],
        where: 'id = ?',
        whereArgs: [pedido.id],
      );
      final syncActual =
          actual.isNotEmpty ? actual.first['estadoSync'] as String? : null;
      data['estadoSync'] =
          syncActual == 'pendiente_crear' ? 'pendiente_crear' : estadoSync;
    }

    return await db.update(
      'pedidos',
      data,
      where: 'id = ?',
      whereArgs: [pedido.id],
    );
  }

  Future<int> updateEstadoPago(
    int id,
    String nuevoEstado, {
    String? editadoPor,
  }) async {
    final db = await instance.database;
    return await db.update(
      'pedidos',
      {
        'estadoPago': nuevoEstado,
        'editadoPor': ?editadoPor,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateEstadoEntrega(
    int id,
    String nuevoEstado, {
    String? editadoPor,
    String? estadoSync,
  }) async {
    final db = await instance.database;
    final Map<String, dynamic> values = {
      'estadoEntrega': nuevoEstado,
      'editadoPor': ?editadoPor,
    };

    if (estadoSync != null) {
      final actual = await db.query(
        'pedidos',
        columns: ['estadoSync'],
        where: 'id = ?',
        whereArgs: [id],
      );
      final syncActual =
          actual.isNotEmpty ? actual.first['estadoSync'] as String? : null;
      values['estadoSync'] =
          syncActual == 'pendiente_crear' ? 'pendiente_crear' : estadoSync;
    }

    return await db.update(
      'pedidos',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deletePedido(int id) async {
    final db = await instance.database;
    return await db.delete(
      'pedidos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Cola pedidos para sincronización asincrónica

  Future<void> encolarEliminacion(int id) async {
    final db = await instance.database;
    final actual = await db.query(
      'pedidos',
      columns: ['estadoSync'],
      where: 'id = ?',
      whereArgs: [id],
    );

    final syncActual =
        actual.isNotEmpty ? actual.first['estadoSync'] as String? : null;

    await db.delete('pedidos', where: 'id = ?', whereArgs: [id]);

    if (syncActual != 'pendiente_crear') {
      await db.insert(
        'cola_eliminados',
        {'id': id},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<List<Order>> getPedidosPendientesCrear() async {
    final db = await instance.database;
    final rows = await db.query(
      'pedidos',
      where: "estadoSync = 'pendiente_crear'",
    );
    return rows.map((m) => Order.fromMap(m)).toList();
  }

  Future<List<Order>> reclamarPedidosPendientesCrear() async {
    final db = await instance.database;
    return await db.transaction((txn) async {
      final rows = await txn.query(
        'pedidos',
        where: "estadoSync = 'pendiente_crear'",
      );
      if (rows.isEmpty) return <Order>[];

      await txn.update(
        'pedidos',
        {'estadoSync': 'subiendo'},
        where: "estadoSync = 'pendiente_crear'",
      );

      return rows.map((m) => Order.fromMap(m)).toList();
    });
  }

  Future<void> revertirEstadoSubiendo(int idLocal) async {
    final db = await instance.database;
    await db.update(
      'pedidos',
      {'estadoSync': 'pendiente_crear'},
      where: "id = ? AND estadoSync = 'subiendo'",
      whereArgs: [idLocal],
    );
  }

  Future<List<Order>> getPedidosPendientesActualizar() async {
    final db = await instance.database;
    final rows = await db.query(
      'pedidos',
      where: "estadoSync = 'pendiente_actualizar'",
    );
    return rows.map((m) => Order.fromMap(m)).toList();
  }

  Future<List<int>> getIdsPendientesEliminar() async {
    final db = await instance.database;
    final rows = await db.query('cola_eliminados');
    return rows.map((m) => m['id'] as int).toList();
  }

  Future<int> contarPendientesSync() async {
    final db = await instance.database;
    final pendientesPedidos = Sqflite.firstIntValue(
          await db.rawQuery(
            "SELECT COUNT(*) FROM pedidos WHERE estadoSync != 'sincronizado'",
          ),
        ) ??
        0;
    final pendientesBorrar = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM cola_eliminados'),
        ) ??
        0;
    return pendientesPedidos + pendientesBorrar;
  }

  Future<void> marcarComoSincronizado(int idLocal, {int? nuevoIdNube}) async {
    final db = await instance.database;
    if (nuevoIdNube != null && nuevoIdNube != idLocal) {
      final rows = await db.query(
        'pedidos',
        where: 'id = ?',
        whereArgs: [idLocal],
      );
      if (rows.isNotEmpty) {
        final map = Map<String, dynamic>.from(rows.first);
        map['id'] = nuevoIdNube;
        map['estadoSync'] = 'sincronizado';
        await db.delete('pedidos', where: 'id = ?', whereArgs: [idLocal]);
        await db.insert(
          'pedidos',
          map,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        return;
      }
    }

    await db.update(
      'pedidos',
      {'estadoSync': 'sincronizado'},
      where: 'id = ?',
      whereArgs: [idLocal],
    );
  }

  Future<void> eliminarDeColaEliminados(int id) async {
    final db = await instance.database;
    await db.delete('cola_eliminados', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> sincronizarDesdeNube(List<Order> pedidosNube) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.delete(
        'pedidos',
        where: "estadoSync = 'sincronizado'",
      );
      for (final pedido in pedidosNube) {
        final data = pedido.toMap();
        data['estadoSync'] = 'sincronizado';
        await txn.insert(
          'pedidos',
          data,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}