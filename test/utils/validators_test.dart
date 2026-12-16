import 'package:flutter_test/flutter_test.dart';

import 'package:capstone1/utils/validators.dart';

void main() {
  group('validateEmail', () {
    test('accepts a valid email and rejects malformed addresses', () {
      expect(validateEmail('person@example.com'), isNull);
      expect(validateEmail('person@example'), isNotNull);
      expect(validateEmail('person example@gmail.com'), isNotNull);
    });

    test('allows empty optional email fields', () {
      expect(validateEmail('', required: false), isNull);
    });
  });

  group('validateVietnamesePhone', () {
    test(
      'accepts Vietnamese mobile numbers in local and international form',
      () {
        expect(validateVietnamesePhone('0912345678'), isNull);
        expect(validateVietnamesePhone('+84912345678'), isNull);
        expect(validateVietnamesePhone('091 234 5678'), isNull);
      },
    );

    test('rejects invalid numbers and allows empty optional fields', () {
      expect(validateVietnamesePhone('0123456789'), isNotNull);
      expect(validateVietnamesePhone('123456'), isNotNull);
      expect(validateVietnamesePhone('', required: false), isNull);
    });
  });

  group('validateIdentity', () {
    test(
      'accepts legacy and 12-digit identity numbers and passport format',
      () {
        expect(validateIdentity('123456789'), isNull);
        expect(validateIdentity('012345678901'), isNull);
        expect(validateIdentity('B1234567'), isNull);
      },
    );

    test(
      'rejects invalid identity numbers and allows empty optional fields',
      () {
        expect(validateIdentity('12345678'), isNotNull);
        expect(validateIdentity('ABC'), isNotNull);
        expect(validateIdentity(''), isNull);
      },
    );
  });

  group('duplicate tenant contact checks', () {
    const existing = [
      TenantContactSnapshot(
        id: 't1',
        name: 'Nguyen Minh Duy',
        roomName: 'P001',
        email: 'duy@gmail.com',
        phone: '0904643010',
        identity: '048203001234',
      ),
    ];

    test('blocks duplicate email case-insensitively and allows self edit', () {
      expect(
        findDuplicateTenantEmail('  DUY@Gmail.com ', existing),
        'Email này đã được dùng cho Nguyen Minh Duy (P001)',
      );
      expect(
        findDuplicateTenantEmail(
          'duy@gmail.com',
          existing,
          excludeIds: {'t1'},
        ),
        isNull,
      );
      expect(findDuplicateTenantEmail('other@gmail.com', existing), isNull);
      expect(findDuplicateTenantEmail('', existing), isNull);
    });

    test('blocks duplicate phone across 0 and +84 formats', () {
      expect(
        findDuplicateTenantPhone('+84 904 643 010', existing),
        'Số điện thoại này đã được dùng cho Nguyen Minh Duy (P001)',
      );
      expect(
        findDuplicateTenantPhone(
          '0904643010',
          existing,
          excludeIds: {'t1'},
        ),
        isNull,
      );
      expect(findDuplicateTenantPhone('0912345678', existing), isNull);
    });

    test('blocks duplicate CCCD/Passport ignoring spaces and case', () {
      expect(
        findDuplicateTenantIdentity('0482 0300 1234', existing),
        'CCCD/Passport này đã được dùng cho Nguyen Minh Duy (P001)',
      );
      expect(
        findDuplicateTenantIdentity(
          '048203001234',
          existing,
          excludeIds: {'t1'},
        ),
        isNull,
      );
      expect(findDuplicateTenantIdentity('048203009999', existing), isNull);
    });
  });
}
