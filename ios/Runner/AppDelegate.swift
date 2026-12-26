import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var alarmChannel: FlutterMethodChannel?
  private var initialPrayerName: String?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let messenger = engineBridge.applicationRegistrar.messenger()
    let channel = FlutterMethodChannel(name: "com.adhan.offline/alarm", binaryMessenger: messenger)
    self.alarmChannel = channel

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      switch call.method {
      case "requestPermissions":
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
          DispatchQueue.main.async {
            result(granted)
          }
        }
      case "scheduleAlarms":
        let args = call.arguments as? [String: Any]
        let alarms = args?["alarms"] as? [[String: Any]] ?? []
        self.scheduleIOSNotifications(alarms: alarms)
        result(true)
      case "stopActiveAdhan":
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        result(true)
      case "getInitialTriggeredPrayer":
        let value = self.initialPrayerName
        self.initialPrayerName = nil
        result(value)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func scheduleIOSNotifications(alarms: [[String: Any]]) {
    let center = UNUserNotificationCenter.current()
    center.removeAllPendingNotificationRequests()

    // iOS allows up to 64 pending local notifications; 7 days * 5 prayers = 35.
    let nowMs = Date().timeIntervalSince1970 * 1000.0
    for alarm in alarms.prefix(60) {
      guard let id = alarm["id"] as? Int,
            let triggerMs = alarm["triggerAtMillis"] as? Double,
            triggerMs > nowMs else { continue }

      let prayerName = alarm["prayerName"] as? String ?? "fajr"
      let title = alarm["title"] as? String ?? "حان الآن موعد الصلاة"
      let body = alarm["body"] as? String ?? ""

      let content = UNMutableNotificationContent()
      content.title = title
      content.body = body
      content.sound = UNNotificationSound.default
      content.userInfo = ["prayerName": prayerName]

      let triggerDate = Date(timeIntervalSince1970: triggerMs / 1000.0)
      let components = Calendar.current.dateComponents(
        [.year, .month, .day, .hour, .minute, .second],
        from: triggerDate
      )
      let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
      let request = UNNotificationRequest(
        identifier: "adhan_\(id)",
        content: content,
        trigger: trigger
      )
      center.add(request)
    }
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    if let prayer = notification.request.content.userInfo["prayerName"] as? String {
      alarmChannel?.invokeMethod("onPrayerTriggered", arguments: prayer)
    }
    completionHandler([.banner, .sound])
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    if let prayer = response.notification.request.content.userInfo["prayerName"] as? String {
      initialPrayerName = prayer
      alarmChannel?.invokeMethod("onPrayerTriggered", arguments: prayer)
    }
    completionHandler()
  }
}
