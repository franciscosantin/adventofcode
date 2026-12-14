import 'dart:io';
import 'dart:math';

void main(List<String> args) {
  testAll();
  final file = File('data.txt');
  final rawData = file.readAsStringSync();
  final lines = rawData.split('\n');
  final labs = mapLines(lines);
  final result = fewestInstructionsAllLabs(labs);
  print(result);
}

void testAll() {
  if ([test('test1.txt', 48384)].any((e) => !e)) {
    throw Exception('Some tests failed');
  }
}

bool test(String path, int expected) {
  final file = File(path);
  final rawData = file.readAsStringSync();
  final lines = rawData.split('\n');
  final labs = mapLines(lines);
  final result = fewestInstructionsAllLabs(labs);
  if (result != expected) {
    print('Test $path failed. Expected $expected, got $result');
    return false;
  }
  return true;
}

int fewestInstructionsAllLabs(List<List<List<CellType>>> labs) =>
    labs.fold<int>(1, (a, b) => a * fewestInstructionsPerLab(b));

int fewestInstructionsPerLab(List<List<CellType>> lab) {
  final List<Position> startingPoints = [];
  for (int i = 0; i < lab.length; i++) {
    for (int j = 0; j < lab[i].length; j++) {
      if (lab[i][j] == CellType.robot) startingPoints.add((x: j, y: i));
    }
  }
  return startingPoints.fold<int>(0, (a, b) => a + fewestInstructions(b, lab));
}

int fewestInstructions(Position start, List<List<CellType>> lab) {
  List<(Position, int)> q = [(start, 0)];
  Set<Position> visited = {start};
  const moves = <Position>{
    (x: -1, y: 0),
    (x: 1, y: 0),
    (x: 0, y: -1),
    (x: 0, y: 1),
  };
  bool withinBounds(Position p) =>
      p.y >= 0 && p.y < lab.length && p.x >= 0 && p.x < lab[p.y].length;
  Set<Position> possibleMoves(Position p) => moves
      .map((m) => (x: p.x + m.x, y: p.y + m.y))
      .where(withinBounds)
      .where(
        (p) => [
          CellType.path,
          CellType.shelter,
          CellType.robot,
        ].contains(lab[p.y][p.x]),
      )
      .where((p) => !visited.contains(p))
      .toSet();
  int r = 0;
  while (q.isNotEmpty) {
    final (Position, int) curr = q.removeLast();
    visited.add(curr.$1);
    if (lab[curr.$1.y][curr.$1.x] == CellType.shelter) r = max(r, curr.$2);
    q.addAll(possibleMoves(curr.$1).map((p) => (p, curr.$2 + 1)));
  }
  return r;
}

typedef Position = ({int x, int y});

enum CellType { crystal, robot, shelter, path }

List<List<List<CellType>>> mapLines(List<String> lines) {
  List<List<String>> labs = [];
  List<String> currLab = [];
  for (String line in lines) {
    if (line.isNotEmpty) {
      currLab.add(line);
    } else if (currLab.isNotEmpty) {
      labs.add(currLab);
      currLab = [];
    }
  }
  return labs
      .map<List<List<CellType>>>(
        (line) => line
            .map<List<CellType>>(
              (e) => e.split('').map(charToCellType).toList(),
            )
            .toList(),
      )
      .toList();
}

CellType charToCellType(String c) => switch (c) {
  '#' => CellType.crystal,
  '.' => CellType.path,
  '@' => CellType.robot,
  'S' => CellType.shelter,
  _ => throw Exception('Unexpected character: $c'),
};
