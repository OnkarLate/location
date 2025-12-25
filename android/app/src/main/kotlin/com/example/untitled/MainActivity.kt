package com.example.untitled // MAKE SURE THIS MATCHES YOUR PACKAGE NAME AT THE TOP OF THE FILE

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import androidx.annotation.NonNull
import androidx.core.app.ActivityCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.geofence/location"
    private var locationManager: LocationManager? = null
    private var lastLocation: Location? = null

    // Simple listener to update our variable whenever user moves
    private val locationListener: LocationListener = object : LocationListener {
        override fun onLocationChanged(location: Location) {
            lastLocation = location
        }
        override fun onStatusChanged(provider: String, status: Int, extras: Bundle) {}
        override fun onProviderEnabled(provider: String) {}
        override fun onProviderDisabled(provider: String) {}
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getLocation") {
                // 1. Check Permissions
                if (ActivityCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
                    // Request permissions if missing (basic implementation)
                    ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.ACCESS_FINE_LOCATION), 1)
                    result.error("PERM_ERROR", "Permissions not granted yet", null)
                } else {
                    // 2. Request Updates (if not already running) to ensure fresh data
                    locationManager?.requestLocationUpdates(LocationManager.GPS_PROVIDER, 1000L, 1f, locationListener)
                    locationManager?.requestLocationUpdates(LocationManager.NETWORK_PROVIDER, 1000L, 1f, locationListener)

                    // 3. Return the last known location
                    val loc = lastLocation ?: locationManager?.getLastKnownLocation(LocationManager.GPS_PROVIDER)

                    if (loc != null) {
                        val latLongString = "${loc.latitude},${loc.longitude}"
                        result.success(latLongString)
                    } else {
                        result.error("UNAVAILABLE", "Location not available yet", null)
                    }
                }
            } else {
                result.notImplemented()
            }
        }
    }
}