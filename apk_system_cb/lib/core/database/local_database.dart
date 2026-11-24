import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'local_database.g.dart';

// 1. Clientes Table
class Clientes extends Table {
  IntColumn get id => integer()();
  TextColumn get Dni => text().withLength(min: 1, max: 20)();
  TextColumn get nombres => text().withLength(min: 1, max: 100)();
  TextColumn get apellidos => text().withLength(min: 1, max: 100)();
  TextColumn get email => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// 2. Creditos Table
class Creditos extends Table {
  IntColumn get id => integer()();
  IntColumn get clienteId => integer()();
  IntColumn get productoId => integer()();
  TextColumn get numeroContrato => text().withLength(min: 1, max: 50)();
  RealColumn get montoPrestado => real()();
  RealColumn get saldoPendiente => real()();
  TextColumn get estado => text().withLength(min: 1, max: 30).withDefault(const Constant('Vigente'))();
  RealColumn get tasaInteres => real()();
  IntColumn get cuotasTotales => integer()();
  IntColumn get cuotasPagadas => integer().withDefault(const Constant(0))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get convenio => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// 3. CronogramaPagos Table
class CronogramaPagos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get creditoId => integer()();
  IntColumn get numeroCuota => integer()();
  DateTimeColumn get fechaVencimiento => dateTime()();
  RealColumn get montoCuota => real()();
  RealColumn get montoPagado => real().withDefault(const Constant(0.0))();
  TextColumn get estado => text().withLength(min: 1, max: 30).withDefault(const Constant('Pendiente'))();
}

// 4. Pagos Table (can be entered offline)
class Pagos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get creditoId => integer()();
  IntColumn get asesorId => integer()();
  RealColumn get monto => real()();
  DateTimeColumn get fechaPago => dateTime().withDefault(currentDateAndTime)();
  RealColumn get latitud => real().nullable()();
  RealColumn get longitud => real().nullable()();
  TextColumn get comprobanteNumero => text().nullable()();
  TextColumn get firmaPath => text().nullable()();
}

// 5. Visitas Table (can be entered offline)
class Visitas extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get clienteId => integer()();
  IntColumn get asesorId => integer()();
  DateTimeColumn get fechaVisita => dateTime().withDefault(currentDateAndTime)();
  TextColumn get comentario => text().nullable()();
  RealColumn get latitud => real().nullable()();
  RealColumn get longitud => real().nullable()();
  TextColumn get audioPath => text().nullable()();
  TextColumn get firmaPath => text().nullable()();
}

// 6. Cobranzas Table
class Cobranzas extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get visitaId => integer()();
  TextColumn get tipoCobranza => text().withLength(min: 1, max: 50)();
  DateTimeColumn get promesaFecha => dateTime().nullable()();
  RealColumn get promesaMonto => real().nullable()();
  TextColumn get observacion => text().nullable()();
}

// 7. GpsLogs Table
class GpsLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get asesorId => integer()();
  RealColumn get latitud => real()();
  RealColumn get longitud => real()();
  IntColumn get bateria => integer().nullable()();
  DateTimeColumn get timestamp => dateTime().withDefault(currentDateAndTime)();
}

// 8. SyncQueue Table (Holds local changes that need to go to FastAPI backend)
class SyncQueues extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tabla => text().withLength(min: 1, max: 50)(); // 'pagos', 'visitas', 'gps'
  TextColumn get accion => text().withLength(min: 1, max: 20)(); // 'INSERT', 'UPDATE'
  TextColumn get jsonData => text()(); // Serialized JSON payload
  TextColumn get estado => text().withLength(min: 1, max: 20).withDefault(const Constant('Pendiente'))(); // 'Pendiente', 'Error'
  IntColumn get intentos => integer().withDefault(const Constant(0))();
  TextColumn get errorMensaje => text().nullable()();
  DateTimeColumn get fechaRegistro => dateTime().withDefault(currentDateAndTime)();
}

// 9. Sedes Table
class Sedes extends Table {
  IntColumn get id => integer()();
  TextColumn get nombre => text().withLength(min: 1, max: 100)();
  TextColumn get etiqueta => text().withLength(min: 1, max: 50)();
  DateTimeColumn get createdAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  Clientes,
  Creditos,
  CronogramaPagos,
  Pagos,
  Visitas,
  Cobranzas,
  GpsLogs,
  SyncQueues,
  Sedes
])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.createTable(sedes);
        }
      },
    );
  }

  // Custom DB queries helpers
  Future<List<Cliente>> searchClientes(String query) {
    return (select(clientes)
          ..where((t) => t.Dni.contains(query) | t.nombres.contains(query) | t.apellidos.contains(query)))
        .get();
  }

  Future<List<Credito>> getCreditosForCliente(int clienteId) {
    // Excluye contratos que el sistema de origen dejó de devolver (marcados por el backend).
    return (select(creditos)
          ..where((t) => t.clienteId.equals(clienteId) & t.estado.equals('NO_VIGENTE').not()))
        .get();
  }

  Future<List<CronogramaPago>> getCronogramaForCredito(int creditoId) {
    return (select(cronogramaPagos)..where((t) => t.creditoId.equals(creditoId))).get();
  }

  Future<List<SyncQueue>> getPendingSyncQueue() {
    return (select(syncQueues)..where((t) => t.estado.equals('Pendiente'))).get();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'cooperativa_cb.sqlite'));
    return NativeDatabase(file);
  });
}
