import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    // Voice input intentionally removed.
    // Reasons:
    // - Huawei devices without GMS
    // - APK size constraints
    // - Runtime download not allowed
    // Decision: product does NOT support voice input.
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
