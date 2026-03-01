import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

/// Calculators table - stores user's calculator library
class Calculators extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get iconName => text()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  
  // JSON source: 'asset' or 'inline'
  TextColumn get jsonSourceType => text()();
  TextColumn get jsonAssetPath => text().nullable()();
  TextColumn get jsonInline => text().nullable()();
  
  // Timestamps (stored as Unix milliseconds)
  Int64Column get createdAt => int64()();
  Int64Column get updatedAt => int64()();
  Int64Column get lastUsedAt => int64()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Run sessions table - stores calculation history
class RunSessions extends Table {
  TextColumn get id => text()();
  TextColumn get calculatorId => text()();
  Int64Column get createdAt => int64()();
  
  // JSON snapshots of the calculation
  TextColumn get inputValuesJson => text()();
  TextColumn get computedValuesJson => text()();
  TextColumn get ruleResultsJson => text()();
  TextColumn get resultOutputsJson => text()();
  
  // Outcome: 'success', 'blocked', 'invalid'
  TextColumn get outcome => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// App settings table - single row with id=0
class AppSettings extends Table {
  IntColumn get id => integer()();
  TextColumn get defaultCalculatorId => text().nullable()();
  BoolColumn get firstRunCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Calculators, RunSessions, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        
        // Initialize app settings row
        await into(appSettings).insert(
          AppSettingsCompanion.insert(
            id: const Value(0),
            firstRunCompleted: const Value(false),
            schemaVersion: const Value(1),
          ),
        );
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle future schema upgrades here
      },
    );
  }

  // Calculators queries
  
  Stream<List<Calculator>> watchAllCalculators() {
    return select(calculators).watch();
  }

  Stream<List<Calculator>> watchCalculatorsFiltered({
    String? searchQuery,
    String? sortMode, // 'recent', 'alphabetical', 'favorites'
  }) {
    var query = select(calculators);
    
    // Apply search filter
    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query..where((calc) => 
        calc.title.like('%$searchQuery%') |
        calc.description.like('%$searchQuery%')
      );
    }
    
    // Apply sorting
    if (sortMode == 'alphabetical') {
      query = query..orderBy([(calc) => OrderingTerm(expression: calc.title)]);
    } else if (sortMode == 'favorites') {
      query = query..orderBy([
        (calc) => OrderingTerm(expression: calc.isFavorite, mode: OrderingMode.desc),
        (calc) => OrderingTerm(expression: calc.lastUsedAt, mode: OrderingMode.desc),
      ]);
    } else {
      // Default: recent
      query = query..orderBy([
        (calc) => OrderingTerm(expression: calc.lastUsedAt, mode: OrderingMode.desc)
      ]);
    }
    
    return query.watch();
  }

  Future<Calculator?> getCalculatorById(String id) {
    return (select(calculators)..where((calc) => calc.id.equals(id)))
        .getSingleOrNull();
  }

  Future<Calculator?> getDefaultCalculator() {
    return (select(calculators)..where((calc) => calc.isDefault.equals(true)))
        .getSingleOrNull();
  }

  Future<void> insertCalculator(CalculatorsCompanion calculator) {
    return into(calculators).insert(calculator);
  }

  Future<void> updateCalculator(Calculator calculator) {
    return update(calculators).replace(calculator);
  }

  Future<void> deleteCalculatorById(String id) {
    return (delete(calculators)..where((calc) => calc.id.equals(id))).go();
  }

  Future<void> setDefaultCalculator(String id) async {
    await transaction(() async {
      // Unset any existing default
      await (update(calculators)
            ..where((calc) => calc.isDefault.equals(true)))
          .write(const CalculatorsCompanion(isDefault: Value(false)));
      
      // Set new default
      await (update(calculators)..where((calc) => calc.id.equals(id)))
          .write(const CalculatorsCompanion(isDefault: Value(true)));
      
      // Update app settings
      await (update(appSettings)..where((s) => s.id.equals(0)))
          .write(AppSettingsCompanion(defaultCalculatorId: Value(id)));
    });
  }

  Future<void> clearDefaultCalculator() async {
    await transaction(() async {
      await (update(calculators)
            ..where((calc) => calc.isDefault.equals(true)))
          .write(const CalculatorsCompanion(isDefault: Value(false)));
      
      await (update(appSettings)..where((s) => s.id.equals(0)))
          .write(const AppSettingsCompanion(defaultCalculatorId: Value(null)));
    });
  }

  Future<void> toggleFavorite(String id) async {
    final calc = await getCalculatorById(id);
    if (calc != null) {
      await update(calculators).replace(
        calc.copyWith(isFavorite: !calc.isFavorite),
      );
    }
  }

  Future<void> touchLastUsed(String id) async {
    final now = BigInt.from(DateTime.now().millisecondsSinceEpoch);
    await (update(calculators)..where((calc) => calc.id.equals(id)))
        .write(CalculatorsCompanion(
      lastUsedAt: Value(now),
      updatedAt: Value(now),
    ));
  }

  // Run sessions queries
  
  Stream<List<RunSession>> watchRunSessions(String calculatorId) {
    return (select(runSessions)
          ..where((session) => session.calculatorId.equals(calculatorId))
          ..orderBy([(session) => OrderingTerm(expression: session.createdAt, mode: OrderingMode.desc)]))
        .watch();
  }

  Future<RunSession?> getRunSessionById(String id) {
    return (select(runSessions)..where((session) => session.id.equals(id))).getSingleOrNull();
  }

  Future<void> insertRunSession(RunSessionsCompanion session) {
    return into(runSessions).insert(session);
  }

  Future<void> deleteRunSession(String id) {
    return (delete(runSessions)..where((session) => session.id.equals(id))).go();
  }

  Future<void> clearRunsForCalculator(String calculatorId) {
    return (delete(runSessions)..where((session) => session.calculatorId.equals(calculatorId))).go();
  }

  // App settings queries
  
  Future<AppSetting?> getAppSettings() {
    return (select(appSettings)..where((s) => s.id.equals(0))).getSingleOrNull();
  }

  Future<void> markFirstRunCompleted() {
    return (update(appSettings)..where((s) => s.id.equals(0)))
        .write(const AppSettingsCompanion(firstRunCompleted: Value(true)));
  }

  Stream<AppSetting?> watchAppSettings() {
    return (select(appSettings)..where((s) => s.id.equals(0))).watchSingleOrNull();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'a7sably.db'));
    return NativeDatabase(file);
  });
}
