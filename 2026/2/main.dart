import 'dart:io';

const distM = <String, int>{'r': 0, 'o': 1, 'y': 2, 'g': 3, 'b': 4, 'v': 5};
const toLetters = ['r', 'o', 'y', 'g', 'b', 'v'];
const roundLength = 6;

void main(List<String> args) async {
  // Orden: roygbv
  // red orange yellow green blue violet
  var file = File('data.txt');
  var input = await file.readAsString();
  print(distanceTraveled(input));
  print(distanceTraveled('rryrbo'));
  print(distanceTraveled(rearrange(input)));
}

String rearrange(String path) {
  var freq = <int>[0, 0, 0, 0, 0, 0];
  for (int i = 0; i < path.length; i++) {
    int? curr = distM[path[i]];
    if (curr == null) continue;
    freq[curr] += 1;
  }
  String result = '';
  bool stop = false;
  while (!stop) {
    var curr = 0;
    var maximumDist = 0;
    var nextPos = 0;
    stop = true;
    for (int i = 0; i < freq.length; i++) {
      if (freq[i] == 0) continue;
      stop = false;
      int currDist = distance(curr, i);
      if (currDist > maximumDist) {
        nextPos = i;
        maximumDist = currDist;
      }
    }
    if (stop) break;
    result =
        result +
        List.generate(freq[nextPos], (_) => toLetters[nextPos]).join('');
    freq[nextPos] = 0;
  }

  return result;
}

int distance(int a, b) => b <= a ? roundLength - a + b : b - a;
int distanceTraveled(String path) {
  var pos = 0;
  int ans = 0;
  for (int i = 0; i < path.length; i++) {
    int? nextPos = distM[path[i]];
    if (nextPos == null) continue;
    ans += distance(pos, nextPos);
    pos = nextPos;
  }
  return ans;
}
