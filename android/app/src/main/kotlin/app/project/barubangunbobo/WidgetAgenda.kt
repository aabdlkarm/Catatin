package app.project.barubangunbobo

import android.content.SharedPreferences
import android.net.Uri
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/**
 * Menyusun baris agenda widget dari data mentah yang dikirim Flutter.
 *
 * Pengelompokan hari ("Hari ini", "Besok", "Terlambat") dan pembuangan kelas
 * yang sudah selesai dihitung di sini setiap widget digambar, bukan di Flutter,
 * jadi isinya tetap mengikuti jam sekarang walaupun aplikasi tidak dibuka.
 */
object WidgetAgenda {
    private const val DAY_MS = 86_400_000.0
    private const val MIN_WAIT_MS = 60_000L
    private const val MAX_WAIT_MS = 3_600_000L

    class Event(
        val isTask: Boolean,
        val id: String,
        val title: String,
        val start: Long,
        val end: Long,
        val color: Int,
        val room: String,
    )

    sealed class Row {
        class Header(val text: String, val overdue: Boolean) : Row()

        class Item(
            val title: String,
            val subtitle: String,
            val color: Int,
            val overdue: Boolean,
            val link: String,
        ) : Row()
    }

    fun events(prefs: SharedPreferences): List<Event> {
        val raw = prefs.getString("w_events", null) ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            (0 until arr.length()).map { i ->
                val o = arr.getJSONObject(i)
                Event(
                    isTask = o.optString("k") == "t",
                    id = o.optString("id"),
                    title = o.optString("title"),
                    start = o.optLong("s"),
                    end = o.optLong("e"),
                    color = o.optLong("c").toInt(),
                    room = o.optString("r"),
                )
            }
        } catch (e: Exception) {
            emptyList()
        }
    }

    private fun locale(prefs: SharedPreferences): Locale =
        Locale.forLanguageTag(prefs.getString("w_locale", "id") ?: "id")

    private fun label(prefs: SharedPreferences, key: String): String = prefs.getString(key, "") ?: ""

    /** Tanggal hari ini untuk judul widget, mis. "Selasa, 8 Des". */
    fun headerDate(prefs: SharedPreferences, now: Long): String =
        SimpleDateFormat("EEEE, d MMM", locale(prefs)).format(Date(now))

    private fun startOfDay(ms: Long): Long {
        val c = Calendar.getInstance()
        c.timeInMillis = ms
        c.set(Calendar.HOUR_OF_DAY, 0)
        c.set(Calendar.MINUTE, 0)
        c.set(Calendar.SECOND, 0)
        c.set(Calendar.MILLISECOND, 0)
        return c.timeInMillis
    }

    /** Kelas yang sudah selesai dibuang; tugas (juga yang terlambat) tetap ada. */
    private fun visible(prefs: SharedPreferences, now: Long): List<Event> =
        events(prefs).filter { it.isTask || it.end > now }

    fun rows(prefs: SharedPreferences, now: Long): List<Row> {
        val dayFmt = SimpleDateFormat("EEE, d MMM", locale(prefs))
        val hourFmt = SimpleDateFormat("HH:mm", Locale.ROOT)
        val todayLabel = label(prefs, "w_today")
        val tomorrowLabel = label(prefs, "w_tomorrow")
        val overdueLabel = label(prefs, "w_overdue")
        val dueLabel = label(prefs, "w_due")
        val today0 = startOfDay(now)

        fun hour(ms: Long): String = hourFmt.format(Date(ms))

        fun dayTitle(day: Long): String {
            val text = dayFmt.format(Date(day))
            return when (Math.round((day - today0) / DAY_MS)) {
                0L -> "$todayLabel · $text"
                1L -> "$tomorrowLabel · $text"
                else -> text
            }
        }

        fun item(e: Event, overdue: Boolean): Row.Item {
            val subtitle = if (e.isTask) {
                val whenText = if (overdue) "${dayFmt.format(Date(e.start))} ${hour(e.start)}" else hour(e.start)
                "$dueLabel $whenText"
            } else {
                val range = "${hour(e.start)}–${hour(e.end)}"
                if (e.room.isEmpty()) range else "$range · ${e.room}"
            }
            val kind = if (e.isTask) "task" else "course"
            return Row.Item(e.title, subtitle, e.color, overdue, "catatin://widget/$kind/${Uri.encode(e.id)}")
        }

        val all = visible(prefs, now)
        val overdue = all.filter { it.isTask && it.start < now }.sortedBy { it.start }
        val upcoming = all.filterNot { it.isTask && it.start < now }.sortedBy { it.start }

        val out = mutableListOf<Row>()
        if (overdue.isNotEmpty()) {
            out.add(Row.Header(overdueLabel, true))
            overdue.forEach { out.add(item(it, true)) }
        }
        var lastDay = Long.MIN_VALUE
        for (e in upcoming) {
            val day = startOfDay(e.start)
            if (day != lastDay) {
                lastDay = day
                out.add(Row.Header(dayTitle(day), false))
            }
            out.add(item(e, false))
        }
        return out
    }

    /**
     * Kapan widget perlu digambar ulang: saat acara berikutnya mulai atau
     * selesai, atau tengah malam; paling lama satu jam lagi.
     */
    fun nextRefreshAt(prefs: SharedPreferences, now: Long): Long {
        val midnight = Calendar.getInstance()
        midnight.timeInMillis = startOfDay(now)
        midnight.add(Calendar.DAY_OF_YEAR, 1)
        var next = midnight.timeInMillis
        for (e in visible(prefs, now)) {
            if (e.start > now && e.start < next) next = e.start
            if (e.end > now && e.end < next) next = e.end
        }
        return now + (next - now + 1_000).coerceIn(MIN_WAIT_MS, MAX_WAIT_MS)
    }
}
