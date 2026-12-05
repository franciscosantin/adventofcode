import 'dart:io';

void main(List<String> args) async {
  final file = File('data.txt');
  final str = await file.readAsString();
  final lines = str.split('\n');
  testCase('o??v???y', 5);
  testCase('??bg?v??', 4);
  testCase('??b?????', 1);
  print(
    lines
        .where((s) => s.isNotEmpty)
        .map(minInstructionCount)
        .fold<int>(0, (a, b) => a + b),
  );
  print(minInstructionCount(lines.join('')));
}

void testCase(String line, int expected) {
  final result = minInstructionCount(line);
  if (result != expected) {
    print('Test failed. Expected $expected, got $result. $line');
  }
}

int minInstructionCount(String line) {
  var slidingWindowLength = 1;
  while (slidingWindowLength <= line.length) {
    var found = true;
    String slidingWindow = line.substring(0, slidingWindowLength);
    for (int i = 0; i < line.length && found; i += slidingWindowLength) {
      for (
        int k = 0;
        k < slidingWindowLength && i + k < line.length && found;
        k++
      ) {
        int j = i + k;
        if (slidingWindow[k] == '?' && line[j] != '?') {
          slidingWindow =
              slidingWindow.substring(0, k) +
              line[j] +
              slidingWindow.substring(k + 1);
        } else if (slidingWindow[k] != '?' &&
            line[j] != '?' &&
            line[j] != slidingWindow[k]) {
          found = false;
        }
      }
    }
    if (found) return slidingWindowLength;
    slidingWindowLength++;
  }
  return slidingWindowLength;
}
