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
  PathCosts baseBfs(String id) {
    final lab = rooms[id]!.mundane;
    final Set<Position> entries =
        List.generate(
              lab.length,
              (k) => {
                (x: 0, y: k),
                (x: k, y: 0),
                (x: n - 1, y: k),
                (x: k, y: n - 1),
              },
            )
            .fold<Set<Position>>({}, (a, b) => {...a, ...b})
            .where((p) => lab[p.y][p.x] == CellType.path)
            .toSet();
    PathCosts findPathsFromEntry(Position entry) {
      final q = <(Position, int)>[(entry, 0)];
      final visited = <Position>{entry};
      final r = <Position, Map<Position, int>>{};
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
        final curr = q.removeAt(0);
        if (isBorder(curr.$1) && curr.$1 != entry) {
          if (r[entry] == null ||
              (r[entry]![curr.$1] ?? maxInteger) > curr.$2) {
            r[entry] ??= {};
            r[entry]![curr.$1] = curr.$2;
          }
        }
        final nextMoves = possibleMoves(curr.$1);
        visited.addAll(nextMoves);
        q.addAll(nextMoves.map((e) => (e, curr.$2 + 1)));
      }
      return (paths: r, labDimension: lab.length);
    }

    var result = entries.map(findPathsFromEntry).fold<PathCosts>((
      labDimension: 0,
      paths: {},
    ), mergePathCosts);
    result = applyPathSymmetry(result);
    return result;
  }

  final Map<({String id, int res}), PathCosts> pathsMem = {};

  /// res = recursive extensions
  PathCosts paths(String id, int res) {
    // Paths memoization
    if (pathsMem[(id: id, res: res)] != null)
      return pathsMem[(id: id, res: res)]!;
    // Base case
    if (res == 0) {
      final result = baseBfs(id);
      pathsMem[(id: id, res: res)] = result;
      return result;
    }
    ;
    final pathMat = rooms[id]!.recursive
        .map<List<PathCosts>>(
          (e) => e.map<PathCosts>((id) => paths(id, res - 1)).toList(),
        )
        .toList();
    final currN = pathMat.first.first.labDimension;
    final Set<Position> entries = List.generate(
      pathMat.length,
      (k) => {
        ...pathEndsWhere(
          pathMat[0][k],
          (p) => p.y == 0,
        ).map<Position>((p) => (x: p.x + currN * k, y: p.y)),
        ...pathEndsWhere(
          pathMat[k][0],
          (p) => p.x == 0,
        ).map<Position>((p) => (x: p.x, y: p.y + currN * k)),
        ...pathEndsWhere(
          pathMat[pathMat.length - 1][k],
          (p) => p.y == currN - 1,
        ).map<Position>(
          (p) => (x: p.x + k * currN, y: p.y + currN * (pathMat.length - 1)),
        ),
        ...pathEndsWhere(
          pathMat[k][pathMat.length - 1],
          (p) => p.x == currN - 1,
        ).map<Position>(
          (p) => (x: p.x + (pathMat.length - 1) * currN, y: p.y + currN * k),
        ),
      },
    ).fold(<Position>{}, (a, b) => {...a, ...b});
    PathCosts pathsBfs(Position entry) {
      // The Position is a coordinate in the path matrix
      final List<(Position, int)> q = [(entry, 0)];
      final visited = <Position>{entry};
      final PathCosts r = (labDimension: currN * pathMat.length, paths: {});
      bool isBorder(Position p) =>
          p.x == 0 ||
          p.x == (currN * pathMat.length) - 1 ||
          p.y == 0 ||
          p.y == (currN * pathMat.length) - 1;
      Set<(Position, int)> possibleMoves(Position p) {
        final idx = (x: p.x ~/ currN, y: p.y ~/ currN);
        final offset = (x: p.x % currN, y: p.y % currN);
        final localPaths = pathMat[idx.y][idx.x];
        final r = <(Position, int)>{};
        for (final dest in localPaths.paths[offset]!.keys) {
          final cost = localPaths.paths[offset]![dest]!;
          final surroundingPaths = [
            if (idx.y + 1 < pathMat.length)
              pathEndsWhere(
                pathMat[idx.y + 1][idx.x],
                (p) => p.y == 0 && dest.y == currN - 1 && p.x == dest.x,
              ),
            if (idx.y > 0)
              pathEndsWhere(
                pathMat[idx.y - 1][idx.x],
                (p) => p.y == currN - 1 && dest.y == 0 && p.x == dest.x,
              ),
            if (idx.x + 1 < pathMat[idx.y].length)
              pathEndsWhere(
                pathMat[idx.y][idx.x + 1],
                (p) => p.x == 0 && dest.x == currN - 1 && p.y == dest.y,
              ),
            if (idx.x > 0)
              pathEndsWhere(
                pathMat[idx.y][idx.x - 1],
                (p) => p.x == currN - 1 && dest.x == 0 && p.y == dest.y,
              ),
          ];
          r.addAll(
            surroundingPaths.fold<Set<(Position, int)>>(
              {},
              (a, b) => {...a, ...b.map<(Position, int)>((p) => (p, cost + 1))},
            ),
          );
        }
        // Check paths which connect with adjacent paths
        return r;
      }

      while (q.isNotEmpty) {
        final curr = q.removeAt(0);
        if (isBorder(curr.$1)) {
          if (r.paths[entry]?[curr.$1] == null ||
              r.paths[entry]![curr.$1]! > curr.$2) {
            r.paths[entry] ??= {};
            r.paths[entry]![curr.$1] = curr.$2;
          }
        }
        final nextMoves = possibleMoves(curr.$1);
        visited.addAll(nextMoves.map((p) => p.$1));
        q.addAll(nextMoves.map((m) => (m.$1, curr.$2 + m.$2)));
      }
      return r;
    }

    var result = entries.map(pathsBfs).fold<PathCosts>((
      labDimension: 0,
      paths: {},
    ), mergePathCosts);
    result = applyPathSymmetry(result);
    pathsMem[(id: id, res: res)] = result;
    return result;
  }

  final rootPaths = paths('T', 8);
  bool validPath((Position, Position) p) =>
      (p.$1.x == 0 && p.$2.x == rootPaths.labDimension - 1) ||
      (p.$2.x == 0 && p.$1.x == rootPaths.labDimension - 1);
  return rootPaths.paths.entries.fold<int>(
    maxInteger,
    (a, entry) => entry.value.keys.fold<int>(
      a,
      (a, dest) => validPath((entry.key, dest)) && entry.value[dest]! < a
          ? entry.value[dest]!
          : a,
    ),
  );
}

