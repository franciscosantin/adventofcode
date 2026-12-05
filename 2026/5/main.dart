import 'dart:io';

void main(List<String> args) {
  final file = File('data.txt');
  final rawInput = file.readAsStringSync();
  final btns = parseButtons(rawInput);
  testButtons('[9] [*9] [/2] [1->9] [oct] [bksp]', 4268);
  testButtonsPartTwo('[9] [*9] [/2] [1->9] [oct] [bksp]', 35332647);
  print(btns);
  print(sumCombsAtMostThreeButtons(btns));
  print(sumCombsAtMostThreeButtonsPartTwo(btns));
}

void testButtons(String rawInput, int expected) {
  final result = sumCombsAtMostThreeButtons(parseButtons(rawInput));
  if (result != expected) {
    print('Failed test. Expected $expected, got $result.\n$rawInput');
  }
}

void testButtonsPartTwo(String rawInput, int expected) {
  final result = sumCombsAtMostThreeButtonsPartTwo(parseButtons(rawInput));
  if (result != expected) {
    print('Failed test. Expected $expected, got $result.\n$rawInput');
  }
}

int sumCombsAtMostThreeButtons(Set<Button> buttons) {
  final List<Button> btns = buttons.toList();
  final n = btns.length;
  final Set<int> distinctValues = {};
  for (int i = 1; i <= 3; i++) {
    applyCombinations(n, i, (combIdx) {
      final applyBtns = combIdx.map<Button>((idx) => btns[idx]).toList();
      String value = '0';
      for (final Button btn in applyBtns) {
        value = btn.press(value);
      }
      distinctValues.add(int.parse(value));
    });
  }
  return distinctValues.fold<int>(0, (a, b) => a + b);
}

int sumCombsAtMostThreeButtonsPartTwo(Set<Button> buttons) {
  // Part Two
  // press same button until it exceeds 4 digits
  // when it exceeds 4 digits, increment by one the last combination index
  //
  // Avoid repeated calculations
  // Each distinct value reached with combinations of 1 seat
  // can be used to obtain combinations of more seats
  final List<Button> btns = buttons.toList();
  int prevDistinctValuesLength = -1;
  final Set<int> distinctValues = {};
  // initial distinct values
  for (final Button btn in btns) {
    final value = btn.press('0');
    distinctValues.add(int.parse(value));
  }
  while (prevDistinctValuesLength != distinctValues.length) {
    prevDistinctValuesLength = distinctValues.length;
    final newDistinctValues = <int>{};
    for (int value in distinctValues) {
      final String valStr = '$value';
      for (Button btn in btns) {
        final newValue = btn.press(valStr);
        if (newValue.length <= 4 &&
            !distinctValues.contains(int.parse(newValue))) {
          newDistinctValues.add(int.parse(newValue));
        }
      }
    }
    distinctValues.addAll(newDistinctValues);
  }
  return distinctValues.fold<int>(0, (a, b) => a + b);
}

void applyCombinations(
  int n,
  int seats,
  void Function(List<int> combIdx) doWithComb,
) {
  final List<int> idx = List.generate(seats, (_) => 0);
  bool reachedLast = false;
  void incrementComb() {
    int idxToInc = seats - 1;
    while (idxToInc >= 0 && idx[idxToInc] == n - 1) {
      idx[idxToInc] = 0;
      idxToInc--;
    }
    if (idxToInc < 0) {
      reachedLast = true;
    } else {
      idx[idxToInc]++;
    }
  }

  while (!reachedLast) {
    doWithComb(idx);
    incrementComb();
  }
}

class FancyMicrowave {
  final Set<Button> buttons;
  String value;

  FancyMicrowave(this.buttons, {this.value = ''});
}

sealed class Button {
  const Button();
  String press(String mValue);
}

class AppendNum extends Button {
  final int number;

  const AppendNum(this.number);

  @override
  String press(String mValue) => mValue == '0' ? '$number' : '$mValue$number';
  @override
  String toString() => '[$number]';
}

class MultiplyByNum extends Button {
  final int number;

  const MultiplyByNum(this.number);

  @override
  String press(String mValue) => '${int.parse(mValue) * number}';
  @override
  String toString() => '[*$number]';
}

class DivideByNum extends Button {
  final int number;

  const DivideByNum(this.number);

  @override
  String press(String mValue) => '${int.parse(mValue) ~/ number}';
  @override
  String toString() => '[/$number]';
}

class ReplaceByNum extends Button {
  final int a, b;

  const ReplaceByNum(this.a, this.b);

  @override
  String press(String mValue) => mValue.replaceAll('$a', '$b');
  @override
  String toString() => '[$a->$b]';
}

class ToOctal extends Button {
  const ToOctal();

  @override
  String press(String mValue) => '${int.parse(mValue).toRadixString(8)}';
  @override
  String toString() => '[oct]';
}

class Bksp extends Button {
  const Bksp();

  @override
  String press(String mValue) {
    final aux = mValue == '0' ? '0' : mValue.substring(0, mValue.length - 1);
    return aux.isEmpty ? '0' : aux;
  }

  @override
  String toString() => '[bksp]';
}

Set<Button> parseButtons(String rawButtons) =>
    rawButtons.split(' ').map((e) => e.trim()).map(parseButton).toSet();

Button parseButton(String rawButton) {
  rawButton = rawButton.replaceAll('[', '');
  rawButton = rawButton.replaceAll(']', '');
  final replaceByRegex = RegExp(r'^(\d+)\s*->\s*(\d+)$');
  final singleNumberRegex = RegExp(r'^(\d+)$');
  final multiplyRegex = RegExp(r'^\*(\d+)$');
  final divideRegex = RegExp(r'^\/(\d+)$');
  final octRegex = RegExp(r'^oct$');
  final bkspRegex = RegExp(r'^bksp$');
  if (replaceByRegex.hasMatch(rawButton)) {
    final int a = int.parse(
      rawButton.substring(0, rawButton.indexOf('-')).trim(),
    );
    final int b = int.parse(
      rawButton.substring(rawButton.indexOf('>') + 1).trim(),
    );
    return ReplaceByNum(a, b);
  } else if (singleNumberRegex.hasMatch(rawButton)) {
    final int number = int.parse(rawButton.trim());
    return AppendNum(number);
  } else if (multiplyRegex.hasMatch(rawButton)) {
    rawButton = rawButton.replaceAll('*', '');
    final int number = int.parse(rawButton.trim());
    return MultiplyByNum(number);
  } else if (divideRegex.hasMatch(rawButton)) {
    rawButton = rawButton.replaceAll('/', '');
    final int number = int.parse(rawButton.trim());
    return DivideByNum(number);
  } else if (octRegex.hasMatch(rawButton)) {
    return const ToOctal();
  } else if (bkspRegex.hasMatch(rawButton)) {
    return const Bksp();
  }
  throw Exception('Unknown button format: $rawButton');
}
