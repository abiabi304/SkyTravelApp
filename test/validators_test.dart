import 'package:flutter_test/flutter_test.dart';
import 'package:skytravelapp/core/utils/validators.dart';

void main() {
  group('AppValidators.email', () {
    test('accepts a valid email', () {
      expect(AppValidators.email('user@skytravel.test'), isNull);
    });

    test('rejects empty and invalid emails', () {
      expect(AppValidators.email(''), 'Email wajib diisi');
      expect(AppValidators.email('not-an-email'), 'Format email tidak valid');
    });
  });

  group('AppValidators.indonesianPhone', () {
    test('accepts Indonesian phone formats', () {
      expect(AppValidators.indonesianPhone('081234567890'), isNull);
      expect(AppValidators.indonesianPhone('+62 812-3456-7890'), isNull);
      expect(AppValidators.indonesianPhone('(62)81234567890'), isNull);
    });

    test('rejects empty and non-Indonesian phone numbers', () {
      expect(AppValidators.indonesianPhone(''), 'Nomor telepon wajib diisi');
      expect(
        AppValidators.indonesianPhone('+1 555 0100'),
        'Gunakan nomor Indonesia, contoh 081234567890',
      );
    });
  });

  group('passenger and profile validators', () {
    test('validates passenger name length', () {
      expect(AppValidators.passengerName('Bo'), 'Nama minimal 3 karakter');
      expect(AppValidators.passengerName('Budi Santoso'), isNull);
      expect(
        AppValidators.passengerName('A' * 101),
        'Nama maksimal 100 karakter',
      );
    });

    test('validates identity number length', () {
      expect(
        AppValidators.idNumber('12345'),
        'Nomor identitas minimal 6 karakter',
      );
      expect(AppValidators.idNumber('3174090101010001'), isNull);
      expect(
        AppValidators.idNumber('1' * 21),
        'Nomor identitas maksimal 20 karakter',
      );
    });

    test('validates profile name length', () {
      expect(AppValidators.profileName('A'), 'Nama minimal 2 karakter');
      expect(AppValidators.profileName('Budi'), isNull);
    });
  });
}
