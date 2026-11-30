import EventKit
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DeviceAgendaPlugin") {
      DeviceAgendaPlugin.register(with: registrar)
    }
  }
}

/// Calendar and Reminders read on the device with EventKit. Nothing is stored or sent:
/// results go straight to Dart, which only uses them to lay out the receipt.
final class DeviceAgendaPlugin: NSObject, FlutterPlugin {
  private let store = EKEventStore()

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "chronicles/device_agenda", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(DeviceAgendaPlugin(), channel: channel)
  }

  private func entity(_ args: [String: Any]) -> EKEntityType {
    (args["kind"] as? String) == "reminders" ? .reminder : .event
  }

  private func ms(_ date: Date?) -> Any { date.map { Int($0.timeIntervalSince1970 * 1000) } ?? NSNull() }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "status":
      let status = EKEventStore.authorizationStatus(for: entity(args))
      switch status {
      case .notDetermined: result("unknown")
      case .denied, .restricted: result("denied")
      default:
        if #available(iOS 17.0, *) { result(status == .fullAccess ? "granted" : "denied") } else { result(status == .authorized ? "granted" : "denied") }
      }

    case "requestAccess":
      // A store created before the grant can keep seeing no calendars: reset it.
      let done: (Bool, Error?) -> Void = { granted, _ in
        DispatchQueue.main.async {
          if granted { self.store.reset() }
          result(granted)
        }
      }
      if #available(iOS 17.0, *) {
        if entity(args) == .reminder { store.requestFullAccessToReminders(completion: done) } else { store.requestFullAccessToEvents(completion: done) }
      } else {
        store.requestAccess(to: entity(args), completion: done)
      }

    case "calendars":
      result(store.calendars(for: entity(args)).map { ["id": $0.calendarIdentifier, "name": $0.title] })

    case "events":
      guard let from = args["from"] as? Int, let to = args["to"] as? Int else { return result(FlutterError(code: "args", message: nil, details: nil)) }
      let ids = args["calendarIds"] as? [String]
      let calendars = ids?.compactMap { store.calendar(withIdentifier: $0) }
      let predicate = store.predicateForEvents(
        withStart: Date(timeIntervalSince1970: Double(from) / 1000),
        end: Date(timeIntervalSince1970: Double(to) / 1000),
        calendars: (calendars?.isEmpty ?? true) ? nil : calendars)
      result(store.events(matching: predicate).map { e -> [String: Any] in
        let geo = e.structuredLocation?.geoLocation?.coordinate
        return [
          "title": e.title ?? "",
          "start": ms(e.startDate),
          "end": ms(e.endDate),
          "allDay": e.isAllDay,
          "location": e.location ?? NSNull(),
          "calendar": e.calendar?.title ?? NSNull(),
          "latitude": geo.map { $0.latitude } ?? NSNull(),
          "longitude": geo.map { $0.longitude } ?? NSNull(),
        ]
      })

    case "reminders":
      let list = args["list"] as? String
      let calendars = store.calendars(for: .reminder).filter { list == nil || $0.title == list }
      if calendars.isEmpty { return result([]) }
      let predicate = store.predicateForIncompleteReminders(withDueDateStarting: nil, ending: nil, calendars: calendars)
      store.fetchReminders(matching: predicate) { reminders in
        let items = (reminders ?? []).map { r -> [String: Any] in
          ["title": r.title ?? "", "due": self.ms(r.dueDateComponents?.date), "list": r.calendar?.title ?? NSNull()]
        }
        DispatchQueue.main.async { result(items) }
      }

    case "openSettings":
      if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
      result(nil)

    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
