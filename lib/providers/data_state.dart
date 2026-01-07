/// Data loading status for async operations
enum DataStatus {
  /// Initial state before any loading
  initial,

  /// Currently loading data
  loading,

  /// Data loaded successfully
  loaded,

  /// Error occurred during loading
  error,
}
