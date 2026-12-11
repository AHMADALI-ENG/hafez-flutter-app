/// What the PIN flow screen is being used for.
enum PinFlowMode {
  /// Set a new PIN (turn app lock on).
  create,

  /// Verify the current PIN, then set a new one.
  change,

  /// Verify the current PIN, then turn app lock off.
  disable;

  static PinFlowMode parse(String? raw) =>
      PinFlowMode.values.asNameMap()[raw] ?? PinFlowMode.create;
}
