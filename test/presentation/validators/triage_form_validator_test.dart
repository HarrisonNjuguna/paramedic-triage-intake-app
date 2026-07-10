import 'package:flutter_test/flutter_test.dart';
import 'package:paramedic_triage_intake/presentation/validators/triage_form_validator.dart';

void main() {
  group('TriageFormValidator', () {
    test('rejects blank patient name', () {
      expect(TriageFormValidator.validatePatientName(''), isNotNull);
      expect(TriageFormValidator.validatePatientName('  '), isNotNull);
      expect(TriageFormValidator.validatePatientName(null), isNotNull);
    });

    test('accepts valid patient name', () {
      expect(TriageFormValidator.validatePatientName('John Doe'), isNull);
    });

    test('rejects short patient name', () {
      expect(TriageFormValidator.validatePatientName('J'), isNotNull);
    });

    test('rejects blank condition', () {
      expect(TriageFormValidator.validateCondition(''), isNotNull);
      expect(TriageFormValidator.validateCondition(null), isNotNull);
    });

    test('rejects short condition', () {
      expect(TriageFormValidator.validateCondition('pain'), isNotNull);
    });

    test('accepts valid condition', () {
      expect(
        TriageFormValidator.validateCondition('Chest pain, difficulty breathing'),
        isNull,
      );
    });

    test('requires priority selection', () {
      expect(TriageFormValidator.validatePriority(null), isNotNull);
    });

    test('accepts priority 1 through 5', () {
      for (var i = 1; i <= 5; i++) {
        expect(TriageFormValidator.validatePriority(i), isNull);
      }
    });

    test('rejects out-of-range priority', () {
      expect(TriageFormValidator.validatePriority(0), isNotNull);
      expect(TriageFormValidator.validatePriority(6), isNotNull);
    });
  });
}
