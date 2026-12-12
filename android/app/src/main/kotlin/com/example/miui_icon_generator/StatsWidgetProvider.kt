package com.example.miui_icon_generator

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Yesterday's combined downloads (Quick Glance widget). */
class StatsWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.stats_widget).apply {
                setTextViewText(R.id.widget_value, widgetData.getString("day", "—"))
                setTextViewText(R.id.widget_label, widgetData.getString("label", "Open Theme Stats"))
                val change = widgetData.getString("change", "")
                setTextViewText(R.id.widget_change, change)
                if (change.isNullOrEmpty()) {
                    setViewVisibility(R.id.widget_change, View.GONE)
                } else {
                    setViewVisibility(R.id.widget_change, View.VISIBLE)
                    val isUp = widgetData.getBoolean("up", true)
                    setTextColor(
                        R.id.widget_change,
                        if (isUp) Color.parseColor("#2FD38A") else Color.parseColor("#FF5A76"),
                    )
                }
                setTextViewText(R.id.widget_week, widgetData.getString("week", ""))
                val accounts = widgetData.getString("accounts", "")
                setTextViewText(R.id.widget_accounts, accounts)
                if (accounts.isNullOrEmpty()) {
                    setViewVisibility(R.id.widget_accounts, View.GONE)
                } else {
                    setViewVisibility(R.id.widget_accounts, View.VISIBLE)
                }
                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
