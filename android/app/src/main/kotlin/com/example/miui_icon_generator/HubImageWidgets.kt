package com.example.miui_icon_generator

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

/** Shows a PNG rendered by Flutter (HubWidgets) under [key]. */
abstract class HubImageWidget(private val key: String, private val module: String) : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.hub_image_widget)
            val path = widgetData.getString(key, null)
            val bmp = if (path != null && File(path).exists()) BitmapFactory.decodeFile(path) else null
            if (bmp != null) {
                views.setImageViewBitmap(R.id.hub_widget_image, bmp)
                views.setViewVisibility(R.id.hub_widget_image, View.VISIBLE)
                views.setViewVisibility(R.id.hub_widget_empty, View.GONE)
            } else {
                views.setViewVisibility(R.id.hub_widget_image, View.GONE)
                views.setViewVisibility(R.id.hub_widget_empty, View.VISIBLE)
            }
            views.setOnClickPendingIntent(R.id.hub_widget_root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse("teamshadow://module/$module")))
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}

class CoachWeekWidget : HubImageWidget("w_coach_week", "coach")
class CoachTodayWidget : HubImageWidget("w_coach_today", "coach")
class CoachHeatWidget : HubImageWidget("w_coach_heat", "coach")
class JobsPipelineWidget : HubImageWidget("w_jobs", "jobs")
class AdMobRevenueWidget : HubImageWidget("w_admob", "googleadmob")
class PlaySalesWidget : HubImageWidget("w_play", "googleplay")
class ThreadsAudienceWidget : HubImageWidget("w_threads", "threads")
class TelegramAudienceWidget : HubImageWidget("w_telegram", "telegram")
class PinterestShortcutWidget : HubImageWidget("w_pinterest", "pinterest")
class FunnelShortcutWidget : HubImageWidget("w_funnel", "funnel")
class FontsShortcutWidget : HubImageWidget("w_fonts", "fonts")
class WidgetLibraryShortcutWidget : HubImageWidget("w_library", "widgets")
