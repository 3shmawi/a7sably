/// Represents the lifecycle state of the FormEngine
enum EngineState {
  /// Engine is idle, no form loaded
  idle,

  /// Engine is currently loading a form
  loading,

  /// Engine has successfully loaded and validated a form
  ready,

  /// Engine encountered an error during loading or validation
  error,
}

/// Extension to provide helpful state checks
extension EngineStateExtension on EngineState {
  bool get isIdle => this == EngineState.idle;
  bool get isLoading => this == EngineState.loading;
  bool get isReady => this == EngineState.ready;
  bool get isError => this == EngineState.error;
  bool get canRenderForm => this == EngineState.ready;
}
