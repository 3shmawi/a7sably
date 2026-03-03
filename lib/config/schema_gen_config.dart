/// Configuration for the schema generation API (prompt → calculator JSON).
///
/// Set [schemaGenUrl] at build time, e.g.:
/// `flutter run --dart-define=SCHEMA_GEN_URL=https://europe-west1-raw-chemicals.cloudfunctions.net/generateCalculatorSchema`
///
/// If empty, the "Generate from description" feature is hidden.
class SchemaGenConfig {
  SchemaGenConfig._();

  /// Base URL of the generateCalculatorSchema HTTPS function (no trailing slash).
  static const String schemaGenUrl =
      String.fromEnvironment('SCHEMA_GEN_URL', defaultValue: '');

  static const int maxPromptLength = 2000;

  static bool get isEnabled => schemaGenUrl.isNotEmpty;
}
