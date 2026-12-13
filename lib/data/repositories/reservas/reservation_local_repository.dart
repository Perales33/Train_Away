import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:train_away/data/repositories/reservas/reservation_repository.dart';
import 'package:train_away/domain/models/reserva.dart';
import 'package:train_away/domain/models/reserva_db_dto.dart';

// Para acceder a bbdd de SQLite.
class ReservationLocalRepository implements ReservationRepository{
  ReservationLocalRepository._();

  static final instance = ReservationLocalRepository._();

  Database? _databaseInstance;

  Future<Database> get _database async {
    return _databaseInstance ??= await _initDatabase();
  }

  // Iniciar bbdd local.
  Future<Database> _initDatabase() async {
    final rutaDataBase = await getDatabasesPath();
    final ruta = join(rutaDataBase, 'train_away.db');

    return openDatabase(
      ruta,
      version: 3,
      onCreate: _createDatabase,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE reservas '
            'ADD COLUMN sincronizada INTEGER NOT NULL DEFAULT 1',
          );
        }

        if (oldVersion < 3) {
          await db.execute(
            'ALTER TABLE reservas ADD COLUMN serverId INTEGER',
          );
        }
      },
    );
  }

  // Crea la tabla de reservas
  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE reservas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        serverId INTEGER,
        origen TEXT NOT NULL,
        destino TEXT NOT NULL,
        pasajeros INTEGER NOT NULL,
        categoria TEXT NOT NULL,
        opciones TEXT NOT NULL,
        fecha TEXT NOT NULL,
        hora TEXT NOT NULL,
        sincronizada INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // Guardar una reserva confirmada
  @override
  Future<int> insertReserva(Reserva reserva) async {
    final db = await _database;
    final datos = ReservaDbDto.fromDomain(reserva).toMap()..remove('id');

    return db.insert('reservas', datos);
  }

  // Obtener reservas confirmadas
  @override
  Future<List<Reserva>> selectReservas() async {
    final db = await _database;

    final resultado = await db.query('reservas', orderBy: 'id DESC');

    return resultado.map((fila) => ReservaDbDto.fromMap(fila).toDomain()).toList();
  }

  // Obtener una reserva por su id
  @override
  Future<Reserva?> selectReserva(int id) async {
    final db = await _database;

    final resultado = await db.query(
      'reservas',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (resultado.isEmpty) {
      return null;
    }

    return ReservaDbDto.fromMap(resultado.first).toDomain();
  }

  Future<List<Map<String, Object?>>> selectPendientes() async {
    final db = await _database;

    return db.query(
      'reservas',
      where: 'sincronizada = ?',
      whereArgs: [0]
    );
  }

  Future<void> markSincronizada(int localId, int serverId) async
  {
    final db = await _database;

    await db.update(
      'reservas', 
      {
        'sincronizada': 1,
        'serverId': serverId
      },
      where: 'id = ?',
      whereArgs: [localId]
    );
  }

  Future<void> saveRemotas(List<Reserva> remotas) async
  {
    final db = await _database;

    await db.transaction((txn) async {
      for(final remota in remotas)
      {
        final serverId = remota.id;
        if(serverId == null)
        {
          continue;
        }

        final datos = ReservaDbDto.fromDomain(remota).toMap()..remove('id')..['serverId'] = serverId..['sincronizada'] = 1;

        final existentes = await txn.query(
          'reservas',
          columns: ['id'],
          where: 'serverId = ?',
          whereArgs: [serverId],
          limit: 1
        );

        if(existentes.isEmpty)
        {
          await txn.insert('reservas', datos);
        }
        else
        {
          await txn.update(
            'reservas', 
            datos,
            where: 'serverId = ?',
            whereArgs: [serverId]
          );
        }
      }
    });
  }
}
