import 'dart:io';

void main(List<String> args) {
  final file = File('data.txt');
  final rawData = file.readAsStringSync();
  final lines = rawData.split('\n').where((e) => e.isNotEmpty).toList();
  final indications = mapIndications(lines);
  final result = coordinatesOf('SHOVEL', indications);
  print(result);
}

(int, int) coordinatesOf(String id, Map<String, Indication> indications) {
  switch (indications[id]!) {
    case Location(x: int x, y: int y):
      return (x, y);
    case DistanceFrom(dx: int dx, dy: int dy, from: String fromId):
      final fromCoords = coordinatesOf(fromId, indications);
      return (fromCoords.$1 + dx, fromCoords.$2 + dy);
    case Between(a: String a, b: String b):
      final coordsA = coordinatesOf(a, indications);
      final coordsB = coordinatesOf(b, indications);
      return ((coordsA.$1 + coordsB.$1) ~/ 2, (coordsA.$2 + coordsB.$2) ~/ 2);
  }
}

sealed class Indication {
  final String id;
  const Indication(this.id);
}

class Location extends Indication {
  final int x;
  final int y;
  const Location(super.id, this.x, this.y);
}

class DistanceFrom extends Indication {
  final int dx;
  final int dy;
  final String from;

  const DistanceFrom(super.id, this.dx, this.dy, this.from);
}

class Between extends Indication {
  final String a;
  final String b;
  const Between(super.id, this.a, this.b);
}

Map<String, Indication> mapIndications(List<String> lines) {
  final Map<String, Indication> result = {};
  for (String line in lines) {
    final parsed = mapIndication(line);
    result[parsed.id] = parsed;
  }
  return result;
}

Indication mapIndication(String line) {
  final String id = line.substring(0, line.indexOf(' ')).trim();
  if (line.contains('at')) {
    List<int> coords = line
        .substring(line.indexOf('at') + 2)
        .trim()
        .split(',')
        .map<int>(int.parse)
        .toList();
    return Location(id, coords[0], coords[1]);
  } else if (line.contains('from')) {
    List<int> dist = line
        .substring(line.indexOf('is') + 2, line.indexOf('from'))
        .trim()
        .split(',')
        .map<int>(int.parse)
        .toList();
    String from = line.substring(line.indexOf('from') + 4).trim();
    return DistanceFrom(id, dist[0], dist[1], from);
  } else if (line.contains('between')) {
    String a = line
        .substring(line.indexOf('between') + 7, line.indexOf('and'))
        .trim();
    String b = line.substring(line.indexOf('and') + 3).trim();
    return Between(id, a, b);
  }
  throw Exception('Unable to parse line: $line');
}
