package app.project.barubangunbobo

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.res.Configuration
import android.net.Uri
import android.os.Build
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Widget agenda Catatin (mirip Google Calendar): tanggal hari ini, tombol "+",
 * dan daftar kelas + tugas per hari yang bisa digulir.
 *
 * Flutter hanya mengirim data mentah setiap datanya berubah. Pengelompokan
 * hari dan pembuangan kelas yang selesai dihitung di sini setiap digambar, dan
 * sebuah alarm menggambar ulang widget tepat saat acara mulai/selesai atau
 * tengah malam, sehingga tampilannya tetap benar walau aplikasi tertutup.
 */
class CatatinWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val now = System.currentTimeMillis()
        val isNight =
            (context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
                Configuration.UI_MODE_NIGHT_YES
        // Warna aksen mengikuti pilihan tema di aplikasi (terang / gelap sesuai sistem).
        val accent = widgetData
            .getString(if (isNight) "w_accent_dark" else "w_accent_light", null)
            ?.toLongOrNull()
            ?.toInt()

        val openCalendar = HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            Uri.parse("catatin://widget/calendar"),
        )
        val addTask = HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            Uri.parse("catatin://widget/new-task"),
        )
        val itemTemplate = itemClickTemplate(context)

        appWidgetIds.forEach { widgetId ->
            val adapter = Intent(context, CatatinWidgetService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                // Intent unik per widget supaya sistem tidak memakai ulang adapter lama.
                data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
            }
            val views = RemoteViews(context.packageName, R.layout.catatin_widget).apply {
                setTextViewText(R.id.widget_date, WidgetAgenda.headerDate(widgetData, now))
                setTextViewText(R.id.widget_empty, widgetData.getString("w_empty", "") ?: "")
                if (accent != null) setInt(R.id.widget_add, "setColorFilter", accent)
                setOnClickPendingIntent(R.id.widget_date, openCalendar)
                setOnClickPendingIntent(R.id.widget_add, addTask)
                setRemoteAdapter(R.id.widget_list, adapter)
                setEmptyView(R.id.widget_list, R.id.widget_empty)
                setPendingIntentTemplate(R.id.widget_list, itemTemplate)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
        // Minta daftar dihitung ulang (label hari & kelas selesai mengikuti jam sekarang).
        appWidgetManager.notifyAppWidgetViewDataChanged(appWidgetIds, R.id.widget_list)
        scheduleRefresh(context, WidgetAgenda.nextRefreshAt(widgetData, now))
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_REFRESH) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, CatatinWidgetProvider::class.java))
            if (ids.isNotEmpty()) onUpdate(context, manager, ids)
        }
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarms.cancel(refreshIntent(context))
    }

    /**
     * Template klik untuk baris daftar. Harus bisa diubah (mutable) agar tiap
     * baris dapat menambahkan tautannya sendiri (tugas / matkul yang diketuk).
     */
    private fun itemClickTemplate(context: Context): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
        }
        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) flags = flags or PendingIntent.FLAG_MUTABLE
        return PendingIntent.getActivity(context, 1, intent, flags)
    }

    private fun refreshIntent(context: Context): PendingIntent {
        val intent = Intent(context, CatatinWidgetProvider::class.java).apply { action = ACTION_REFRESH }
        return PendingIntent.getBroadcast(
            context,
            2,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    /** Alarm tidak presisi (tanpa izin tambahan): meleset paling beberapa menit. */
    private fun scheduleRefresh(context: Context, at: Long) {
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarms.set(AlarmManager.RTC, at, refreshIntent(context))
    }

    companion object {
        private const val ACTION_REFRESH = "app.project.barubangunbobo.WIDGET_REFRESH"
    }
}
