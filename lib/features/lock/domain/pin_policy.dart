/// Rules for what counts as a valid and acceptable PIN.
abstract final class PinPolicy {
  static const int length = 6;

  static final RegExp _format = RegExp(r'^\d{6}$');

  /// Exactly six ASCII digits.
  static bool isWellFormed(String pin) => _format.hasMatch(pin);

  /// Rejects PINs that are trivial to guess: repeated digits, straight
  /// sequences, and a short list of very common choices.
  static bool isTooWeak(String pin) {
    if (!isWellFormed(pin)) return true;
    if (pin.split('').toSet().length == 1) return true;

    final digits = pin.codeUnits.map((c) => c - 0x30).toList();
    var ascending = true;
    var descending = true;
    for (var i = 1; i < digits.length; i++) {
      if (digits[i] != digits[i - 1] + 1) ascending = false;
      if (digits[i] != digits[i - 1] - 1) descending = false;
    }
    if (ascending || descending) return true;

    return _common.contains(pin);
  }

  static const Set<String> _common = {
    '123123',
    '112233',
    '121212',
    '101010',
    '010101',
    '123321',
    '159753',
    '147258',
    '789456',
    '567890',
    '098765',
    '696969',
    '520520',
    '000111',
    '111000',
  };
}
