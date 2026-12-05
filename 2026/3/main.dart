import 'dart:io';
import 'dart:math';

void main(List<String> args) async {
  var lines = await parseFile('data.txt');
  runTests();
  print(sqCount(lines));
  // 1015 too low
}

Future<List<String>> parseFile(String path) async {
  var file = File(path);
  var str = await file.readAsString();
  return str.split('\n');
}

int sqCount(List<String> lines) {
  var sqCount = 0;
  final n = lines.length;
  final m = lines[0].length;
  for (int i = 0; i < lines.length; i++) {
    for (int j = 0; j < lines[i].length; j++) {
      if (lines[i][j] == '#') {
        for (int k = 1; k < max(n, m); k++) {
          for (int rotCount = 0; rotCount < k; rotCount++) {
            try {
              // j is j+rotCount
              var orJ = j - rotCount;
              if (lines[i + rotCount][orJ + k] == '#' &&
                  lines[i + k][orJ + k - rotCount] == '#' &&
                  lines[i + k - rotCount][orJ] == '#') {
                sqCount += 1;
              }
            } catch (_) {}
          }
        }
      }
    }
  }
  return sqCount;
}
// k=6, rotCount=3
// (0,3), (3,6), (6,3), (3,0)

void runTests() async {
  const expect = <int>[196, 6];
  var i = 0;
  String path = 'test' + (i + 1).toString() + '.txt';
  File file = File(path);
  while (await file.exists()) {
    final input = await parseFile(path);
    final result = sqCount(input);
    if (result != expect[i]) {
      print('test failed: $path. Expected ${expect[i]}, but got $result');
    }
    i++;
    path = 'test' + (i + 1).toString() + '.txt';
    file = File(path);
  }
}
