import '../data/drift_calculator_repository.dart';
import 'app_database.dart';

/// Global database provider
class DatabaseProvider {
  static final DatabaseProvider _instance = DatabaseProvider._internal();
  
  late final AppDatabase _database;
  late final DriftCalculatorRepository _repository;
  
  factory DatabaseProvider() {
    return _instance;
  }
  
  DatabaseProvider._internal() {
    _database = AppDatabase();
    _repository = DriftCalculatorRepository(_database);
  }
  
  AppDatabase get database => _database;
  DriftCalculatorRepository get repository => _repository;
  
  /// Close the database (call on app dispose if needed)
  Future<void> close() async {
    await _database.close();
  }
}
