import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaimon/gaimon.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('gaimon');

  void answerAmplitudeControl(Object? answer) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          channel,
          (call) async => call.method == 'hasAmplitudeControl' ? answer : null,
        );
  }

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('hasAmplitudeControl', () {
    test('is true when the device can set the vibration strength', () async {
      answerAmplitudeControl(true);

      expect(await Gaimon.hasAmplitudeControl, isTrue);
    });

    test('is false when the device vibrates at a single strength', () async {
      answerAmplitudeControl(false);

      expect(await Gaimon.hasAmplitudeControl, isFalse);
    });

    test('is false when the platform gives no answer', () async {
      answerAmplitudeControl(null);

      expect(await Gaimon.hasAmplitudeControl, isFalse);
    });
  });
}
