import 'dart:io';
import 'dart:math';

void main(List<String> args) {
  print('maxInteger: $maxInteger');
  testAll();
  final file = File('data.txt');
  final rawData = file.readAsStringSync();
  final lines = rawData.split('\n');
  final rooms = parseRaw(lines);
  final int result = minimumSteps(rooms);
  print(result);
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
  PathCosts baseBfs(String id) {
    final lab = rooms[id]!.mundane;
    final labN = lab.length;
    final labM = lab[0].length;
    bool isBorder(Position p) =>
        p.x == 0 || p.x == labM - 1 || p.y == 0 || p.y == labN - 1;
    final entries = <Position>{};
    for (int y = 0; y < labN; y++) {
      for (int x = 0; x < labM; x++) {
        final p = (x: x, y: y);
        if (isBorder(p) && lab[y][x] == CellType.path) entries.add(p);
      }
    }

    PathCosts findPathsFromEntry(Position entry) {
      final q = <(Position, int)>[(entry, 0)];
      final visited = <Position>{entry};
      final r = <Position, Map<Position, int>>{};
      const moves = <Position>[
        (x: -1, y: 0),
        (x: 1, y: 0),
        (x: 0, y: -1),
        (x: 0, y: 1),
      ];
      bool withinBounds(Position p) =>
          p.x >= 0 && p.x < labM && p.y >= 0 && p.y < labN;

      while (q.isNotEmpty) {
        final curr = q.removeAt(0);
        if (isBorder(curr.$1) && curr.$1 != entry) {
          final prev = r[entry]?[curr.$1];
          if (prev == null || prev > curr.$2) {
            r[entry] ??= {};
            r[entry]![curr.$1] = curr.$2;
          }
        }
        for (final m in moves) {
          final next = (x: curr.$1.x + m.x, y: curr.$1.y + m.y);
          if (!withinBounds(next)) continue;
          if (visited.contains(next)) continue;
          if (lab[next.y][next.x] != CellType.path) continue;
          visited.add(next);
          q.add((next, curr.$2 + 1));
        }
      }
      return (paths: r, labDimension: labN);
    }

    var result = entries.map(findPathsFromEntry).fold<PathCosts>((
      labDimension: labN,
      paths: <Position, Map<Position, int>>{},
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
          (row) => row.map<PathCosts>((rid) => paths(rid, res - 1)).toList(),
        )
        .toList();
    final currN = pathMat.first.first.labDimension;
    final totalDim = currN * pathMat.length;
    Position toGlobal(int gx, int gy, Position local) =>
        (x: gx * currN + local.x, y: gy * currN + local.y);
    bool isGlobalBorder(Position p) =>
        p.x == 0 || p.x == totalDim - 1 || p.y == 0 || p.y == totalDim - 1;

    final entries = <Position>{};
    for (int k = 0; k < pathMat.length; k++) {
      entries.addAll(
        pathEndsWhere(
          pathMat[0][k],
          (p) => p.y == 0,
        ).map((p) => toGlobal(k, 0, p)),
      );
      entries.addAll(
        pathEndsWhere(
          pathMat[k][0],
          (p) => p.x == 0,
        ).map((p) => toGlobal(0, k, p)),
      );
      entries.addAll(
        pathEndsWhere(
          pathMat[pathMat.length - 1][k],
          (p) => p.y == currN - 1,
        ).map((p) => toGlobal(k, pathMat.length - 1, p)),
      );
      entries.addAll(
        pathEndsWhere(
          pathMat[k][pathMat.length - 1],
          (p) => p.x == currN - 1,
        ).map((p) => toGlobal(pathMat.length - 1, k, p)),
      );
    }

    PathCosts pathsBfs(Position entry) {
      // Dijkstra over border/entry points in global coordinates.
      final dist = <Position, int>{entry: 0};
      final pq = <(Position, int)>[(entry, 0)];
      final r = (
        labDimension: totalDim,
        paths: <Position, Map<Position, int>>{},
      );

      void push(Position p, int d) {
        final prev = dist[p];
        if (prev != null && prev <= d) return;
        dist[p] = d;
        pq.add((p, d));
      }

      while (pq.isNotEmpty) {
        // Small PQ: pop min cost (graphs are small).
        var minIdx = 0;
        for (var i = 1; i < pq.length; i++) {
          if (pq[i].$2 < pq[minIdx].$2) minIdx = i;
        }
        final curr = pq.removeAt(minIdx);
        final best = dist[curr.$1];
        if (best == null || curr.$2 != best) continue;
        if (isGlobalBorder(curr.$1) && curr.$1 != entry) {
          r.paths[entry] ??= {};
          final prev = r.paths[entry]![curr.$1];
          if (prev == null || prev > curr.$2)
            r.paths[entry]![curr.$1] = curr.$2;
        }

        final gx = curr.$1.x ~/ currN;
        final gy = curr.$1.y ~/ currN;
        final offset = (x: curr.$1.x % currN, y: curr.$1.y % currN);
        final local = pathMat[gy][gx];
        final localDests = local.paths[offset];
        if (localDests == null) continue;
        for (final dest in localDests.keys) {
          final nd = curr.$2 + localDests[dest]!;
          final gDest = toGlobal(gx, gy, dest);
          // Reaching a border point inside the same block.
          push(gDest, nd);

          // Crossing into adjacent blocks through matching openings.
          if (dest.y == 0 && gy > 0) {
            for (final p in pathEndsWhere(
              pathMat[gy - 1][gx],
              (pp) => pp.y == currN - 1 && pp.x == dest.x,
            )) {
              push(toGlobal(gx, gy - 1, p), nd + 1);
            }
          }
          if (dest.y == currN - 1 && gy + 1 < pathMat.length) {
            for (final p in pathEndsWhere(
              pathMat[gy + 1][gx],
              (pp) => pp.y == 0 && pp.x == dest.x,
            )) {
              push(toGlobal(gx, gy + 1, p), nd + 1);
            }
          }
          if (dest.x == 0 && gx > 0) {
            for (final p in pathEndsWhere(
              pathMat[gy][gx - 1],
              (pp) => pp.x == currN - 1 && pp.y == dest.y,
            )) {
              push(toGlobal(gx - 1, gy, p), nd + 1);
            }
          }
          if (dest.x == currN - 1 && gx + 1 < pathMat[gy].length) {
            for (final p in pathEndsWhere(
              pathMat[gy][gx + 1],
              (pp) => pp.x == 0 && pp.y == dest.y,
            )) {
              push(toGlobal(gx + 1, gy, p), nd + 1);
            }
          }
        }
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

  final rootPaths = paths('T', 9);
  bool validPath((Position, Position) p) =>
      (p.$1.x == 0 && p.$2.x == rootPaths.labDimension - 1) ||
      (p.$2.x == 0 && p.$1.x == rootPaths.labDimension - 1);
  return rootPaths.paths.entries.fold<int>(
    maxInteger,
    (best, entry) => entry.value.keys.fold<int>(
      best,
      (b, dest) => validPath((entry.key, dest)) && entry.value[dest]! < b
          ? entry.value[dest]!
          : b,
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
  // Find minimum steps from left column to right (brute-force / experimental).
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
  final int totalM = mPowers[totalExp - 1];

  final Map<Position, List<List<CellType>>> mundanePosM = {};
  CellType? mapPosition(Position p) {
    if (p.x < 0 || p.y < 0) return null;
    final block = (x: p.x - p.x % m, y: p.y - p.y % n);
    final cached = mundanePosM[block];
    if (cached != null) return cached[p.y % n][p.x % m];
    Room next = rooms['T']!;
    for (int i = recExp - 1; i >= 0; i--) {
      final rx = (p.x ~/ mPowers[i]) % m;
      final ry = (p.y ~/ nPowers[i]) % n;
      next = rooms[next.recursive[ry][rx]]!;
    }
    mundanePosM[block] = next.mundane;
    return next.mundane[p.y % n][p.x % m];
  }

  Set<Position> startingPoints() {
    final r = <Position>{};
    for (int i = 0; i < nPowers[totalExp - 1]; i++) {
      if (mapPosition((x: 0, y: i)) == CellType.path) {
        r.add((x: 0, y: i));
      }
    }
    return r;
  }

  int minimumPath(Position start) {
    final q = <(Position, int)>[(start, 0)];
    const moves = <Position>[
      (x: -1, y: 0),
      (x: 1, y: 0),
      (x: 0, y: -1),
      (x: 0, y: 1),
    ];
    final visited = <Position>{start};
    bool withinBounds(Position p) =>
        p.x >= 0 &&
        p.x < mPowers[totalExp - 1] &&
        p.y >= 0 &&
        p.y < nPowers[totalExp - 1];
    int r = maxInteger;
    while (q.isNotEmpty) {
      final curr = q.removeAt(0);
      if (curr.$1.x == totalM - 1) r = min(r, curr.$2);
      for (final m in moves) {
        final next = (x: curr.$1.x + m.x, y: curr.$1.y + m.y);
        if (!withinBounds(next)) continue;
        if (visited.contains(next)) continue;
        if (mapPosition(next) != CellType.path) continue;
        visited.add(next);
        q.add((next, curr.$2 + 1));
      }
    }
    return r;
  }

  return startingPoints().fold<int>(
    maxInteger,
    (a, b) => min(a, minimumPath(b)),
  );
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
