import 'package:flutter_test/flutter_test.dart';
import 'package:saathi/shared/three_step_response.dart';

void main() {
  group('ThreeStepResponse', () {
    StepCard step(int n) =>
        StepCard(subtitle: 'Step $n', body: 'Body $n.');

    test('accepts exactly three steps', () {
      final r = ThreeStepResponse.of(step(1), step(2), step(3));
      expect(r.steps, hasLength(3));
    });

    test('rejects anything other than three steps', () {
      expect(() => ThreeStepResponse([step(1), step(2)]),
          throwsA(isA<AssertionError>()));
      expect(
          () => ThreeStepResponse([step(1), step(2), step(3), step(4)]),
          throwsA(isA<AssertionError>()));
    });

    test('round-trips through JSON', () {
      final original = ThreeStepResponse.of(step(1), step(2), step(3));
      final restored =
          ThreeStepResponse.fromJson(original.toJson());

      expect(restored.steps, hasLength(3));
      expect(restored.steps[1].subtitle, 'Step 2');
      expect(restored.steps[1].body, 'Body 2.');
    });

    test('speech concatenates subtitle and body', () {
      expect(step(1).speech, 'Step 1. Body 1.');
    });

    test('fullSpeech joins every step in order', () {
      final r = ThreeStepResponse.of(step(1), step(2), step(3));
      expect(r.fullSpeech, 'Step 1. Body 1. Step 2. Body 2. Step 3. Body 3.');
    });
  });
}
