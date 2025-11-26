import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'i_haptic_service.dart';

@LazySingleton(as: IHapticService)
class HapticServiceImpl implements IHapticService {
  static const MethodChannel _channel = MethodChannel('com.alltracker/haptic');
  bool _isInitialized = false;
  bool _isAvailable = false;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _isAvailable = await _channel.invokeMethod('isAvailable') ?? false;
      _isInitialized = true;
    } catch (e) {
      debugPrint('Haptic service initialization failed: $e');
      _isAvailable = false;
      _isInitialized = true;
    }
  }

  @override
  Future<void> light() async {
    // Ensure initialization
    if (!_isInitialized) {
      await initialize();
    }

    if (!_isAvailable) {
      // Fallback to Flutter's built-in haptic feedback
      await HapticFeedback.lightImpact();
      return;
    }

    try {
      await _channel.invokeMethod('light');
    } catch (e) {
      debugPrint('Haptic light failed: $e');
      await HapticFeedback.lightImpact();
    }
  }

  @override
  Future<void> medium() async {
    if (!_isInitialized) await initialize();
    if (!_isAvailable) {
      await HapticFeedback.mediumImpact();
      return;
    }

    try {
      await _channel.invokeMethod('medium');
    } catch (e) {
      debugPrint('Haptic medium failed: $e');
      await HapticFeedback.mediumImpact();
    }
  }

  @override
  Future<void> heavy() async {
    if (!_isInitialized) await initialize();
    if (!_isAvailable) {
      await HapticFeedback.heavyImpact();
      return;
    }

    try {
      await _channel.invokeMethod('heavy');
    } catch (e) {
      debugPrint('Haptic heavy failed: $e');
      await HapticFeedback.heavyImpact();
    }
  }

  @override
  Future<void> selection() async {
    if (!_isInitialized) await initialize();
    if (!_isAvailable) {
      await HapticFeedback.selectionClick();
      return;
    }

    try {
      await _channel.invokeMethod('selection');
    } catch (e) {
      debugPrint('Haptic selection failed: $e');
      await HapticFeedback.selectionClick();
    }
  }

  @override
  Future<void> success() async {
    if (!_isInitialized) await initialize();
    if (!_isAvailable) {
      await HapticFeedback.mediumImpact();
      return;
    }

    try {
      await _channel.invokeMethod('success');
    } catch (e) {
      debugPrint('Haptic success failed: $e');
      await HapticFeedback.mediumImpact();
    }
  }

  @override
  Future<void> warning() async {
    if (!_isInitialized) await initialize();
    if (!_isAvailable) {
      await HapticFeedback.heavyImpact();
      return;
    }

    try {
      await _channel.invokeMethod('warning');
    } catch (e) {
      debugPrint('Haptic warning failed: $e');
      await HapticFeedback.heavyImpact();
    }
  }

  @override
  Future<void> error() async {
    if (!_isInitialized) await initialize();
    if (!_isAvailable) {
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 100));
      await HapticFeedback.heavyImpact();
      return;
    }

    try {
      await _channel.invokeMethod('error');
    } catch (e) {
      debugPrint('Haptic error failed: $e');
      await HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 100));
      await HapticFeedback.heavyImpact();
    }
  }

  @override
  Future<void> custom({
    required double intensity,
    required int duration,
  }) async {
    if (!_isInitialized) await initialize();
    if (!_isAvailable) {
      // Fallback based on intensity
      if (intensity < 0.3) {
        await HapticFeedback.lightImpact();
      } else if (intensity < 0.7) {
        await HapticFeedback.mediumImpact();
      } else {
        await HapticFeedback.heavyImpact();
      }
      return;
    }

    try {
      await _channel.invokeMethod('custom', {
        'intensity': intensity.clamp(0.0, 1.0),
        'duration': duration,
      });
    } catch (e) {
      debugPrint('Haptic custom failed: $e');
      // Fallback
      if (intensity < 0.3) {
        await HapticFeedback.lightImpact();
      } else if (intensity < 0.7) {
        await HapticFeedback.mediumImpact();
      } else {
        await HapticFeedback.heavyImpact();
      }
    }
  }

  @override
  Future<bool> isAvailable() async {
    if (!_isInitialized) {
      await initialize();
    }
    return _isAvailable;
  }

  @override
  Future<void> dispose() async {
    if (!_isAvailable) return;

    try {
      await _channel.invokeMethod('dispose');
    } catch (e) {
      debugPrint('Haptic dispose failed: $e');
    }
  }
}

