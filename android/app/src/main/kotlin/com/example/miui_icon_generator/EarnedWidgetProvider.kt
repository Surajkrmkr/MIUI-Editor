package com.example.miui_icon_generator

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Today's AdMob + Google Play earnings. */
class EarnedWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.earned_widget).apply {
                setTextViewText(R.id.earned_value, widgetData.getString("earned_value", "—"))
                val change = widgetData.getString("earned_change", "")
                setTextViewText(R.id.earned_change, change)
                if (change.isNullOrEmpty()) {
                    setViewVisibility(R.id.earned_change, View.GONE)
                } else {
                    setViewVisibility(R.id.earned_change, View.VISIBLE)
                    val up = widgetData.getBoolean("earned_up", true)
                    setTextColor(R.id.earned_change, Color.parseColor(if (up) "#2FD38A" else "#FF5A76"))
                }
                setTextViewText(R.id.earned_split, widgetData.getString("earned_split", "Open Team Shadow"))
                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
