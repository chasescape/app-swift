import Flutter
import MapKit
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
    private var mapsSearchChannel: FlutterMethodChannel?

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self)
        let launched = super.application(application, didFinishLaunchingWithOptions: launchOptions)
        if let controller = window?.rootViewController as? FlutterViewController {
            let channel = FlutterMethodChannel(
                name: "enkou.apple_maps/search",
                binaryMessenger: controller.binaryMessenger
            )
            channel.setMethodCallHandler { call, result in
                guard call.method == "searchPlaces" else {
                    result(FlutterMethodNotImplemented)
                    return
                }
                let arguments = call.arguments as? [String: Any]
                let query = (arguments?["query"] as? String ?? "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                guard !query.isEmpty else {
                    result([])
                    return
                }
                let request = MKLocalSearch.Request()
                request.naturalLanguageQuery = query
                MKLocalSearch(request: request).start { response, error in
                    DispatchQueue.main.async {
                        if let error = error {
                            result(FlutterError(
                                code: "MAP_SEARCH_FAILED",
                                message: error.localizedDescription,
                                details: nil
                            ))
                            return
                        }
                        let places: [[String: Any]] = (response?.mapItems ?? []).map { item in
                            [
                                "name": item.name ?? "",
                                "subtitle": item.placemark.title ?? "",
                                "lat": item.placemark.coordinate.latitude,
                                "lng": item.placemark.coordinate.longitude,
                            ]
                        }
                        result(places)
                    }
                }
            }
            mapsSearchChannel = channel
        }
        return launched
    }
    
    override func applicationDidBecomeActive(_ application: UIApplication) {
        super.applicationDidBecomeActive(application)
    }
}
