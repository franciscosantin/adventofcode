import 'dart:io';

void main(List<String> args) {
  testAll();
  final file = File('data.txt');
  final rawData = file.readAsStringSync();
  final lines = rawData.split('\n').where((e) => e.isNotEmpty).toList();
  final board = parseRaw(lines);
  inferShapes(board);
  final result = timeToPrintInMicroseconds(board);
  print(result);
  // 3564069601 too low
}

void testAll() {
  if ([
    test('test1.txt', 50104),
    test('test2.txt', 290521),
    test('test3.txt', 1853455),
  ].contains(false))
    throw Exception('Some tests failed');
}

bool test(String path, int expected) {
  final file = File(path);
  final rawData = file.readAsStringSync();
  final lines = rawData.split('\n').where((e) => e.isNotEmpty).toList();
  final board = parseRaw(lines);
  inferShapes(board);
  final result = timeToPrintInMicroseconds(board);
  if (result != expected) {
    print('Test failed. Expected $expected, got $result');
    print(boardToString(board));
    return false;
  }
  return true;
}

int timeToPrintInMicroseconds(MainBoard board) {
  int r = 0;
  for (int i = 0; i < board.length; i++) {
    for (int j = 0; j < board[i].length; j++) {
      r += basePrintTime(board[i][j]) * (i + 1 + j * 1000);
    }
  }
  return r;
}

int basePrintTime(AllowedShapes s) {
  if (s.length != 2) return 0;
  if (s.containsAll({Direction.up, Direction.down})) return 2;
  if (s.containsAll({Direction.left, Direction.right})) return 3;
  if (s.containsAll({Direction.down, Direction.right})) return 5;
  if (s.containsAll({Direction.down, Direction.left})) return 7;
  if (s.containsAll({Direction.up, Direction.right})) return 11;
  if (s.containsAll({Direction.up, Direction.left})) return 13;
  throw Exception('Unexpected value: $s');
}

void inferShapes(MainBoard board) {
  bool somethingChanged = true;

  bool enforcedShapes(int i, int j) {
    if (board[i][j].length == 2) return false;
    AllowedShapes s = {};
    if (i > 0 &&
        board[i - 1][j].length == 2 &&
        board[i - 1][j].contains(Direction.down))
      s.add(Direction.up);
    if (i + 1 < board.length &&
        board[i + 1][j].length == 2 &&
        board[i + 1][j].contains(Direction.up))
      s.add(Direction.down);
    if (j > 0 &&
        board[i][j - 1].length == 2 &&
        board[i][j - 1].contains(Direction.right))
      s.add(Direction.left);
    if (j + 1 < board[i].length &&
        board[i][j + 1].length == 2 &&
        board[i][j + 1].contains(Direction.left))
      s.add(Direction.right);
    assert(s.length == 2);
    if (s.length == 2) {
      board[i][j] = s;
      return true;
    }
    return false;
  }

  bool discardShapes(int i, int j) {
    if (board[i][j].length == 2) return false;
    bool changeDone = false;
    if (i == 0) changeDone = changeDone || board[i][j].remove(Direction.up);
    if (i == board.length - 1)
      changeDone = changeDone || board[i][j].remove(Direction.down);
    if (j == 0) changeDone = changeDone || board[i][j].remove(Direction.left);
    if (j == board[i].length - 1)
      changeDone = changeDone || board[i][j].remove(Direction.right);
    if (i > 0) {
      AllowedShapes s = board[i - 1][j];
      if (!s.contains(Direction.down)) {
        changeDone = changeDone || board[i][j].remove(Direction.up);
      }
    }
    if (i < board.length - 1) {
      AllowedShapes s = board[i + 1][j];
      if (!s.contains(Direction.up)) {
        changeDone = changeDone || board[i][j].remove(Direction.down);
      }
    }
    if (j > 0) {
      AllowedShapes s = board[i][j - 1];
      if (!s.contains(Direction.right)) {
        changeDone = changeDone || board[i][j].remove(Direction.left);
      }
    }
    if (j < board[i].length - 1) {
      AllowedShapes s = board[i][j + 1];
      if (!s.contains(Direction.left)) {
        changeDone = changeDone || board[i][j].remove(Direction.right);
      }
    }
    return changeDone;
  }

  while (somethingChanged) {
    somethingChanged = false;
    for (int i = 0; i < board.length; i++) {
      for (int j = 0; j < board[i].length; j++) {
        somethingChanged = somethingChanged || discardShapes(i, j);
        somethingChanged = somethingChanged || enforcedShapes(i, j);
      }
    }
  }
}

MainBoard parseRaw(List<String> lines) => lines
    .map<List<AllowedShapes>>(
      (line) => line.split('').map<AllowedShapes>(mapChar).toList(),
    )
    .toList();

AllowedShapes mapChar(String c) => switch (c) {
  '#' => <Direction>{},
  '.' => <Direction>{
    Direction.up,
    Direction.down,
    Direction.left,
    Direction.right,
  },
  '|' => <Direction>{Direction.up, Direction.down},
  '-' => <Direction>{Direction.left, Direction.right},
  'F' => <Direction>{Direction.down, Direction.right},
  '7' => <Direction>{Direction.left, Direction.down},
  'L' => <Direction>{Direction.up, Direction.right},
  'J' => <Direction>{Direction.up, Direction.left},
  _ => throw Exception('Unable to parse character: $c'),
};

String boardToString(MainBoard board) =>
    board.map<String>((e) => e.map(mapAllowedShape).join()).join('\n');
String mapAllowedShape(AllowedShapes s) => switch (s) {
  var s when s.isEmpty => '#',
  var s
      when s.length == 2 &&
          s.containsAll(<Direction>{Direction.up, Direction.down}) =>
    '|',
  var s
      when s.length == 2 &&
          s.containsAll(<Direction>{Direction.left, Direction.right}) =>
    '-',
  var s
      when s.length == 2 &&
          s.containsAll(<Direction>{Direction.down, Direction.right}) =>
    'F',
  var s
      when s.length == 2 &&
          s.containsAll(<Direction>{Direction.left, Direction.down}) =>
    '7',
  var s
      when s.length == 2 &&
          s.containsAll(<Direction>{Direction.up, Direction.right}) =>
    'L',
  var s
      when s.length == 2 &&
          s.containsAll(<Direction>{Direction.up, Direction.left}) =>
    'J',
  _ => '.',
};

enum Direction { up, down, left, right }

typedef AllowedShapes = Set<Direction>;
typedef MainBoard = List<List<AllowedShapes>>;
