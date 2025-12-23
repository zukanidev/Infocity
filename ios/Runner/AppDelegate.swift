import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
)   -> Bool {
    GMSServices.provideAPIKey("SUA_CHAVE_AQUI")
  // ...existing code...
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
