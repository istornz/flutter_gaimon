import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gaimon/ahap_to_waveform_converter.dart';

class Gaimon {
  static const MethodChannel _channel = MethodChannel('gaimon');

  /// check if the device can vibrate or not
  static Future<bool> get canSupportsHaptic async {
    return await _channel.invokeMethod('canSupportsHaptic');
  }

  /// check if the device can vibrate at a chosen strength
  ///
  /// When it can't, Android ignores the intensities given to
  /// `patternFromData` and `patternFromWaveForm`: the whole pattern plays at
  /// one fixed strength, often a strong one. Gaimon plays it anyway; an app
  /// that would rather stay silent than vibrate strongly checks this first.
  /// On iOS this is true wherever Core Haptics is supported, since it always
  /// controls intensity.
  static Future<bool> get hasAmplitudeControl async {
    return await _channel.invokeMethod<bool>('hasAmplitudeControl') ?? false;
  }

  /// generate a selection impact vibration
  static void selection() => HapticFeedback.selectionClick();

  /// generate an error impact vibration
  static void error() => _channel.invokeMethod('error');

  /// generate a success impact vibration
  static void success() => _channel.invokeMethod('success');

  /// generate a warning impact vibration
  static void warning() => _channel.invokeMethod('warning');

  /// generate a heavy impact vibration
  ///
  /// On Android these reach the plugin's own graded effects. Routing them through
  /// [HapticFeedback] instead lands on `performHapticFeedback` constants, which carry
  /// no strength — light, medium and heavy then feel identical.
  static void heavy() => Platform.isAndroid
      ? _channel.invokeMethod('heavy')
      : HapticFeedback.heavyImpact();

  /// generate a medium impact vibration
  static void medium() => Platform.isAndroid
      ? _channel.invokeMethod('medium')
      : HapticFeedback.mediumImpact();

  /// generate a light impact vibration
  static void light() => Platform.isAndroid
      ? _channel.invokeMethod('light')
      : HapticFeedback.lightImpact();

  /// generate a rigid impact vibration
  static void rigid() => _channel.invokeMethod('rigid');

  /// generate a soft impact vibration
  static void soft() => _channel.invokeMethod('soft');

  /// generate a custom pattern impact vibration
  static void patternFromData(String data) => Platform.isAndroid
      ? _patternFromAhapToWaveform(data)
      : _channel.invokeMethod('pattern', {'data': data});

  static void _patternFromAhapToWaveform(String data) {
    final waveform = ahapToWaveform(data);
    patternFromWaveForm(waveform.timings, waveform.amplitudes, waveform.repeat);
  }

  /// stop any ongoing vibration
  static void stop() => _channel.invokeMethod('stop');

  /// generate a custom pattern impact vibration from waveform (android only)
  static void patternFromWaveForm(
    List<int> timings,
    List<int> amplitudes,
    bool repeat,
  ) => _channel.invokeMethod('pattern', {
    'timings': timings,
    'amplitudes': amplitudes,
    'repeat': repeat,
  });
}
