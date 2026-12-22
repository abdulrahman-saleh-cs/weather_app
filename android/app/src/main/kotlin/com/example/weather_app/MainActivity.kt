package com.example.weather_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createAlertsChannel()
    }

    /// The channel the weather-alert pushes use (the server names it in every
    /// push). It must exist before a push arrives, and it is what lets the
    /// alert pop up on the screen ("high" importance).
    private fun createAlertsChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            "weather_alerts",
            "Weather alerts",
            NotificationManager.IMPORTANCE_HIGH
        )
        channel.description = "Rain, wind, heat and other warnings from the forecast"
        getSystemService(NotificationManager::class.java)
            .createNotificationChannel(channel)
    }
}
