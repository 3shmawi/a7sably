import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import '../db/app_database.dart';
import '../templates/calculator_template.dart';
import 'calculator_repository.dart';
import 'models/calculator_summary.dart';
import 'models/run_session_summary.dart';

class DriftCalculatorRepository implements CalculatorRepository {
  final AppDatabase _db;

  DriftCalculatorRepository(this._db);

  // Convert database Calculator to CalculatorSummary
  CalculatorSummary _toSummary(Calculator calc) {
    return CalculatorSummary(
      id: calc.id,
      title: calc.title,
      description: calc.description,
      icon: calc.iconName,
      isFavorite: calc.isFavorite,
      isDefault: calc.isDefault,
      jsonAssetPath: calc.jsonAssetPath ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(calc.createdAt.toInt()),
      lastUsedAt: DateTime.fromMillisecondsSinceEpoch(calc.lastUsedAt.toInt()),
      version: 'v${calc.version}',
      status: calc.status,
    );
  }

  @override
  Future<List<CalculatorSummary>> getAll() async {
    final calcs = await _db.select(_db.calculators).get();
    return calcs.map(_toSummary).toList();
  }

  Stream<List<CalculatorSummary>> watchCalculators({
    String? query,
    String? sortMode,
  }) {
    return _db
        .watchCalculatorsFiltered(
          searchQuery: query,
          sortMode: sortMode,
        )
        .map((calcs) => calcs.map(_toSummary).toList());
  }

  @override
  Future<CalculatorSummary?> getById(String id) async {
    final calc = await _db.getCalculatorById(id);
    return calc != null ? _toSummary(calc) : null;
  }

  @override
  Future<CalculatorSummary?> getDefault() async {
    final calc = await _db.getDefaultCalculator();
    return calc != null ? _toSummary(calc) : null;
  }

  @override
  Future<void> setDefault(String id) async {
    await _db.setDefaultCalculator(id);
  }

  Future<void> clearDefault() async {
    await _db.clearDefaultCalculator();
  }

  @override
  Future<void> toggleFavorite(String id) async {
    await _db.toggleFavorite(id);
  }

  @override
  Future<CalculatorSummary> addFromTemplate(
    CalculatorTemplate template, {
    bool setAsDefault = false,
  }) async {
    final now = DateTime.now();
    final id = '${template.templateId}_${now.millisecondsSinceEpoch}';

    final calculator = CalculatorsCompanion.insert(
      id: id,
      title: template.title,
      description: template.description,
      iconName: template.icon,
      isFavorite: const Value(false),
      isDefault: Value(setAsDefault),
      version: const Value(1),
      status: const Value('published'),
      jsonSourceType: 'asset',
      jsonAssetPath: Value(template.jsonAssetPath),
      jsonInline: const Value(null),
      createdAt: BigInt.from(now.millisecondsSinceEpoch),
      updatedAt: BigInt.from(now.millisecondsSinceEpoch),
      lastUsedAt: BigInt.from(now.millisecondsSinceEpoch),
    );

    await _db.insertCalculator(calculator);

    if (setAsDefault) {
      await _db.setDefaultCalculator(id);
    }

    return CalculatorSummary(
      id: id,
      title: template.title,
      description: template.description,
      icon: template.icon,
      isFavorite: false,
      isDefault: setAsDefault,
      jsonAssetPath: template.jsonAssetPath,
      createdAt: now,
      lastUsedAt: now,
      version: 'v1',
      status: 'published',
    );
  }

  @override
  Future<void> delete(String id) async {
    // Check if deleting default calculator
    final calc = await _db.getCalculatorById(id);
    if (calc != null && calc.isDefault) {
      await _db.clearDefaultCalculator();
    }
    await _db.deleteCalculatorById(id);
  }

