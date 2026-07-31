import 'package:flutter_test/flutter_test.dart';
import 'package:yt_extractor/src/domain/map_utils.dart';

void main() {
  group('mapFrom', () {
    test('converts a Map to Map<dynamic, dynamic>', () {
      expect(mapFrom({'a': 1}), {'a': 1});
    });

    test('falls back to an empty map for non-map values', () {
      expect(mapFrom(null), isEmpty);
      expect(mapFrom('nope'), isEmpty);
      expect(mapFrom([1, 2]), isEmpty);
    });
  });

  group('listEquals', () {
    test('treats identical lists as equal', () {
      final list = [1, 2, 3];
      expect(listEquals(list, list), isTrue);
    });

    test('compares element-wise', () {
      expect(listEquals([1, 2], [1, 2]), isTrue);
      expect(listEquals([1, 2], [2, 1]), isFalse);
      expect(listEquals([1], [1, 2]), isFalse);
      expect(listEquals([1, 2, 3], [1, 2]), isFalse);
    });
  });

  group('asString', () {
    test('returns strings unchanged', () {
      expect(asString('x'), 'x');
    });

    test('coerces numbers to their int value', () {
      expect(asString(5), '');
    });

    test('returns the fallback for non-strings', () {
      expect(asString(null), '');
      expect(asString(42, 'n/a'), 'n/a');
      expect(asString(true), '');
    });
  });

  group('asInt', () {
    test('accepts ints and doubles', () {
      expect(asInt(7), 7);
      expect(asInt(7.9), 7);
      expect(asInt(7.9, 1), 7);
    });

    test('returns the fallback for non-numbers', () {
      expect(asInt('7'), 0);
      expect(asInt(null, -1), -1);
    });
  });

  group('asNullableInt', () {
    test('returns null for missing or non-numeric values', () {
      expect(asNullableInt(null), isNull);
      expect(asNullableInt('7'), isNull);
    });

    test('returns the value for numbers', () {
      expect(asNullableInt(3), 3);
    });
  });

  group('asBool', () {
    test('accepts booleans', () {
      expect(asBool(true), isTrue);
      expect(asBool(false), isFalse);
    });

    test('returns the fallback for non-booleans', () {
      expect(asBool(null), isFalse);
      expect(asBool(1), isFalse);
      expect(asBool(null, true), isTrue);
    });
  });

  group('asDate', () {
    test('parses epoch milliseconds into a DateTime', () {
      expect(
        asDate(1700000000000),
        DateTime.fromMillisecondsSinceEpoch(1700000000000),
      );
    });

    test('returns null for anything else', () {
      expect(asDate(null), isNull);
      expect(asDate('1700000000000'), isNull);
    });
  });

  group('asStringList', () {
    test('filters a list to its strings', () {
      expect(asStringList(['a', 1, null, 'b']), ['a', 'b']);
    });

    test('returns empty for non-lists', () {
      expect(asStringList('a'), isEmpty);
      expect(asStringList(null), isEmpty);
    });
  });

  group('asObjectList', () {
    test('parses every entry through the callback', () {
      final result = asObjectList([
        {'v': 1},
        {'v': 2},
      ], (map) => map['v']);
      expect(result, [1, 2]);
    });

    test('skips malformed entries and non-lists', () {
      expect(asObjectList(null, (map) => 1), isEmpty);
      expect(asObjectList([null, 'x'], (map) => 1), [1, 1]);
    });
  });
}
