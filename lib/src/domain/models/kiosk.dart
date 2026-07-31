import '../map_utils.dart';

/// A kiosk (e.g. Trending, Music) available on a service.
class KioskInfo {
  const KioskInfo({required this.id, this.name = ''});

  final String id;
  final String name;

  factory KioskInfo.fromMap(Map<dynamic, dynamic> map) =>
      KioskInfo(id: asString(map['id']), name: asString(map['name']));

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KioskInfo && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);

  @override
  String toString() => 'KioskInfo(id: $id, name: $name)';
}
