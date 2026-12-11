import 'dart:io';

void main(List<String> args) {
  testAll();
  final file = File('data.txt');
  final rawData = file.readAsStringSync();
  final pg = mapRaw(rawData);
  final result = genPass(pg);
  print(result);
}

void testAll() {
  test('test1.txt', 'dceacbed');
}

void test(String path, String expected) {
  final file = File(path);
  final rawData = file.readAsStringSync();
  final pg = mapRaw(rawData);
  final result = genPass(pg);
  if (result != expected) {
    print('Test failed. Expected $expected, got $result');
  }
}

String genPass(PasswordGeneration pg) {
  StringBuffer buffer = StringBuffer(pg.seed);
  int step = 0;
  while (buffer.length < pg.length + pg.start) {
    for (int i = step; i < step + 1; i++) {
      final String copyRev = buffer.toString().substring(step, 2 * step + 1);
      for (int charCode in copyRev.codeUnits.reversed)
        buffer.writeCharCode(charCode);
    }
    step++;
  }
  return buffer.toString().substring(pg.start, pg.start + pg.length);
}

class PasswordGeneration {
  final String seed;
  final int start;
  final int length;
  const PasswordGeneration(this.seed, this.start, this.length);
}

PasswordGeneration mapRaw(String raw) {
  final lines = raw.split('\n').where((e) => e.isNotEmpty).toList();
  final String seed = lines[0].substring(lines[0].indexOf(':') + 1).trim();
  final int start = int.parse(
    lines[1].substring(lines[1].indexOf(':') + 1).trim(),
  );
  final int length = int.parse(
    lines[2].substring(lines[2].indexOf(':') + 1).trim(),
  );
  return PasswordGeneration(seed, start - 1, length);
}