  @override
  Future<CalculatorSummary> duplicate(String id) async {
    final original = await _db.getCalculatorById(id);
    if (original == null) {
      throw Exception('Calculator not found');
    }

    final now = DateTime.now();
    final newId = '${id}_copy_${now.millisecondsSinceEpoch}';

    final duplicate = CalculatorsCompanion.insert(
      id: newId,
      title: '${original.title} (Copy)',
      description: original.description,
      iconName: original.iconName,
      isFavorite: const Value(false),
      isDefault: const Value(false),
      version: Value(original.version),
      status: const Value('draft'),
      jsonSourceType: original.jsonSourceType,
      jsonAssetPath: Value(original.jsonAssetPath),
      jsonInline: Value(original.jsonInline),
      createdAt: BigInt.from(now.millisecondsSinceEpoch),
      updatedAt: BigInt.from(now.millisecondsSinceEpoch),
      lastUsedAt: BigInt.from(now.millisecondsSinceEpoch),
    );

    await _db.insertCalculator(duplicate);

    return CalculatorSummary(
      id: newId,
      title: '${original.title} (Copy)',
      description: original.description,
      icon: original.iconName,
      isFavorite: false,
      isDefault: false,
      jsonAssetPath: original.jsonAssetPath ?? '',
      createdAt: now,
      lastUsedAt: now,
      version: 'v${original.version}',
      status: 'draft',
    );
  }

  @override
  Future<CalculatorSummary> create(CalculatorSummary calculator) async {
    final now = DateTime.now();
    
    final companion = CalculatorsCompanion.insert(
      id: calculator.id,
      title: calculator.title,
      description: calculator.description,
      iconName: calculator.icon,
      isFavorite: Value(calculator.isFavorite),
      isDefault: Value(calculator.isDefault),
      version: Value(int.parse(calculator.version.replaceAll('v', ''))),
      status: Value(calculator.status),
      jsonSourceType: 'asset',
      jsonAssetPath: Value(calculator.jsonAssetPath),
      jsonInline: const Value(null),
      createdAt: BigInt.from(calculator.createdAt.millisecondsSinceEpoch),
      updatedAt: BigInt.from(now.millisecondsSinceEpoch),
      lastUsedAt: BigInt.from(calculator.lastUsedAt.millisecondsSinceEpoch),
    );

    await _db.insertCalculator(companion);
    return calculator;
  }

  @override
  Future<void> update(CalculatorSummary calculator) async {
    final now = DateTime.now();
    final calc = await _db.getCalculatorById(calculator.id);
    
    if (calc != null) {
      final updated = calc.copyWith(
        title: calculator.title,
        description: calculator.description,
        iconName: calculator.icon,
        isFavorite: calculator.isFavorite,
        isDefault: calculator.isDefault,
        status: calculator.status,
        updatedAt: BigInt.from(now.millisecondsSinceEpoch),
      );
      
      await _db.updateCalculator(updated);
    }
  }

  Future<void> touchLastUsed(String id) async {
    await _db.touchLastUsed(id);
  }

  // Run session methods
  
  Stream<List<RunSessionSummary>> watchRunSessions(String calculatorId) {
    return _db.watchRunSessions(calculatorId).map((sessions) {
      return sessions.map((session) {
        return RunSessionSummary(
          id: session.id,
          calculatorId: session.calculatorId,
          createdAt: DateTime.fromMillisecondsSinceEpoch(session.createdAt.toInt()),
          inputValues: jsonDecode(session.inputValuesJson) as Map<String, dynamic>,
          computedValues: jsonDecode(session.computedValuesJson) as Map<String, dynamic>,
          ruleResults: jsonDecode(session.ruleResultsJson) as List<dynamic>,
          resultOutputs: jsonDecode(session.resultOutputsJson) as List<dynamic>,
          outcome: session.outcome,
        );
      }).toList();
    });
  }

  Future<void> saveRunSession({
    required String calculatorId,
    required Map<String, dynamic> inputValues,
    required Map<String, dynamic> computedValues,
    required List<dynamic> ruleResults,
    required List<dynamic> resultOutputs,
    required String outcome,
  }) async {
    final now = DateTime.now();
    final id = 'session_${now.millisecondsSinceEpoch}';

    final session = RunSessionsCompanion.insert(
      id: id,
      calculatorId: calculatorId,
      createdAt: BigInt.from(now.millisecondsSinceEpoch),
      inputValuesJson: jsonEncode(inputValues),
      computedValuesJson: jsonEncode(computedValues),
      ruleResultsJson: jsonEncode(ruleResults),
      resultOutputsJson: jsonEncode(resultOutputs),
      outcome: outcome,
    );

    await _db.insertRunSession(session);
    await _db.touchLastUsed(calculatorId);
  }

