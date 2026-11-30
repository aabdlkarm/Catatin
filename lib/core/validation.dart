String? requiredText(String? value, {required int max}) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Wajib diisi';
  if (v.length > max) return 'Maksimal $max karakter';
  return null;
}

String? optionalText(String? value, {required int max}) {
  final v = value?.trim() ?? '';
  if (v.length > max) return 'Maksimal $max karakter';
  return null;
}

/// Trim; string kosong menjadi null.
String? nullIfBlank(String? value) {
  final v = value?.trim() ?? '';
  return v.isEmpty ? null : v;
}
