import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../domain/widget_agenda.dart';

/// Nama kelas penyedia widget di sisi Android (lihat `CatatinWidgetProvider.kt`).
const androidWidgetProvider = 'app.project.barubangunbobo.CatatinWidgetProvider';

/// Mengirim data ke widget layar utama. Dibungkus agar bisa diganti di test.
abstract class HomeWidgetGateway {
  Future<void> publish(Map<String, String> data);
}

class SystemHomeWidgetGateway implements HomeWidgetGateway {
  const SystemHomeWidgetGateway();

  @override
  Future<void> publish(Map<String, String> data) async {
    // Widget hanya ada di Android; di platform lain / test tidak ada yang dikirim.
    if (!Platform.isAndroid) return;
    try {
      for (final e in data.entries) {
        await HomeWidget.saveWidgetData<String>(e.key, e.value);
      }
      await HomeWidget.updateWidget(qualifiedAndroidName: androidWidgetProvider);
    } on Object catch (e) {
      // Widget tidak boleh menjatuhkan aplikasi (mis. peluncur tidak mendukungnya).
      debugPrint('Widget tidak diperbarui: $e');
    }
  }
}

final homeWidgetGatewayProvider = Provider<HomeWidgetGateway>((_) => const SystemHomeWidgetGateway());

/// Mengirim agenda ke widget hanya bila isinya berubah.
class WidgetSync {
  WidgetSync(this._gateway);

  final HomeWidgetGateway _gateway;
  Map<String, String>? _last;

  Future<void> sync(WidgetAgenda? agenda) async {
    if (agenda == null) return;
    final data = agenda.toData();
    if (_last != null && mapEquals(_last, data)) return;
    _last = data;
    await _gateway.publish(data);
  }
}