typedef PathCosts = ({
  /// Relative positions
  Map<Position, Map<Position, int>> paths,
  int labDimension,
});
Set<Position> pathEndsWhere(PathCosts p, bool Function(Position) cond) {
  final r = <Position>{};
  for (final origin in p.paths.keys) {
    for (final dest in p.paths[origin]!.keys) {
      if (cond(origin)) r.add(origin);
      if (cond(dest)) r.add(dest);
    }
  }
  return r;
}

Set<(Position, Position, int)> pathsWhere(
  PathCosts p,
  bool Function(Position, Position, int) cond,
) {
  final r = <(Position, Position, int)>{};
  for (final origin in p.paths.keys) {
    for (final dest in p.paths[origin]!.keys) {
      final condR = cond(origin, dest, p.paths[origin]![dest]!);
      if (condR) r.add((origin, dest, p.paths[origin]![dest]!));
    }
  }
  return r;
}

PathCosts applyPathSymmetry(PathCosts p) {
  final PathCosts r = (labDimension: p.labDimension, paths: {});
  for (final origin in p.paths.keys) {
    for (final dest in p.paths[origin]!.keys) {
      r.paths[origin] ??= {};
      r.paths[origin]![dest] = p.paths[origin]![dest]!;
      r.paths[dest] ??= {};
      r.paths[dest]![origin] = p.paths[origin]![dest]!;
    }
  }
  return r;
}

PathCosts mergePathCosts(PathCosts a, PathCosts b) {
  final Map<Position, Map<Position, int>> paths = {};
  for (final origin in b.paths.keys) {
    paths[origin] ??= {};
    for (final dest in b.paths[origin]!.keys) {
      paths[origin]![dest] = min(
        a.paths[origin]?[dest] ?? maxInteger,
        b.paths[origin]![dest]!,
      );
    }
  }
  for (final origin in a.paths.keys) {
    paths[origin] ??= {};
    for (final dest in a.paths[origin]!.keys) {
      paths[origin]![dest] = min(
        b.paths[origin]?[dest] ?? maxInteger,
        a.paths[origin]![dest]!,
      );
    }
  }
  return (paths: paths, labDimension: max(a.labDimension, b.labDimension));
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

final int maxInteger = double.maxFinite.toInt();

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
  if (curr.mundane.isNotEmpty) r[curr.id] = curr;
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
