package app.project.barubangunbobo

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.util.Log
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import es.antonborri.home_widget.HomeWidgetPlugin

/** Penyedia isi daftar agenda untuk widget (daftar yang bisa digulir). */
class CatatinWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory = CatatinWidgetFactory(applicationContext)
}

class CatatinWidgetFactory(private val context: Context) : RemoteViewsService.RemoteViewsFactory {
    private var rows: List<WidgetAgenda.Row> = emptyList()

    override fun onCreate() {}

    /** Dipanggil sistem tiap `notifyAppWidgetViewDataChanged`: hitung ulang menurut jam sekarang. */
    override fun onDataSetChanged() {
        // Bila gagal dihitung, tampilkan daftar kosong (bukan "Loading" selamanya).
        rows = try {
            WidgetAgenda.rows(HomeWidgetPlugin.getData(context), System.currentTimeMillis())
        } catch (e: Exception) {
            Log.e(TAG, "Gagal menyusun agenda widget", e)
            emptyList()
        }
    }

    override fun onDestroy() {
        rows = emptyList()
    }

    override fun getCount(): Int = rows.size

    override fun getViewAt(position: Int): RemoteViews =
        try {
            buildRow(rows.getOrNull(position))
        } catch (e: Exception) {
            Log.e(TAG, "Gagal menggambar baris widget", e)
            blankRow()
        }

    private fun blankRow() = RemoteViews(context.packageName, R.layout.widget_item_header)

    private fun buildRow(row: WidgetAgenda.Row?): RemoteViews {
        val pkg = context.packageName
        return when (row) {
            is WidgetAgenda.Row.Item -> RemoteViews(pkg, R.layout.widget_item_event).apply {
                setTextViewText(R.id.item_title, row.title)
                setTextViewText(R.id.item_subtitle, row.subtitle)
                setInt(
                    R.id.item_bar,
                    "setBackgroundColor",
                    if (row.overdue) context.getColor(R.color.widget_overdue) else row.color,
                )
                // Ketuk satu acara membuka layar tugas / matkul itu.
                setOnClickFillInIntent(R.id.item_root, Intent().setData(Uri.parse(row.link)))
            }
            is WidgetAgenda.Row.Header -> RemoteViews(pkg, R.layout.widget_item_header).apply {
                setTextViewText(R.id.item_header, row.text)
                setTextColor(
                    R.id.item_header,
                    context.getColor(if (row.overdue) R.color.widget_overdue else R.color.widget_text_secondary),
                )
            }
            null -> blankRow()
        }
    }

    override fun getLoadingView(): RemoteViews = blankRow()

    override fun getViewTypeCount(): Int = 2

    override fun getItemId(position: Int): Long = position.toLong()

    override fun hasStableIds(): Boolean = false
}

private const val TAG = "CatatinWidget"
