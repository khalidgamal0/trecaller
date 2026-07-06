import Flutter
import UIKit
import CallKit

@main
@objc class AppDelegate: FlutterAppDelegate {
    private let CHANNEL = "com.youssefelbedwehy.manho/blocker"

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let controller = window?.rootViewController as! FlutterViewController
        let channel = FlutterMethodChannel(
            name: CHANNEL,
            binaryMessenger: controller.binaryMessenger
        )

        channel.setMethodCallHandler { [weak self] (call, result) in
            switch call.method {
            case "blockNumber":
                if let args = call.arguments as? [String: Any],
                   let number = args["number"] as? String {
                    self?.blockNumber(number)
                    result(true)
                } else {
                    result(FlutterError(code: "INVALID", message: "Number is empty", details: nil))
                }
            case "unblockNumber":
                if let args = call.arguments as? [String: Any],
                   let number = args["number"] as? String {
                    self?.unblockNumber(number)
                    result(true)
                } else {
                    result(FlutterError(code: "INVALID", message: "Number is empty", details: nil))
                }
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    private func blockNumber(_ number: String) {
        let padded = number.hasPrefix("+") ? String(number.dropFirst()) : number
        let digits = padded.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        guard let store = CXCallDirectoryManager.sharedInstance else { return }

        let kv: [[String: Any]] = UserDefaults(suiteName: "group.com.youssefelbedwehy.manho")?
            .array(forKey: "blockedNumbers") as? [[String: Any]] ?? []

        var updated = kv
        updated.append(["phoneNumber": Int64(digits) ?? 0, "blocked": true])

        UserDefaults(suiteName: "group.com.youssefelbedwehy.manho")?
            .set(updated, forKey: "blockedNumbers")

        CXCallDirectoryManager.sharedInstance.reloadExtension(
            withIdentifier: "com.youssefelbedwehy.manho.CallDirectoryExtension"
        ) { _ in }
    }

    private func unblockNumber(_ number: String) {
        let padded = number.hasPrefix("+") ? String(number.dropFirst()) : number
        let digits = padded.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()

        var updated: [[String: Any]] = UserDefaults(suiteName: "group.com.youssefelbedwehy.manho")?
            .array(forKey: "blockedNumbers") as? [[String: Any]] ?? []

        updated.removeAll { ($0["phoneNumber"] as? Int64) == Int64(digits) }

        UserDefaults(suiteName: "group.com.youssefelbedwehy.manho")?
            .set(updated, forKey: "blockedNumbers")

        CXCallDirectoryManager.sharedInstance.reloadExtension(
            withIdentifier: "com.youssefelbedwehy.manho.CallDirectoryExtension"
        ) { _ in }
    }
}
