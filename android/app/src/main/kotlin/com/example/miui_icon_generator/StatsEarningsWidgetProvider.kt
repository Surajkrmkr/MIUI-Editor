package com.example.miui_icon_generator

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Monetization & Revenue widget (Monthly revenue, flow, paid, pending remainder). */
class StatsEarningsWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.stats_widget_earnings).apply {
                setTextViewText(R.id.widget_earn_period, widgetData.getString("earn_period", "THIS MONTH"))
                setTextViewText(R.id.widget_earn_total, widgetData.getString("earn_total", "—"))
                setTextViewText(R.id.widget_earn_flow, widgetData.getString("earn_flow", "—"))
                setTextViewText(R.id.widget_earn_paid, widgetData.getString("earn_paid", "—"))
                setTextViewText(R.id.widget_earn_remainder, widgetData.getString("earn_remainder", ""))
                setTextViewText(R.id.widget_earn_accounts, widgetData.getString("earn_accounts", ""))

                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}

