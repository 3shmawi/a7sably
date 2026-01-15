import 'package:flutter/foundation.dart';
import '../models/form_definition.dart';
import 'form_loader.dart';

/// Core engine for managing form state and computation orchestration
/// 
/// This is the "brain" of the system that:
/// - Loads computation blueprints from JSON
/// - Maintains live state of all field and computed values
/// - Will orchestrate computation and validation in future milestones
class FormEngine extends ChangeNotifier {
  FormDefinition? _formDefinition;
  bool _isLoading = false;
  String? _error;
  
  /// Live state of all field and computed values
  final Map<String, dynamic> _values = {};

  // Getters
  FormDefinition? get formDefinition => _formDefinition;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic> get values => Map.unmodifiable(_values);

  /// Loads a computation specification from the given asset path
  Future<void> loadForm(String assetPath) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _formDefinition = await FormLoader.loadForm(assetPath);
      
      // Initialize values map with null for all fields
      _values.clear();
      for (final field in _formDefinition!.fields) {
        _values[field.id] = null;
      }
      
      // Initialize computed fields (will be calculated in future milestones)
      for (final computed in _formDefinition!.computed) {
        _values[computed.id] = null;
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Gets the current value for a field
  dynamic getValue(String fieldId) {
    return _values[fieldId];
  }

  /// Sets the value for a field and triggers recomputation (future milestone)
  void setValue(String fieldId, dynamic value) {
    if (!_values.containsKey(fieldId)) {
      throw ArgumentError('Field "$fieldId" does not exist in the form');
    }
    
    _values[fieldId] = value;
    
    // Future: Trigger dependency graph recomputation
    // Future: Validate constraints
    // Future: Execute rules
    
    notifyListeners();
  }

  /// Clears all values
  void clearValues() {
    for (final key in _values.keys) {
      _values[key] = null;
    }
    notifyListeners();
  }

  /// Resets the engine state
  void reset() {
    _formDefinition = null;
    _isLoading = false;
    _error = null;
    _values.clear();
    notifyListeners();
  }
}
