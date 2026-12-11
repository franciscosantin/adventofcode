import 'dart:io';

void main(List<String> args) {
  testAll();
  final file = File('data.txt');
  final rawData = file.readAsStringSync();
  final lines = rawData.split('\n').where((e) => e.isNotEmpty).toList();
  final instructions = lines.map<Instruction>(parseInstruction).toList();
  final location = getLocationById(2026, instructions);
  print(location);
  final locationIds = getItemLocationIds(2026, instructions);
  print(locationIds);
  // 530381 (fuerza bruta hasta 6000000) too low
  print(locationIds.length);
}

void testAll() {
  test('test1.txt', 3545);
  test2('test1.txt', <int>{
    412,
    415,
    416,
    421,
    422,
    423,
    424,
    429,
    430,
    433,
    438,
    441,
    442,
    447,
    448,
    449,
    450,
    455,
    456,
    459,
    460,
    463,
    464,
    469,
    470,
    471,
    472,
    477,
    478,
    481,
    486,
    489,
    490,
    495,
    496,
    497,
    498,
    503,
    504,
    507,
  });
}

void test(String path, int expected) {
  final file = File(path);
  final rawData = file.readAsStringSync();
  final lines = rawData.split('\n').where((e) => e.isNotEmpty).toList();
  final instructions = lines.map<Instruction>(parseInstruction).toList();
  final location = getLocationById(2026, instructions);
  if (location != expected) {
    print('Failed test. Expected $expected, got $location');
  }
}

void test2(String path, Set<int> expected) {
  final file = File(path);
  final rawData = file.readAsStringSync();
  final lines = rawData.split('\n').where((e) => e.isNotEmpty).toList();
  final instructions = lines.map<Instruction>(parseInstruction).toList();
  final locationIds = getItemLocationIds(2026, instructions);
  if (locationIds.length != locationIds.intersection(expected).length) {
    print('Failed test. Expected $expected, got $locationIds');
  }
}

sealed class Instruction {
  final bool Function(int) condition;
  const Instruction(this.condition);
  int apply(int acc);
  Set<int> reverse(int result);
}

class AddInstruction extends Instruction {
  final int value;

  const AddInstruction(this.value, super.condition);

  @override
  int apply(int acc) {
    if (condition(acc)) return acc + value;
    return acc;
  }

  @override
  String toString() => 'acc = acc + $value if ...';

  @override
  Set<int> reverse(int result) => {
    ...(!condition(result) ? {result} : {}),
    ...(condition(result - value) ? {result - value} : {}),
  };
}

class MinusSubtractionInstruction extends Instruction {
  final int value;

  const MinusSubtractionInstruction(this.value, super.condition);

  @override
  int apply(int acc) {
    if (condition(acc)) return value - acc;
    return acc;
  }

  @override
  String toString() => 'acc = $value - acc if ...';

  @override
  Set<int> reverse(int result) => {
    ...(!condition(result) ? {result} : {}),
    ...(condition(value - result) ? {value - result} : {}),
  };
}

int getLocationById(int id, List<Instruction> instructions) {
  int acc = id;
  for (Instruction inst in instructions) {
    acc = inst.apply(acc);
  }
  return acc;
}

Set<int> getItemLocationIds(int itemId, List<Instruction> instructions) {
  Set<int> possibleIds = {itemId};
  // Usar rangos
  for (Instruction inst in instructions.reversed) {
    possibleIds = possibleIds.fold<Set<int>>(
      <int>{},
      (a, b) => a.union(inst.reverse(b)),
    );
  }
  return possibleIds;
}

Instruction parseInstruction(String raw) {
  RegExp compReg = RegExp(r'(<=|>=|==|!=|<|>)');
  ;
  String mainPart = raw.contains('if')
      ? raw.substring(0, raw.indexOf('if'))
      : raw;
  final bool Function(int) cond = raw.contains('if')
      ? (v) {
          final compMatch = compReg.firstMatch(raw)!;
          final compRaw = raw.substring(compMatch.start, compMatch.end);
          final int compareTo = int.parse(
            raw.substring(raw.indexOf(compRaw) + 2).trim(),
          );
          return switch (compRaw) {
            '>=' => v >= compareTo,
            '<=' => v <= compareTo,
            '>' => v > compareTo,
            '<' => v < compareTo,
            '==' => v == compareTo,
            '!=' => v != compareTo,
            _ => throw Exception('Unable to parse comparison string: $compRaw'),
          };
        }
      : (_) => true;
  if (mainPart.contains('+')) {
    final int value = int.parse(
      mainPart.substring(mainPart.indexOf('+') + 1).trim(),
    );
    return AddInstruction(value, cond);
  } else if (mainPart.contains('-')) {
    final int value = int.parse(
      mainPart
          .substring(mainPart.indexOf('=') + 1, mainPart.indexOf('- acc'))
          .trim(),
    );
    return MinusSubtractionInstruction(value, cond);
  }
  throw Exception('Unable to parse instruction: $raw');
}

// Another implementation of Set<int>
// Store values as ranges instead of Set<int>
// Calculate new values using ranges as well
typedef Segment = ({int start, int end});

class SegmentTree {
  final List<Segment> segments;
  const SegmentTree([this.segments = const []]);

  SegmentTree union(SegmentTree another) {
    int i = 0;
    int j = 0;
  }
}
