import BackgroundTasks
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let bgTaskId = "io.github.u4e0a.oncue.refresh"
  private let iosBgChannelName = "io.github.u4e0a.oncue/ios_background"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if #available(iOS 13.0, *) {
      BGTaskScheduler.shared.register(forTaskWithIdentifier: bgTaskId, using: nil) { [weak self] task in
        guard let refreshTask = task as? BGAppRefreshTask else {
          task.setTaskCompleted(success: false)
          return
        }
        self?.handleAppRefresh(task: refreshTask)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "OnCueIosBackgroundPlugin") {
      let channel = FlutterMethodChannel(
        name: iosBgChannelName,
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { [weak self] call, result in
        switch call.method {
        case "scheduleRefresh":
          let mins = (call.arguments as? [String: Any])?["intervalMinutes"] as? Int ?? 15
          self?.scheduleBackgroundRefresh(intervalMinutes: mins)
          result(true)
        case "cancelRefresh":
          if #available(iOS 13.0, *) {
            BGTaskScheduler.shared.cancel(
              taskRequestWithIdentifier: self?.bgTaskId ?? "io.github.u4e0a.oncue.refresh"
            )
          }
          result(true)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  @available(iOS 13.0, *)
  private func scheduleBackgroundRefresh(intervalMinutes: Int) {
    let request = BGAppRefreshTaskRequest(identifier: bgTaskId)
    request.earliestBeginDate = Date(timeIntervalSinceNow: TimeInterval(max(15, intervalMinutes) * 60))
    try? BGTaskScheduler.shared.submit(request)
  }

  @available(iOS 13.0, *)
  private func handleAppRefresh(task: BGAppRefreshTask) {
    scheduleBackgroundRefresh(intervalMinutes: 15)
    DispatchQueue.main.async {
      let workerEngine = FlutterEngine(name: "oncue_ios_bg_refresh")
      guard workerEngine.run(withEntrypoint: "onCueBackgroundCatchupMain") else {
        task.setTaskCompleted(success: false)
        return
      }
      GeneratedPluginRegistrant.register(with: workerEngine)

      let channel = FlutterMethodChannel(
        name: "io.github.u4e0a.oncue/android_catchup_worker",
        binaryMessenger: workerEngine.binaryMessenger
      )
      var finished = false
      let finish: (Bool) -> Void = { success in
        DispatchQueue.main.async {
          guard !finished else { return }
          finished = true
          channel.setMethodCallHandler(nil)
          workerEngine.destroyContext()
          task.setTaskCompleted(success: success)
        }
      }

      channel.setMethodCallHandler { call, result in
        if call.method == "complete" {
          result(nil)
          finish(true)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }

      task.expirationHandler = {
        finish(false)
      }
    }
  }
}