  // App settings methods
  
  Future<bool> isFirstRun() async {
    final settings = await _db.getAppSettings();
    return settings?.firstRunCompleted != true;
  }

  Future<void> markFirstRunCompleted() async {
    await _db.markFirstRunCompleted();
  }

  @override
  Future<CalculatorSummary> addInlineCalculator({
    required String jsonInline,
    required String iconName,
    bool setAsDefault = false,
  }) async {
    // Parse JSON to extract metadata
    final jsonMap = jsonDecode(jsonInline) as Map<String, dynamic>;
    final title = jsonMap['title'] as String? ?? 'Untitled Calculator';
    final description = jsonMap['description'] as String? ?? '';
    final formId = jsonMap['formId'] as String? ?? 'calc_${DateTime.now().millisecondsSinceEpoch}';

    final now = DateTime.now();
    final id = '${formId}_${now.millisecondsSinceEpoch}';

    final calculator = CalculatorsCompanion.insert(
      id: id,
      title: title,
      description: description,
      iconName: iconName,
      isFavorite: const Value(false),
      isDefault: Value(setAsDefault),
      version: const Value(1),
      status: const Value('published'),
      jsonSourceType: 'inline',
      jsonAssetPath: const Value(null),
      jsonInline: Value(jsonInline),
      createdAt: BigInt.from(now.millisecondsSinceEpoch),
      updatedAt: BigInt.from(now.millisecondsSinceEpoch),
      lastUsedAt: BigInt.from(now.millisecondsSinceEpoch),
    );

    await _db.insertCalculator(calculator);

    if (setAsDefault) {
      await _db.setDefaultCalculator(id);
    }

    return CalculatorSummary(
      id: id,
      title: title,
      description: description,
      icon: iconName,
      isFavorite: false,
      isDefault: setAsDefault,
      jsonAssetPath: '',
      createdAt: now,
      lastUsedAt: now,
      version: 'v1',
      status: 'published',
    );
  }

  @override
  Future<String> getJsonById(String id) async {
    final calc = await _db.getCalculatorById(id);
    
    if (calc == null) {
      throw Exception('Calculator not found: $id');
    }

    // If inline JSON, return it directly
    if (calc.jsonSourceType == 'inline' && calc.jsonInline != null) {
      return calc.jsonInline!;
    }

    // If asset, load from bundle
    if (calc.jsonSourceType == 'asset' && calc.jsonAssetPath != null) {
      return await rootBundle.loadString(calc.jsonAssetPath!);
    }

    throw Exception('Calculator has no JSON source');
  }

  // --- History Methods ---

  @override
  Stream<List<RunSessionSummary>> watchRunsForCalculator(String calculatorId) {
    return watchRunSessions(calculatorId);
  }

  @override
  Future<RunSessionSummary?> getRunById(String runId) async {
    final session = await _db.getRunSessionById(runId);
    
    if (session == null) {
      return null;
    }

    return RunSessionSummary(
      id: session.id,
      calculatorId: session.calculatorId,
      createdAt: DateTime.fromMillisecondsSinceEpoch(session.createdAt.toInt()),
      inputValues: jsonDecode(session.inputValuesJson) as Map<String, dynamic>,
      computedValues: jsonDecode(session.computedValuesJson) as Map<String, dynamic>,
      ruleResults: jsonDecode(session.ruleResultsJson) as List<dynamic>,
      resultOutputs: jsonDecode(session.resultOutputsJson) as List<dynamic>,
      outcome: session.outcome,
    );
  }

  @override
  Future<void> deleteRun(String runId) async {
    await _db.deleteRunSession(runId);
  }

  @override
  Future<void> clearRunsForCalculator(String calculatorId) async {
    await _db.clearRunsForCalculator(calculatorId);
  }
}
