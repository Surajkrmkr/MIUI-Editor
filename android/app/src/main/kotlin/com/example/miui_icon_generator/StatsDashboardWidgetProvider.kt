package com.example.miui_icon_generator

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Full overview dashboard widget (Downloads + Revenue + Top Designer). */
class StatsDashboardWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.stats_widget_dashboard).apply {
                // Header
                val accounts = widgetData.getString("dash_accounts", "")
                setTextViewText(R.id.widget_dash_accounts, accounts)
                setViewVisibility(R.id.widget_dash_accounts, if (accounts.isNullOrEmpty()) View.GONE else View.VISIBLE)

                // Downloads card
                setTextViewText(R.id.widget_dash_downloads, widgetData.getString("dash_downloads", "—"))
                val change = widgetData.getString("dash_change", "")
                setTextViewText(R.id.widget_dash_change, change)
                if (change.isNullOrEmpty()) {
                    setViewVisibility(R.id.widget_dash_change, View.GONE)
                } else {
                    setViewVisibility(R.id.widget_dash_change, View.VISIBLE)
                    val isUp = widgetData.getBoolean("dash_up", true)
                    setTextColor(
                        R.id.widget_dash_change,
                        if (isUp) Color.parseColor("#2FD38A") else Color.parseColor("#FF5A76"),
                    )
                }
                setTextViewText(R.id.widget_dash_week, widgetData.getString("dash_week", ""))

                // Revenue card
                setTextViewText(R.id.widget_dash_revenue, widgetData.getString("dash_revenue", "—"))
                setTextViewText(R.id.widget_dash_revenue_sub, widgetData.getString("dash_revenue_sub", ""))
                setTextViewText(R.id.widget_dash_remainder, widgetData.getString("dash_remainder", ""))

                // Top Designer card
                setTextViewText(R.id.widget_dash_designer, widgetData.getString("dash_designer", "—"))
                setTextViewText(R.id.widget_dash_designer_stat, widgetData.getString("dash_designer_stat", ""))
                setTextViewText(R.id.widget_dash_designer_sub, widgetData.getString("dash_designer_sub", "Weekly leader"))

                // Footer
                setTextViewText(R.id.widget_dash_footer, widgetData.getString("dash_footer", "Theme Stats · Tap to open"))

                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}

