import 'dart:io';
import 'dart:math';

void main(List<String> args) {
  print('maxInteger: $maxInteger');
  testAll();
  final file = File('data.txt');
  final rawData = file.readAsStringSync();
  final lines = rawData.split('\n');
  final rooms = parseRaw(lines);
}

void testAll() {
  if ([test('test1.txt', 19472200)].any((e) => !e)) {
    throw Exception('Some tests failed.');
  }
}

bool test(String path, int expected) {
  final file = File(path);
  final rawData = file.readAsStringSync();
  final lines = rawData.split('\n');
  final rooms = parseRaw(lines);
  final result = minimumSteps(rooms);
  if (result != expected) {
    print('Test $path failed. Expected $expected, got $result');
    return false;
  }
  print('Test $path succeeded');
  return true;
}

int minimumSteps(Map<String, Room> rooms) {
  final int n = rooms['T']!.mundane.length;
  final totalM = pow(n, 10).toInt();
  Map<(Position, Position), int> baseBfs(String id) {
    final lab = rooms[id]!.mundane;
    final Set<Position> entries =
        List.generate(
              lab.length,
              (k) => {(x: 0, y: k), (x: k, y: 0), (x: n, y: k), (x: k, y: n)},
            )
            .fold<Set<Position>>({}, (a, b) => {...a, ...b})
            .where((p) => lab[p.y][p.x] == CellType.path)
            .toSet();
    Map<(Position, Position), int> findPathsFromEntry(Position entry) {
      final q = <(Position, int)>[(entry, 0)];
      final visited = <Position>{};
      final r = <(Position, Position), int>{};
      const Set<Position> moves = {
        (x: -1, y: 0),
        (x: 1, y: 0),
        (x: 0, y: -1),
        (x: 0, y: 1),
      };
      bool withinBounds(Position p) =>
          p.x >= 0 && p.x < n && p.y >= 0 && p.y < n;
      Set<Position> possibleMoves(Position p) => moves
          .map((m) => (x: p.x + m.x, y: p.y + m.y))
          .where(withinBounds)
          .where((e) => !visited.contains(e))
          .where((p) => lab[p.y][p.x] == CellType.path)
          .toSet();
      bool isBorder(Position p) => p.x == 0 || p.x == n || p.y == 0 || p.y == n;
      while (q.isNotEmpty) {
        final curr = q.removeLast();
        visited.add(curr.$1);
        if (isBorder(curr.$1) && curr.$1 != entry) {
          if (r[(entry, curr.$1)] == null || r[(entry, curr.$1)]! > curr.$2) {
            r[(entry, curr.$1)] = curr.$2;
          }
        }
        q.addAll(possibleMoves(curr.$1).map((e) => (e, curr.$2 + 1)));
      }
      return r;
    }

    return entries
        .map(findPathsFromEntry)
        .fold<Map<(Position, Position), int>>(
          {},
          (a, b) => {
            ...a,
            ...Map.fromEntries(
              b.keys.map<MapEntry<(Position, Position), int>>(
                (key) => MapEntry(
                  key,
                  min(a[key] ?? maxInteger, b[key] ?? maxInteger),
                ),
              ),
            ),
          },
        );
  }

  /// res = recursive extensions
  Map<(Position, Position), int> paths(String id, int res) {
    // TODO: Memoize baseBfs
    if (res > 0) {
      final pathMat = rooms[id]!.recursive
          .map<List<Map<(Position, Position), int>>>(
            (e) => e
                .map<Map<(Position, Position), int>>((id) => paths(id, res - 1))
                .toList(),
          )
          .toList();
      final aux = pathMat.first.first.keys.first;
      final int currN =
          pathMat.length *
          max(max(aux.$1.x, aux.$1.y), max(aux.$2.x, aux.$2.y));
      final Set<Position> entries = {};
      final Set<Position> entries = List.generate(
        n,
        (k) => {(x: 0, y: k), (x: k, y: 0), (x: n, y: k), (x: k, y: n)},
      ).fold<Set<Position>>({}, (a, b) => {...a, ...b});
      Map<(Position, Position), int> pathsBfs(Position entry) {
        // The Position is a coordinate in the path matrix
        final List<(Position, int)> q = [(entry, 0)];
        final visited = <Position>{};
        final r = <(Position, Position), int>{};
        bool isBorder(Position p) =>
            p.x == 0 ||
            p.x == pathMat.length ||
            p.y == 0 ||
            p.y == pathMat.length;
        Set<(Position, int)> possibleMoves(Position p) {
        final idx = (x: p.x%);
          final localPaths = pathMat[p.y][p.x];
          final surroundingPaths = [
            if (p.y + 1 < pathMat.length) pathMat[p.y + 1][p.x],
            if (p.y > 0) pathMat[p.y - 1][p.x],
            if (p.x + 1 < pathMat[p.y].length) pathMat[p.y][p.x + 1],
            if (p.x > 0) pathMat[p.y][p.x - 1],
          ].fold<Map<(Position, Position), int>>({}, (a, b) => {...a, ...b});
          return localPaths.keys.fold(
            <(Position, int)>{},
            (a, p1) => {
              ...a,
              ...surroundingPaths.keys.fold(
                <(Position, int)>{},
                (a, p2) => {...a},
              ),
            },
          );
          // check paths which connect with adjacent paths
        }

        while (q.isNotEmpty) {
          final curr = q.removeLast();
          if (isBorder(curr.$1)) {
            if (r[(entry, curr.$1)] == null || r[(entry, curr.$1)]! > curr.$2) {
              r[(entry, curr.$1)] = curr.$2;
            }
          }
          visited.add(curr.$1);
          q.addAll(possibleMoves(curr.$1).map((m) => (m.$1, curr.$2 + m.$2)));
        }
        return r;
      }

      return entries
          .map(pathsBfs)
          .fold<Map<(Position, Position), int>>(
            {},
            (a, b) => {
              ...a,
              ...Map.fromEntries(
                b.keys.map(
                  (key) => MapEntry(
                    key,
                    min(a[key] ?? maxInteger, b[key] ?? maxInteger),
                  ),
                ),
              ),
            },
          );
    } else {
      return baseBfs(id);
    }
  }

  bool validPath((Position, Position) p) =>
      (p.$1.x == 0 && p.$2.x == totalM) || (p.$1.x == 0 && p.$2.x == totalM);
  return paths('T', 8).entries.fold<int>(
    maxInteger,
    (a, b) => validPath(b.key) && b.value < a ? b.value : a,
  );
}

