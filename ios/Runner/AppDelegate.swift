import UIKit
import Flutter
import CoreLocation

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate, CLLocationManagerDelegate {

    // Define the Location Manager
    let locationManager = CLLocationManager()

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // 1. Setup the Location Manager
        locationManager.delegate = self
        // Request permission
        locationManager.requestWhenInUseAuthorization()
        // Start tracking
        locationManager.startUpdatingLocation()

        // 2. Setup the Method Channel (Must match the name in Dart)
        let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
        let locationChannel = FlutterMethodChannel(name: "com.example.geofence/location",
                                                  binaryMessenger: controller.binaryMessenger)

        // 3. Listen for calls from Flutter
        locationChannel.setMethodCallHandler({
            (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in

            if call.method == "getLocation" {
                // Return the most recent location
                if let location = self.locationManager.location {
                    let lat = location.coordinate.latitude
                    let long = location.coordinate.longitude
                    let positionString = "\(lat),\(long)"
                    result(positionString)
                } else {
                    result(FlutterError(code: "UNAVAILABLE",
                                        message: "Location not available yet",
                                        details: nil))
                }
            } else {
                result(FlutterMethodNotImplemented)
            }
        })

        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}