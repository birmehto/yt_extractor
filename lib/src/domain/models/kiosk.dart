import 'package:equatable/equatable.dart';
import '../map_utils.dart';

/// A kiosk (e.g. Trending, Music) available on a service.
class KioskInfo extends Equatable {
  const KioskInfo({required this.id, this.name = ''});

  final String id;
  final String name;

  factory KioskInfo.fromMap(Map<dynamic, dynamic> map) =>
      KioskInfo(id: asString(map['id']), name: asString(map['name']));

  @override
  List<Object?> get props => [id, name];

  @override
  String toString() => 'KioskInfo(id: $id, name: $name)';
}
