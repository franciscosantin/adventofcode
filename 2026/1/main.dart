import 'dart:io';

void main(List<String> args) async {
  var file = File('data.txt');
  var str = await file.readAsString();
  print(str.substring(0, 100));
  var lines = str.split('\n');
  var numbers = <int>[];
  for (var line in lines) {
    if (line.isEmpty) continue;
    numbers.add(int.parse(line));
  }
  Map<int, int> freq = {};
  for (var n in numbers) {
    if (freq[n] == null) {
      freq[n] = 1;
    } else {
      freq[n] = freq[n]! + 1;
    }
  }
  List<(int, int)> nf = [];
  for (var e in freq.entries) {
    nf.add((e.key, e.value));
  }
  nf.sort((a, b) => a.$2 - b.$2);
  print(nf.take(3));
  print(nf.reversed.take(3));
  print(nf.reversed.take(3).fold<int>(1, (a, b) => a * b.$1));
  print(nf.take(3).fold<int>(1, (a, b) => a * b.$1));
}
