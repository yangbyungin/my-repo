double? parseOptionalDouble(String raw) {
  final text = raw.trim().replaceAll(',', '');
  if (text.isEmpty) return null;
  return double.tryParse(text);
}

String formatNumber(double? value, {int digits = 1}) {
  if (value == null) return '-';
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(digits);
}

/// 수정 화면에 저장된 값을 반올림하지 않고 넣는다.
String formatEditableNumber(double? value) {
  if (value == null) return '';
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toString();
}

String yesNoLabel(bool? value) {
  if (value == null) return '미입력';
  return value ? '예' : '아니오';
}
