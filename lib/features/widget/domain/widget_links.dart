/// Tautan yang dikirim widget saat diketuk, mis. `catatin://widget/task/abc`.
const widgetLinkScheme = 'catatin';
const widgetLinkHost = 'widget';

/// Ubah tautan widget menjadi rute aplikasi; null bila bukan tautan widget
/// atau tidak dikenal.
///
/// - `new-task` → form tugas baru
/// - `task/<id>` → daftar tugas (tab Tugas), bukan form ubah
/// - `course/<id>` → daftar mata kuliah
/// - `calendar` → tab kalender
///
/// Id pada `task/<id>` dan `course/<id>` sengaja tidak dipakai: mengetuk acara
/// di widget hanya membuka layar daftarnya, tidak langsung ke form ubah.
String? widgetLinkToRoute(Uri? uri) {
  if (uri == null || uri.scheme != widgetLinkScheme || uri.host != widgetLinkHost) return null;
  final seg = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (seg.isEmpty) return null;
  return switch (seg.first) {
    'new-task' => '/tasks/new',
    'task' => '/tasks',
    'course' => '/calendar/courses',
    'calendar' => '/calendar',
    _ => null,
  };
}