abstract class IHapticService {
  /// Initialize the haptic engine
  Future<void> initialize();

  /// Trigger a light haptic feedback
  Future<void> light();

  /// Trigger a medium haptic feedback
  Future<void> medium();

  /// Trigger a heavy haptic feedback
  Future<void> heavy();

  /// Trigger a selection haptic feedback (for UI interactions)
  Future<void> selection();

  /// Trigger a success haptic feedback
  Future<void> success();

  /// Trigger a warning haptic feedback
  Future<void> warning();

  /// Trigger an error haptic feedback
  Future<void> error();

  /// Trigger a custom haptic pattern
  /// [intensity] ranges from 0.0 to 1.0
  /// [duration] in milliseconds
  Future<void> custom({
    required double intensity,
    required int duration,
  });

  /// Check if haptic feedback is available on this device
  Future<bool> isAvailable();

  /// Dispose the haptic engine
  Future<void> dispose();
}

