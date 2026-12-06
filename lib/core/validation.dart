import 'l10n/strings.dart';

String? requiredText(String? value, {required int max}) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return S.current.required;
  if (v.length > max) return S.current.maxChars(max);
  return null;
}

String? optionalText(String? value, {required int max}) {
  final v = value?.trim() ?? '';
  if (v.length > max) return S.current.maxChars(max);
  return null;
}

/// Trim; string kosong menjadi null.
String? nullIfBlank(String? value) {
  final v = value?.trim() ?? '';
  return v.isEmpty ? null : v;
}