int minimumSteps_2(Map<String, Room> rooms) {
  // Find minimum steps from left column to right
  const int recExp = 8;
  const int totalExp = 9;
  final int n = rooms['T']!.recursive.length;
  final int m = rooms['T']!.recursive[0].length;
  final List<int> nPowers = List.generate(
    totalExp,
    (i) => pow(n, i + 1).toInt(),
  );
  final List<int> mPowers = List.generate(
    totalExp,
    (i) => pow(m, i + 1).toInt(),
  );
  final int totalN = pow(n, recExp + 2).toInt();
  final int totalM = pow(m, recExp + 2).toInt();

  final Map<Position, List<List<CellType>>> mundanePosM = {};
  CellType? mapPosition(Position p) {
    if (p.x < 0 || p.y < 0) return null;
    final mund = mundanePosM[(x: p.x - p.x % m, y: p.y - p.y % n)];
    if (mund != null) return mund[p.y % n][p.x % m];
    final Room initial = rooms['T']!;
    Room next = initial;
    for (int i = 0; i < recExp; i++) {
      next = rooms[next.recursive[p.y % n][p.x % m]]!;
    }
    mundanePosM[(x: p.x - p.x % m, y: p.y - p.y % n)] = next.mundane;
    return next.mundane[p.y % n][p.x % m];
  }

  Set<Position> startingPoints() {
    final Set<Position> r = {};
    for (int i = 0; i < nPowers[totalExp - 1]; i++) {
      if (mapPosition((x: 0, y: i)) == CellType.path) {
        r.add((x: 0, y: i));
      }
    }
    return r;
  }

  int minimumPath(Position start) {
    List<(Position, int)> q = [(start, 0)];
    const Set<Position> moves = {
      (x: -1, y: 0),
      (x: 1, y: 0),
      (x: 0, y: -1),
      (x: 0, y: 1),
    };
    Set<Position> visited = {};
    bool withinBounds(Position p) =>
        p.x >= 0 &&
        p.x < mPowers[totalExp - 1] &&
        p.y >= 0 &&
        p.y < nPowers[totalExp - 1];
    Set<Position> possibleMoves(Position p) => moves
        .map((m) => (x: p.x + m.x, y: p.y + m.y))
        .where(withinBounds)
        .where((e) => !visited.contains(e))
        .where((e) => mapPosition(e) == CellType.path)
        .toSet();
    int r = maxInteger;
    while (q.isNotEmpty) {
      final (Position, int) curr = q.removeLast();
      visited.add(curr.$1);
      if (curr.$1.x == totalM - 1) r = min(r, curr.$2);
      q.addAll(possibleMoves(curr.$1).map((e) => (e, curr.$2 + 1)));
    }
    return r;
  }

  return startingPoints().fold(maxInteger, (a, b) => min(a, minimumPath(b)));
}

const int maxInteger = 0x7FFFFFFFFFFFFFFF;

typedef Position = ({int x, int y});

typedef Room = ({
  String id,
  List<List<String>> recursive,
  List<List<CellType>> mundane,
});

enum CellType { wall, path }

Map<String, Room> parseRaw(List<String> lines) {
  final Map<String, Room> r = {};
  Room curr = (id: '', recursive: [], mundane: []);
  for (String line in lines) {
    if (line.startsWith('Room')) {
      if (curr.id.isNotEmpty) r[curr.id] = curr;
      curr = (
        id: line.substring(line.indexOf('"') + 1, line.length - 2),
        recursive: [],
        mundane: [],
      );
    } else if (line.contains('#')) {
      curr.mundane.add(line.split('').map(parseCellType).toList());
    } else if (line.isNotEmpty) {
      curr.recursive.add(line.split(''));
    }
  }
  r[curr.id] = curr;
  return r;
}

CellType parseCellType(String raw) => switch (raw) {
  '#' => CellType.wall,
  '.' => CellType.path,
  _ => throw Exception('Unexpected character: $raw'),
};
String cellTypeToString(CellType c) => switch (c) {
  CellType.wall => '#',
  CellType.path => '.',
};
