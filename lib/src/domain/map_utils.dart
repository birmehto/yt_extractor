/// Helpers for safely reading values out of platform-channel result maps.
///
/// Native maps arrive as `Map<Object?, Object?>`. These helpers coerce
/// values to the expected Dart type, falling back to safe defaults so a
/// missing or mistyped field never crashes the model constructor.
library;

/// Coerces [value] to a map, or an empty map when it is not one.
Map<dynamic, dynamic> mapFrom(Object? value) =>
    value is Map ? Map<dynamic, dynamic>.from(value) : const {};

/// Deep value equality for two lists.
bool listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

String asString(Object? value, [String fallback = '']) =>
    value is String ? value : fallback;

String? asNullableString(Object? value) => value is String ? value : null;

int asInt(Object? value, [int fallback = 0]) =>
    value is num ? value.toInt() : fallback;

int? asNullableInt(Object? value) => value is num ? value.toInt() : null;

bool asBool(Object? value, [bool fallback = false]) =>
    value is bool ? value : fallback;

bool? asNullableBool(Object? value) => value is bool ? value : null;

DateTime? asDate(Object? value) =>
    value is num ? DateTime.fromMillisecondsSinceEpoch(value.toInt()) : null;

List<String> asStringList(Object? value) =>
    value is List ? value.whereType<String>().toList() : const <String>[];

List<T> asObjectList<T>(
  Object? value,
  T Function(Map<dynamic, dynamic> map) parse,
) => value is List ? value.map((e) => parse(mapFrom(e))).toList() : <T>[];

/// Resolves an enum by name, ignoring case and underscores.
///
/// Native Kotlin sends `Enum.name` (e.g. `VIDEO_STREAM`) while Dart enums
/// are camelCase (`videoStream`); this makes the match work for both.
T enumFromName<T extends Enum>(
  List<T> values,
  Object? name, {
  required T fallback,
}) {
  final normalized = (name is String ? name : '').toLowerCase().replaceAll(
    '_',
    '',
  );
  for (final value in values) {
    if (value.name.toLowerCase().replaceAll('_', '') == normalized)
      return value;
  }
  return fallback;
}
