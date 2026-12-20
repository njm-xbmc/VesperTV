import AVFoundation
import AVKit
import CloudKit
import CoreMedia
import Flutter
import MediaPlayer
import TVServices
import StoreKit
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var icloud: VesperICloud?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    VesperCrashNote.install()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    VesperMenu.register(engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "VesperICloud") {
      icloud = VesperICloud(messenger: registrar.messenger())
    }
    VesperDisplay.register(engineBridge.pluginRegistry)
    VesperTopShelf.register(engineBridge.pluginRegistry)
    VesperCrashNote.register(engineBridge.pluginRegistry)
    VesperSpeech.register(engineBridge.pluginRegistry)
    VesperNowPlaying.register(engineBridge.pluginRegistry)
    VesperPurchase.register(engineBridge.pluginRegistry)
  }
}

/// An Objective-C exception that ends the app (an AVFoundation call refusing its
/// arguments, say) is written to Caches before tvOS ends it; the next session's
/// Send log prints it (`NativeCrash:`, lib/services/app_log.dart). Signals (a bad
/// pointer in the engine or a driver) never get here: `AppLog.step` names what was
/// running then (`LastStep:`). GitHub #20: movies closed the app on 968, no trace.
enum VesperCrashNote {
  static var file: URL? {
    FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
      .appendingPathComponent("vespertv_native_crash.txt")
  }

  static func install() {
    NSSetUncaughtExceptionHandler { exception in
      let frames = exception.callStackSymbols.prefix(24).joined(separator: "\n")
      let note =
        "\(Date()) \(exception.name.rawValue): \(exception.reason ?? "no reason")\n\(frames)"
      if let url = VesperCrashNote.file {
        try? note.write(to: url, atomically: true, encoding: .utf8)
      }
    }
  }

  static func register(_ registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "VesperCrashNote") else { return }
    let channel = FlutterMethodChannel(
      name: "vespertv/crash", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "take" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let url = file, let note = try? String(contentsOf: url, encoding: .utf8) else {
        result(nil)
        return
      }
      try? FileManager.default.removeItem(at: url)
      result(note)
    }
  }
}

/// Apple TV's Top Shelf (lib/services/launcher_channels.dart `topShelf`, channel
/// `vespertv/launcher`, dev-notes/apple-tv-parity-plan.md point 5): the rows Dart sends are
/// kept as JSON in the App Group's defaults, where the TopShelf extension
/// (tvos/TopShelf/ContentProvider.swift) reads them. An item opens the app on
/// `vespertv://launcher?k=<key>`, which reaches Flutter's scene delegate and, through
/// `addSceneDelegate`, this class: `hasLink` / `takeLink` hand it to Dart like Android's
/// launcher links.
final class VesperTopShelf: NSObject, FlutterSceneLifeCycleDelegate {
  static let shared = VesperTopShelf()
  static let appGroup = "group.app.vespertv.player"
  static let contentKey = "vesper_top_shelf"
  /// Top Shelf shows a few dozen items at most; keeps the stored JSON small.
  private static let maxItems = 40

  private var channel: FlutterMethodChannel?
  private var pendingLink: String?

  static func register(_ registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "VesperTopShelf") else { return }
    let channel = FlutterMethodChannel(
      name: "vespertv/launcher", binaryMessenger: registrar.messenger())
    shared.channel = channel
    registrar.addSceneDelegate(shared)
    channel.setMethodCallHandler { call, result in
      shared.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "publish":
      result(publish(call.arguments as? [String: Any] ?? [:]))
    case "liveAlive":
      result(nil)
    case "hasLink":
      result(pendingLink != nil)
    case "takeLink":
      let link = pendingLink
      pendingLink = nil
      result(link)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Stores the rows and tells tvOS to ask the extension again. The report goes to the
  /// Send log (counts only); `shared` = the App Group exists in this build's signature
  /// (without it the extension never sees the rows).
  private func publish(_ args: [String: Any]) -> [String: Any] {
    var rows: [[String: Any]] = []
    var count = 0
    for row in args["rows"] as? [[String: Any]] ?? [] {
      let room = max(0, Self.maxItems - count)
      let items = Array((row["items"] as? [[String: Any]] ?? []).prefix(room))
      if items.isEmpty { continue }
      count += items.count
      rows.append(["title": row["title"] as? String ?? "", "items": items])
    }
    guard let data = try? JSONSerialization.data(withJSONObject: ["rows": rows]) else {
      return ["error": "encode"]
    }
    let shared =
      FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Self.appGroup)
      != nil
    UserDefaults(suiteName: Self.appGroup)?.set(data, forKey: Self.contentKey)
    TVTopShelfContentProvider.topShelfContentDidChange()
    return ["rows": rows.count, "items": count, "bytes": data.count, "shared": shared]
  }

  /// A Top Shelf item opened the app (cold start).
  func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    guard let contexts = connectionOptions?.urlContexts else { return false }
    return take(contexts)
  }

  /// A Top Shelf item while the app was running in the background.
  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    take(URLContexts)
  }

  private func take(_ contexts: Set<UIOpenURLContext>) -> Bool {
    guard
      let url = contexts.map({ $0.url }).first(where: {
        $0.scheme == "vespertv" && $0.host == "launcher"
      })
    else { return false }
    pendingLink = url.absoluteString
    channel?.invokeMethod("link", arguments: nil)
    return true
  }
}

/// The TV follows the video's frame rate (lib/services/apple_tv_display.dart, channel
/// `vespertv/display`, dev-notes/apple-tv-parity-plan.md point 1). tvOS switches only when
/// the viewer's Settings > Video and Audio > Match Content > Match Frame Rate is on
/// (`isDisplayCriteriaMatchingEnabled`), and the public `AVDisplayCriteria` initializer is
/// tvOS 17+. Always SDR (BT.709): mpv tone-maps HDR into the 8-bit Flutter texture, so an
/// HDR mode would show wrong colours.
enum VesperDisplay {
  private static var observers: [NSObjectProtocol] = []

  static func register(_ registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "VesperDisplay") else { return }
    let channel = FlutterMethodChannel(
      name: "vespertv/display", binaryMessenger: registrar.messenger())
    // The TV's own mode switch, for the Send log and `AppLog.step` (GitHub #20:
    // did the app end while the TV was switching, or after?).
    let center = NotificationCenter.default
    observers = [
      center.addObserver(forName: .AVDisplayManagerModeSwitchStart, object: nil, queue: .main) {
        _ in channel.invokeMethod("modeSwitch", arguments: "start")
      },
      center.addObserver(forName: .AVDisplayManagerModeSwitchEnd, object: nil, queue: .main) {
        _ in channel.invokeMethod("modeSwitch", arguments: "end")
      },
    ]
    channel.setMethodCallHandler { call, result in
      DispatchQueue.main.async {
        switch call.method {
        case "match":
          let args = call.arguments as? [String: Any] ?? [:]
          let fps = (args["fps"] as? NSNumber)?.doubleValue ?? 0
          let width = (args["width"] as? NSNumber)?.int32Value ?? 1920
          let height = (args["height"] as? NSNumber)?.int32Value ?? 1080
          let range = args["range"] as? String ?? "sdr"
          let codec = args["codec"] as? String ?? ""
          result(match(fps: fps, width: width, height: height, range: range, codec: codec))
        case "reset":
          manager()?.preferredDisplayCriteria = nil
          result(nil)
        case "status":
          let m = manager()
          var supported = false
          if #available(tvOS 17.0, *) { supported = m != nil }
          result([
            "supported": supported,
            "enabled": m?.isDisplayCriteriaMatchingEnabled ?? false,
            "switching": m?.isDisplayModeSwitchInProgress ?? false,
          ])
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  /// The app's window: its display manager is the one tvOS listens to.
  private static func manager() -> AVDisplayManager? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let windows = scenes.flatMap { $0.windows }
    let window = windows.first(where: { $0.isKeyWindow }) ?? windows.first
    return window?.avDisplayManager
  }

  /// [range]: "sdr", or "pq" / "hlg" for an HDR10 / HLG stream that the native video plane
  /// shows as HDR (lib/services/apple_tv_video_plane.dart): the TV switches to HDR with the
  /// Apple TV's Match Dynamic Range (NuvioTVOS asks the same way). [codec]: mpv's name.
  private static func match(
    fps: Double, width: Int32, height: Int32, range: String, codec: String
  ) -> String {
    guard fps > 0 else { return "no rate" }
    guard #available(tvOS 17.0, *) else { return "unsupported (tvOS 16 or older)" }
    guard let manager = manager() else { return "unsupported (no window)" }
    guard manager.isDisplayCriteriaMatchingEnabled else {
      return "off in the Apple TV's Settings (Match Content)"
    }
    let hdr = range == "pq" || range == "hlg"
    var primaries: CFString = kCVImageBufferColorPrimaries_ITU_R_709_2
    var transfer: CFString = kCVImageBufferTransferFunction_ITU_R_709_2
    var matrix: CFString = kCVImageBufferYCbCrMatrix_ITU_R_709_2
    if hdr {
      primaries = kCVImageBufferColorPrimaries_ITU_R_2020
      transfer =
        range == "hlg"
        ? kCVImageBufferTransferFunction_ITU_R_2100_HLG
        : kCVImageBufferTransferFunction_SMPTE_ST_2084_PQ
      matrix = kCVImageBufferYCbCrMatrix_ITU_R_2020
    }
    let extensions: [String: Any] = [
      kCVImageBufferColorPrimariesKey as String: primaries,
      kCVImageBufferTransferFunctionKey as String: transfer,
      kCVImageBufferYCbCrMatrixKey as String: matrix,
    ]
    let codecType: CMVideoCodecType
    switch codec.lowercased() {
    case "hevc", "h265": codecType = kCMVideoCodecType_HEVC
    case "av1", "av01": codecType = kCMVideoCodecType_AV1
    default: codecType = hdr ? kCMVideoCodecType_HEVC : kCMVideoCodecType_H264
    }
    var description: CMVideoFormatDescription?
    let status = CMVideoFormatDescriptionCreate(
      allocator: kCFAllocatorDefault, codecType: codecType,
      width: max(width, 16), height: max(height, 16),
      extensions: extensions as CFDictionary, formatDescriptionOut: &description)
    guard status == noErr, let format = description else { return "no format (\(status))" }
    manager.preferredDisplayCriteria = AVDisplayCriteria(
      refreshRate: Float(fps), formatDescription: format)
    return String(format: "asked %.3f", fps) + (hdr ? " " + range : "")
  }
}

/// The Siri Remote's Menu button at VesperTV's top screen (lib/services/apple_tv_menu.dart,
/// dev-notes/apple-tv.md). The engine turns every Menu press into Back; at the top screen
/// tvOS expects Menu to leave to the Apple TV Home screen, which the system does when the
/// press goes up the responder chain instead of into Flutter. Dart says ahead when that
/// should happen: `setMenuExits` (the TV home, after each build) and `armMenuExit` (Back
/// reached a top screen: the next Menu press within 10 s).
enum VesperMenu {
  static var exits = false
  static var armedUntil: Date?
  static var channel: FlutterMethodChannel?

  static func register(_ registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "VesperMenu") else { return }
    let channel = FlutterMethodChannel(
      name: "vespertv/tvos", binaryMessenger: registrar.messenger())
    VesperMenu.channel = channel
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "setMenuExits":
        exits = (call.arguments as? Bool) ?? false
        result(syncRecognizers())
      case "armMenuExit":
        armedUntil = Date().addingTimeInterval(10)
        let switched = syncRecognizers()
        NSLog("VesperMenu: armed for 10 s, engine Menu recognizers off: \(switched)")
        // Back to Back after the 10 s, unless pressed meanwhile.
        DispatchQueue.main.asyncAfter(deadline: .now() + 10.5) { _ = syncRecognizers() }
        result(true)
      case "timeZoneId":
        // The device's IANA zone ("Europe/Paris"): Tuliprox weekly
        // recordings (Dart Tuliprox.deviceTimeZone).
        result(TimeZone.current.identifier)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// True when this press goes to the system (leaves the app). Any other
  /// button disarms [armedUntil].
  static func leaves(_ press: UIPress) -> Bool {
    guard press.type == .menu else {
      if armedUntil != nil {
        armedUntil = nil
        _ = syncRecognizers()
      }
      return false
    }
    if exits {
      tell("top screen")
      return true
    }
    if let until = armedUntil, Date() < until {
      armedUntil = nil
      tell("armed")
      return true
    }
    return false
  }

  /// Send log: a Menu press Flutter never sees (owner, build 1050: a page
  /// that Menu couldn't close; if that's a stale "top screen", this says so).
  private static func tell(_ why: String) {
    channel?.invokeMethod("menuToSystem", arguments: why)
  }

  /// A Menu press meant as Back (not leaving). Owner, 1053 / 1055: the Send
  /// log page Menu couldn't close, and no press went to tvOS meanwhile. If
  /// the engine's Menu recognizers are off then, the press reaches nothing:
  /// they're switched back on and Back is sent to Flutter here. Send log
  /// either way (`AppleTvMenu: Menu pressed`).
  static func notePress(_ controller: VesperViewController) {
    let counts = controller.menuRecognizerCounts()
    var note = "engine Menu recognizers on: \(counts.on) of \(counts.total)"
    if counts.total > 0 && counts.on == 0 {
      _ = controller.setMenuRecognizers(enabled: true)
      controller.popRoute()
      note += "; they were off: switched on, Back sent"
    }
    channel?.invokeMethod("menuPress", arguments: note)
  }

  /// The app's Flutter view controller (set when it loads).
  static weak var controller: VesperViewController?

  /// Box test, build 1050 (owner): "Press Menu again" showed, the press did
  /// nothing. The flutter-tvos engine catches Menu with its own gesture
  /// recognizer (`menuPressRecognizer`, `allowedPressTypes` = menu), so
  /// passing the press up the chain never reached tvOS's "leave the app".
  /// While Menu should leave, that recognizer is off; it's back on as soon
  /// as Menu means Back again. Returns how many recognizers were switched.
  static func syncRecognizers() -> Int {
    let armed = armedUntil.map { Date() < $0 } ?? false
    return controller?.setMenuRecognizers(enabled: !(exits || armed)) ?? -1
  }
}

/// The app's Flutter view (Main.storyboard). Menu presses [VesperMenu] lets
/// go skip Flutter and go up the responder chain, where tvOS leaves the app.
class VesperViewController: FlutterViewController {
  private var toSystem = Set<UIPress>()

  override func viewDidLoad() {
    super.viewDidLoad()
    VesperMenu.controller = self
  }

  /// Every gesture recognizer that takes Menu presses on this screen (the
  /// engine's own).
  private func menuRecognizers() -> [UIGestureRecognizer] {
    let menu = NSNumber(value: UIPress.PressType.menu.rawValue)
    var views: [UIView] = []
    func collect(_ v: UIView) {
      views.append(v)
      v.subviews.forEach(collect)
    }
    if let root = viewIfLoaded { collect(root) }
    if let window = viewIfLoaded?.window { views.append(window) }
    return views.flatMap { v in
      (v.gestureRecognizers ?? []).filter { $0.allowedPressTypes.contains(menu) }
    }
  }

  func menuRecognizerCounts() -> (on: Int, total: Int) {
    let all = menuRecognizers()
    return (all.filter { $0.isEnabled }.count, all.count)
  }

  /// Those recognizers on or off. Returns how many changed.
  func setMenuRecognizers(enabled: Bool) -> Int {
    var changed = 0
    for g in menuRecognizers() where g.isEnabled != enabled {
      g.isEnabled = enabled
      changed += 1
    }
    if changed > 0 {
      NSLog("VesperMenu: \(changed) Menu recognizer(s) \(enabled ? "on (Menu = Back)" : "off (Menu leaves)")")
    }
    return changed
  }

  override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
    let leaving = presses.filter { VesperMenu.leaves($0) }
    toSystem.formUnion(leaving)
    if !leaving.isEmpty { next?.pressesBegan(leaving, with: event) }
    let rest = presses.subtracting(leaving)
    if rest.contains(where: { $0.type == .menu }) { VesperMenu.notePress(self) }
    if rest.contains(where: { $0.type == .playPause }) {
      // Send log: Play/Pause reached the app's view, and whether any of the
      // engine's recognizers take it (owner, 1063: nothing on Home).
      let play = NSNumber(value: UIPress.PressType.playPause.rawValue)
      var views: [UIView] = []
      func collect(_ v: UIView) {
        views.append(v)
        v.subviews.forEach(collect)
      }
      if let root = viewIfLoaded { collect(root) }
      if let window = viewIfLoaded?.window { views.append(window) }
      let takers = views.flatMap { v in
        (v.gestureRecognizers ?? []).filter { $0.allowedPressTypes.contains(play) }
      }
      VesperMenu.channel?.invokeMethod(
        "menuPress",
        arguments: "Play/Pause, engine recognizers for it on: "
          + "\(takers.filter { $0.isEnabled }.count) of \(takers.count)")
    }
    if !rest.isEmpty { super.pressesBegan(rest, with: event) }
  }

  override func pressesChanged(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
    let leaving = presses.intersection(toSystem)
    if !leaving.isEmpty { next?.pressesChanged(leaving, with: event) }
    let rest = presses.subtracting(leaving)
    if !rest.isEmpty { super.pressesChanged(rest, with: event) }
  }

  override func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
    let leaving = presses.intersection(toSystem)
    toSystem.subtract(leaving)
    if !leaving.isEmpty { next?.pressesEnded(leaving, with: event) }
    let rest = presses.subtracting(leaving)
    if !rest.isEmpty { super.pressesEnded(rest, with: event) }
  }

  override func pressesCancelled(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
    let leaving = presses.intersection(toSystem)
    toSystem.subtract(leaving)
    if !leaving.isEmpty { next?.pressesCancelled(leaving, with: event) }
    let rest = presses.subtracting(leaving)
    if !rest.isEmpty { super.pressesCancelled(rest, with: event) }
  }
}

/// Backups in the viewer's own iCloud (`vespertv/icloud`, Dart `ICloudBackups`,
/// dev-notes/icloud-backups.md): CloudKit's private database of the container
/// iCloud.app.vespertv.player, record type `Backup` in the zone `Backups`, one
/// record per device (`device-<identifierForVendor>`) replaced by its next backup.
/// The backup is the record's `file` asset; `device`, `app` and `size` list without
/// downloading it. Nothing to sign in to: the device's own Apple ID.
/// The same class is in ios/Runner/AppDelegate.swift and tvos/Runner/AppDelegate.swift:
/// change both.
final class VesperICloud {
  static let containerId = "iCloud.app.vespertv.player"
  private static let recordType = "Backup"
  private let channel: FlutterMethodChannel
  private let zoneID = CKRecordZone.ID(zoneName: "Backups", ownerName: CKCurrentUserDefaultName)
  private var zoneReady = false
  private lazy var database: CKDatabase? =
    VesperICloud.entitled
    ? CKContainer(identifier: VesperICloud.containerId).privateCloudDatabase : nil

  /// CKContainer stops the app when the build lacks the iCloud entitlement (before
  /// the Apple developer portal step, or an export that dropped it), so look for it
  /// in our own code signature first; without it every call answers NOT_SET_UP. The
  /// key is spelled backwards so this code itself doesn't contain it.
  static let entitled: Bool = {
    guard let path = Bundle.main.executablePath,
      let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe)
    else { return false }
    let key = String("secivres-duolci.repoleved.elppa.moc".reversed())
    return data.range(of: Data(key.utf8)) != nil
  }()

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "vespertv/icloud", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let db = database else {
      result(
        FlutterError(
          code: "NOT_SET_UP", message: "iCloud is not enabled in this build", details: nil))
      return
    }
    let args = call.arguments as? [String: Any] ?? [:]
    let reply: (Any?) -> Void = { value in DispatchQueue.main.async { result(value) } }
    switch call.method {
    case "status":
      CKContainer(identifier: Self.containerId).accountStatus { status, _ in
        switch status {
        case .available: reply("available")
        case .noAccount: reply("noAccount")
        case .restricted: reply("restricted")
        default: reply("unavailable")
        }
      }
    case "save":
      guard let content = args["content"] as? String else {
        result(Self.badArguments)
        return
      }
      save(db, content: content, app: args["app"] as? String ?? "", reply: reply)
    case "list":
      list(db, reply: reply)
    case "read":
      guard let id = args["id"] as? String else {
        result(Self.badArguments)
        return
      }
      read(db, id: id, reply: reply)
    case "delete":
      guard let id = args["id"] as? String else {
        result(Self.badArguments)
        return
      }
      let op = CKModifyRecordsOperation(
        recordsToSave: nil, recordIDsToDelete: [CKRecord.ID(recordName: id, zoneID: zoneID)])
      op.qualityOfService = .userInitiated
      op.modifyRecordsResultBlock = { outcome in
        switch outcome {
        case .success: reply(nil)
        case .failure(let error): reply(Self.flutterError(error))
        }
      }
      db.add(op)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// What CloudKit's callbacks (other threads, one after another) fill in.
  private final class Box<T> {
    var value: T
    init(_ value: T) { self.value = value }
  }

  private static let badArguments = FlutterError(
    code: "BAD_ARGS", message: "Missing arguments", details: nil)

  /// This device's record: replaced by each of its backups.
  private var deviceRecordID: CKRecord.ID {
    let key = UIDevice.current.identifierForVendor?.uuidString ?? "unknown"
    return CKRecord.ID(recordName: "device-" + key, zoneID: zoneID)
  }

  /// The `Backups` zone, made once (saving an existing zone changes nothing).
  private func withZone(_ db: CKDatabase, _ next: @escaping (Error?) -> Void) {
    if zoneReady {
      next(nil)
      return
    }
    let op = CKModifyRecordZonesOperation(
      recordZonesToSave: [CKRecordZone(zoneID: zoneID)], recordZoneIDsToDelete: nil)
    op.qualityOfService = .userInitiated
    op.modifyRecordZonesResultBlock = { [weak self] outcome in
      switch outcome {
      case .success:
        self?.zoneReady = true
        next(nil)
      case .failure(let error):
        next(error)
      }
    }
    db.add(op)
  }

  private func save(
    _ db: CKDatabase, content: String, app: String, reply: @escaping (Any?) -> Void
  ) {
    let data = Data(content.utf8)
    let file = FileManager.default.temporaryDirectory
      .appendingPathComponent("vespertv-icloud-\(UUID().uuidString).json")
    do {
      try data.write(to: file)
    } catch {
      reply(Self.flutterError(error))
      return
    }
    // UIKit on the main thread (this call's), not in CloudKit's callbacks.
    let recordID = deviceRecordID
    let deviceName = UIDevice.current.name
    withZone(db) { error in
      if let error = error {
        try? FileManager.default.removeItem(at: file)
        reply(Self.flutterError(error))
        return
      }
      let record = CKRecord(recordType: Self.recordType, recordID: recordID)
      record["file"] = CKAsset(fileURL: file)
      record["device"] = deviceName
      record["app"] = app
      record["size"] = Int64(data.count)
      let op = CKModifyRecordsOperation(recordsToSave: [record], recordIDsToDelete: nil)
      // Replaces whatever this device saved before, without fetching it first.
      op.savePolicy = .allKeys
      op.qualityOfService = .userInitiated
      let failure = Box<Error?>(nil)
      op.perRecordSaveBlock = { _, outcome in
        if case .failure(let error) = outcome { failure.value = error }
      }
      op.modifyRecordsResultBlock = { outcome in
        try? FileManager.default.removeItem(at: file)
        if case .failure(let error) = outcome, failure.value == nil { failure.value = error }
        if let error = failure.value {
          reply(Self.flutterError(error))
        } else {
          reply(nil)
        }
      }
      db.add(op)
    }
  }

  /// Every device's backup (no files downloaded). An account that never saved one
  /// has no zone yet: an empty list.
  private func list(_ db: CKDatabase, reply: @escaping (Any?) -> Void) {
    let config = CKFetchRecordZoneChangesOperation.ZoneConfiguration()
    config.desiredKeys = ["device", "app", "size"]
    let op = CKFetchRecordZoneChangesOperation(
      recordZoneIDs: [zoneID], configurationsByRecordZoneID: [zoneID: config])
    op.qualityOfService = .userInitiated
    let mine = deviceRecordID.recordName
    let out = Box<[[String: Any]]>([])
    op.recordWasChangedBlock = { id, outcome in
      guard case .success(let record) = outcome else { return }
      let modified = record.modificationDate ?? Date()
      out.value.append([
        "id": id.recordName,
        "device": record["device"] as? String ?? "",
        "app": record["app"] as? String ?? "",
        "size": (record["size"] as? NSNumber)?.int64Value ?? 0,
        "modified": Int64(modified.timeIntervalSince1970 * 1000),
        "mine": id.recordName == mine,
      ])
    }
    op.fetchRecordZoneChangesResultBlock = { outcome in
      switch outcome {
      case .success:
        reply(out.value)
      case .failure(let error):
        if Self.missingZone(error) {
          reply(out.value)
        } else {
          reply(Self.flutterError(error))
        }
      }
    }
    db.add(op)
  }

  private func read(_ db: CKDatabase, id: String, reply: @escaping (Any?) -> Void) {
    let op = CKFetchRecordsOperation(recordIDs: [CKRecord.ID(recordName: id, zoneID: zoneID)])
    op.desiredKeys = ["file"]
    op.qualityOfService = .userInitiated
    let text = Box<String?>(nil)
    let failure = Box<Error?>(nil)
    op.perRecordResultBlock = { _, outcome in
      switch outcome {
      case .success(let record):
        // The asset's file is only kept for a while: read it now.
        if let url = (record["file"] as? CKAsset)?.fileURL {
          text.value = try? String(contentsOf: url, encoding: .utf8)
        }
      case .failure(let error):
        failure.value = error
      }
    }
    op.fetchRecordsResultBlock = { outcome in
      if case .failure(let error) = outcome, failure.value == nil { failure.value = error }
      if let value = text.value {
        reply(value)
      } else if let error = failure.value {
        reply(Self.flutterError(error))
      } else {
        reply(FlutterError(code: "CLOUDKIT", message: "This backup has no file", details: nil))
      }
    }
    db.add(op)
  }

  private static func missingZone(_ error: Error) -> Bool {
    guard let ck = error as? CKError else { return false }
    if ck.code == .zoneNotFound || ck.code == .userDeletedZone { return true }
    if ck.code == .partialFailure, let parts = ck.partialErrorsByItemID, !parts.isEmpty {
      return parts.values.allSatisfy {
        let code = ($0 as? CKError)?.code
        return code == .zoneNotFound || code == .userDeletedZone
      }
    }
    return false
  }

  /// Codes Dart turns into words (ICloudBackups.errorMessage).
  private static func flutterError(_ error: Error) -> FlutterError {
    var code = "CLOUDKIT"
    if let ck = error as? CKError {
      switch ck.code {
      case .notAuthenticated: code = "NO_ACCOUNT"
      case .quotaExceeded: code = "QUOTA"
      case .networkUnavailable, .networkFailure, .serviceUnavailable, .requestRateLimited,
        .zoneBusy:
        code = "NETWORK"
      case .permissionFailure, .managedAccountRestricted: code = "RESTRICTED"
      case .badContainer, .missingEntitlement: code = "NOT_SET_UP"
      default: break
      }
    }
    return FlutterError(code: code, message: error.localizedDescription, details: nil)
  }
}

/// Vesper's Read replies aloud on Apple TV (`vespertv/voice`, Dart `VoiceInput`): the
/// iPhone's VesperVoice (ios/Runner/AppDelegate.swift) and Android's VoiceBridge.kt speak
/// on the same channel. Speaking only: tvOS has no speech recognizer (no Speech
/// framework), so `available` is false, the Vesper panel shows no Talk button and the
/// viewer types or talks from the phone. `speak` answers with the voice picked and the
/// synthesizer reports started / finished / cancelled (`speech`): Dart's `Speech:`
/// Send-log lines. Never the words themselves.
final class VesperSpeech: NSObject, AVSpeechSynthesizerDelegate {
  private static let shared = VesperSpeech()
  private let synth = AVSpeechSynthesizer()
  private var channel: FlutterMethodChannel?
  private var startedAt: Date?
  /// The last utterance [speak] started, and the News story being read (Dart
  /// NewsSpeech): its end goes back as `finished news <id>` / `cancelled news <id>`.
  private var lastUtterance: AVSpeechUtterance?
  private var newsUtterance: AVSpeechUtterance?
  private var newsId = 0

  override init() {
    super.init()
    synth.delegate = self
  }

  static func register(_ registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "VesperSpeech") else { return }
    let channel = FlutterMethodChannel(
      name: "vespertv/voice", binaryMessenger: registrar.messenger())
    shared.channel = channel
    channel.setMethodCallHandler { call, result in
      shared.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    switch call.method {
    case "speak":
      let text = args?["text"] as? String ?? ""
      guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
        result(FlutterError(code: "EMPTY", message: "nothing to say", details: nil))
        return
      }
      result(speak(text, lang: args?["lang"] as? String ?? "en-US"))
    case "speakNews":
      // Apple's synthesizer takes the whole story at once.
      let parts = args?["parts"] as? [String] ?? []
      let text = parts.joined(separator: " ")
      guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
        result(FlutterError(code: "EMPTY", message: "nothing to read", details: nil))
        return
      }
      let line = speak(text, lang: args?["lang"] as? String ?? "en-US")
      newsId = (args?["id"] as? NSNumber)?.intValue ?? 0
      newsUtterance = lastUtterance
      result(line)
    case "stopSpeaking":
      let was = synth.isSpeaking
      synth.stopSpeaking(at: .immediate)
      result(was ? "stopped while speaking" : "stop (nothing was speaking)")
    case "available", "hasPermission", "requestPermission", "takeAssist":
      result(false)
    case "stop", "cancel":
      result(nil)
    case "start":
      result(
        FlutterError(
          code: "UNAVAILABLE", message: "no speech recognizer on Apple TV", details: nil))
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// A new reply cuts the one being read. The app's language ("fr-CA"), else that
  /// language's other voice ("fr"), else the Apple TV's own. Returns the Send-log line.
  private func speak(_ text: String, lang: String) -> String {
    let cut = synth.isSpeaking
    synth.stopSpeaking(at: .immediate)
    let prefix = String(lang.prefix(2))
    let exact = AVSpeechSynthesisVoice(language: lang)
    let voice = exact ?? AVSpeechSynthesisVoice(language: prefix)
    let installed = AVSpeechSynthesisVoice.speechVoices().filter {
      $0.language.hasPrefix(prefix)
    }.count
    let utterance = AVSpeechUtterance(string: text)
    utterance.voice = voice
    lastUtterance = utterance
    synth.speak(utterance)
    let missing = exact == nil ? " (no \(lang) voice)" : ""
    let picked: String
    if let voice = voice {
      picked = "voice \(voice.language) '\(voice.name)'\(missing)"
    } else {
      picked = "no \(prefix) voice: the Apple TV's default"
    }
    let session = AVAudioSession.sharedInstance()
    let previous = cut ? ", cut the previous reply" : ""
    return "speaking with \(picked), \(installed) \(prefix) voice(s) installed, "
      + "audio session \(session.category.rawValue)\(previous)"
  }

  private func report(_ event: String) {
    DispatchQueue.main.async { self.channel?.invokeMethod("speech", arguments: event) }
  }

  func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
    startedAt = Date()
    report("started")
  }

  func speechSynthesizer(
    _ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance
  ) {
    report("finished after \(seconds()) s")
    if utterance === newsUtterance {
      newsUtterance = nil
      report("finished news \(newsId)")
    }
  }

  func speechSynthesizer(
    _ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance
  ) {
    report("cancelled after \(seconds()) s")
    if utterance === newsUtterance {
      newsUtterance = nil
      report("cancelled news \(newsId)")
    }
  }

  private func seconds() -> String {
    guard let at = startedAt else { return "?" }
    return String(format: "%.1f", Date().timeIntervalSince(at))
  }
}

/// V-Musik's song on the lock screen, Control Center, AirPods, a car's buttons
/// and Apple TV's Now Playing (`vespertv/now_playing`, Dart `AppleNowPlaying`,
/// 2026-12-06: V-Musik from a V-Musik server "in their car or at the gym"):
/// Dart sends the song, playing / paused, the length and the position; the
/// remote commands go back to Dart, which plays, pauses, skips and seeks.
/// Only V-Musik writes Now Playing. The same class is in
/// ios/Runner/AppDelegate.swift and tvos/Runner/AppDelegate.swift.
final class VesperNowPlaying: NSObject {
  private static var shared: VesperNowPlaying?

  static func register(_ registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "VesperNowPlaying") else { return }
    shared = VesperNowPlaying(messenger: registrar.messenger())
  }

  private let channel: FlutterMethodChannel
  private var targets: [(MPRemoteCommand, Any)] = []
  private var artworkUrl: String?
  private var artwork: MPMediaItemArtwork?
  private var artworkTask: URLSessionDataTask?

  /// Paused by a call (or Siri, an alarm): played again when it ends, if iOS
  /// says it may.
  private var pausedByInterruption = false

  private init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "vespertv/now_playing", binaryMessenger: messenger)
    super.init()
    let center = NotificationCenter.default
    center.addObserver(
      self, selector: #selector(interrupted(_:)),
      name: AVAudioSession.interruptionNotification, object: nil)
    center.addObserver(
      self, selector: #selector(routeChanged(_:)),
      name: AVAudioSession.routeChangeNotification, object: nil)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      switch call.method {
      case "update":
        self.update(call.arguments as? [String: Any] ?? [:])
        result(nil)
      case "clear":
        self.clear()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func listen() {
    guard targets.isEmpty else { return }
    let center = MPRemoteCommandCenter.shared()
    func send(_ command: MPRemoteCommand, _ name: String) {
      command.isEnabled = true
      let target = command.addTarget { [weak self] _ in
        self?.channel.invokeMethod("command", arguments: name)
        return .success
      }
      targets.append((command, target))
    }
    send(center.playCommand, "play")
    send(center.pauseCommand, "pause")
    #if os(iOS)
      // Not on Apple TV: the Siri Remote's Play/Pause also reaches the app as
      // a key press there, and two toggles would cancel out (play and pause
      // do nothing twice).
      send(center.togglePlayPauseCommand, "toggle")
    #endif
    send(center.nextTrackCommand, "next")
    send(center.previousTrackCommand, "previous")
    let position = center.changePlaybackPositionCommand
    position.isEnabled = true
    let target = position.addTarget { [weak self] event in
      guard let event = event as? MPChangePlaybackPositionCommandEvent else {
        return .commandFailed
      }
      self?.channel.invokeMethod("seek", arguments: event.positionTime)
      return .success
    }
    targets.append((position, target))
  }

  private func stopListening() {
    for (command, target) in targets {
      command.removeTarget(target)
      command.isEnabled = false
    }
    targets.removeAll()
  }

  private func update(_ song: [String: Any]) {
    listen()
    var info: [String: Any] = [
      MPMediaItemPropertyTitle: song["title"] as? String ?? "",
      MPNowPlayingInfoPropertyElapsedPlaybackTime: song["position"] as? Double ?? 0,
      MPNowPlayingInfoPropertyPlaybackRate: (song["playing"] as? Bool ?? false) ? 1.0 : 0.0,
      MPNowPlayingInfoPropertyMediaType: MPNowPlayingInfoMediaType.audio.rawValue,
    ]
    if let artist = song["artist"] as? String, !artist.isEmpty {
      info[MPMediaItemPropertyArtist] = artist
    }
    if let album = song["album"] as? String, !album.isEmpty {
      info[MPMediaItemPropertyAlbumTitle] = album
    }
    if let duration = song["duration"] as? Double, duration > 0 {
      info[MPMediaItemPropertyPlaybackDuration] = duration
    }
    let url = song["art"] as? String
    if let artwork = artwork, url == artworkUrl {
      info[MPMediaItemPropertyArtwork] = artwork
    }
    MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    if let url = url, url != artworkUrl {
      loadArtwork(url)
    } else if url == nil {
      artworkUrl = nil
      artwork = nil
    }
  }

  /// The cover, downloaded once per song and added when it arrives.
  private func loadArtwork(_ url: String) {
    artworkTask?.cancel()
    artworkUrl = url
    artwork = nil
    guard let link = URL(string: url) else { return }
    let task = URLSession.shared.dataTask(with: link) { [weak self] data, _, _ in
      guard let data = data, let image = UIImage(data: data) else { return }
      DispatchQueue.main.async {
        guard let self = self, self.artworkUrl == url else { return }
        let artwork = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
        self.artwork = artwork
        if var info = MPNowPlayingInfoCenter.default().nowPlayingInfo {
          info[MPMediaItemPropertyArtwork] = artwork
          MPNowPlayingInfoCenter.default().nowPlayingInfo = info
        }
      }
    }
    artworkTask = task
    task.resume()
  }

  /// A call or Siri takes the sound: V-Musik pauses, and plays again after
  /// when iOS says it should (mpv's own output ignores interruptions). Only
  /// while V-Musik is on the lock screen (its commands are on).
  @objc private func interrupted(_ note: Notification) {
    guard !targets.isEmpty,
      let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
      let kind = AVAudioSession.InterruptionType(rawValue: raw)
    else { return }
    DispatchQueue.main.async {
      switch kind {
      case .began:
        self.pausedByInterruption = true
        self.channel.invokeMethod("command", arguments: "pause")
      case .ended:
        let options = (note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt)
          .map { AVAudioSession.InterruptionOptions(rawValue: $0) } ?? []
        if self.pausedByInterruption && options.contains(.shouldResume) {
          self.channel.invokeMethod("command", arguments: "play")
        }
        self.pausedByInterruption = false
      @unknown default:
        break
      }
    }
  }

  /// Headphones taken out, AirPods off, the car disconnected: the music
  /// pauses instead of carrying on out loud (as the Music app does).
  @objc private func routeChanged(_ note: Notification) {
    guard !targets.isEmpty,
      let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
      AVAudioSession.RouteChangeReason(rawValue: raw) == .oldDeviceUnavailable
    else { return }
    DispatchQueue.main.async {
      self.channel.invokeMethod("command", arguments: "pause")
    }
  }

  private func clear() {
    artworkTask?.cancel()
    artworkTask = nil
    artworkUrl = nil
    artwork = nil
    MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    stopListening()
  }
}

/// The VesperTV subscription (App Store builds, lib/services/app_purchase.dart,
/// channel `vespertv/purchase`, dev-notes/apple-purchase.md): StoreKit 2 on the
/// device, no server. `entitlement` = what this Apple Account owns now
/// (Transaction.currentEntitlements, verified only), `products` = price,
/// period and the free trial this account can still have, `buy`, `restore`
/// (AppStore.sync), `manage` (Apple's sheet; iPhone / iPad only). Transaction
/// updates (renewals, refunds, a purchase on another device) are finished
/// and told to Dart as `changed`.
final class VesperPurchase {
  static var channel: FlutterMethodChannel?
  static var updates: Task<Void, Never>?

  static func register(_ registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "VesperPurchase") else { return }
    let channel = FlutterMethodChannel(
      name: "vespertv/purchase", binaryMessenger: registrar.messenger())
    VesperPurchase.channel = channel
    listen()
    channel.setMethodCallHandler { call, result in
      Task {
        let answer: Any?
        switch call.method {
        case "entitlement":
          answer = await entitlement((call.arguments as? [String]) ?? [])
        case "canPay":
          answer = AppStore.canMakePayments
        case "environment":
          answer = await environment()
        case "products":
          answer = await products((call.arguments as? [String]) ?? [])
        case "buy":
          answer = await buy((call.arguments as? String) ?? "")
        case "restore":
          do {
            try await AppStore.sync()
            answer = "done"
          } catch StoreKitError.userCancelled {
            answer = "cancelled"
          } catch {
            NSLog("VesperPurchase: restore failed: \(error)")
            answer = "failed"
          }
        case "manage":
          answer = await manage()
        default:
          answer = FlutterMethodNotImplemented
        }
        await MainActor.run { result(answer) }
      }
    }
  }

  static func listen() {
    guard updates == nil else { return }
    updates = Task.detached {
      for await update in Transaction.updates {
        if case .verified(let transaction) = update {
          await transaction.finish()
        }
        await MainActor.run { VesperPurchase.channel?.invokeMethod("changed", arguments: nil) }
      }
    }
  }

  static func unitName(_ unit: Product.SubscriptionPeriod.Unit) -> String {
    switch unit {
    case .day: return "day"
    case .week: return "week"
    case .month: return "month"
    case .year: return "year"
    @unknown default: return "day"
    }
  }

  /// Only VesperTV's own products count ([ids]: yearly, lifetime), never an
  /// upgraded-away one. A subscription in its billing grace period stays on
  /// until the grace ends (renewalInfo.gracePeriodExpirationDate).
  static func entitlement(_ ids: [String]) async -> [String: Any] {
    var best: [String: Any] = ["active": false]
    for await result in Transaction.currentEntitlements {
      guard case .verified(let t) = result, t.revocationDate == nil, !t.isUpgraded,
        ids.isEmpty || ids.contains(t.productID)
      else { continue }
      if t.productType == .nonConsumable {
        return ["active": true, "product": t.productID, "lifetime": true]
      }
      guard t.productType == .autoRenewable else { continue }
      var sub: [String: Any] = [
        "active": true, "product": t.productID, "lifetime": false,
        "trial": t.offerType == .introductory,
      ]
      var end = t.expirationDate
      // The billing grace period only matters once the period has passed.
      if let e = end, e < Date(), let group = t.subscriptionGroupID,
        let statuses = try? await Product.SubscriptionInfo.status(for: group)
      {
        for status in statuses where status.state == .inGracePeriod {
          if case .verified(let renewal) = status.renewalInfo,
            let grace = renewal.gracePeriodExpirationDate, grace > (end ?? .distantPast)
          {
            end = grace
          }
        }
      }
      if let end {
        sub["expires"] = Int64(end.timeIntervalSince1970 * 1000)
      }
      best = sub
    }
    return best
  }

  /// StoreKit's environment, from the verified AppTransaction: "production",
  /// "sandbox" (TestFlight) or "xcode". When the AppTransaction gives no
  /// answer (tvOS 26 TestFlight 1320: Purchase "environment unknown" 60 ms
  /// after launch, the gate stayed shut for the owner), the receipt's file
  /// name says it: "sandboxReceipt" = TestFlight / sandbox, "receipt" = the
  /// App Store. Anything else = "unknown|<why>" (Dart logs the why and keeps
  /// the gate as it is).
  static func environment() async -> String? {
    var why = "AppTransaction needs iOS / tvOS 16"
    if #available(iOS 16.0, tvOS 16.0, *) {
      do {
        let shared = try await AppTransaction.shared
        if case .verified(let transaction) = shared {
          return transaction.environment.rawValue.lowercased()
        }
        why = "app transaction not verified"
      } catch {
        why = "app transaction failed: \(error)"
      }
    }
    NSLog("VesperPurchase: \(why)")
    switch Bundle.main.appStoreReceiptURL?.lastPathComponent {
    case "sandboxReceipt": return "sandbox"
    case "receipt": return "production"
    case let name?: return "unknown|\(why); receipt name \(name)"
    case nil: return "unknown|\(why); no receipt URL"
    }
  }

  static func products(_ ids: [String]) async -> [[String: Any]] {
    do {
      var out: [[String: Any]] = []
      for p in try await Product.products(for: ids) {
        var item: [String: Any] = [
          "id": p.id, "price": p.displayPrice, "name": p.displayName,
          "kind": p.type == .autoRenewable ? "subscription" : "lifetime",
        ]
        if let sub = p.subscription {
          item["periodUnit"] = unitName(sub.subscriptionPeriod.unit)
          item["periodValue"] = sub.subscriptionPeriod.value
          if let intro = sub.introductoryOffer, intro.paymentMode == .freeTrial,
            await sub.isEligibleForIntroOffer
          {
            item["trialUnit"] = unitName(intro.period.unit)
            item["trialValue"] = intro.period.value
          }
        }
        out.append(item)
      }
      return out
    } catch {
      NSLog("VesperPurchase: products failed: \(error)")
      return []
    }
  }

  static func buy(_ id: String) async -> String {
    do {
      guard let product = try await Product.products(for: [id]).first else { return "failed" }
      switch try await product.purchase() {
      case .success(let verification):
        guard case .verified(let transaction) = verification else { return "failed" }
        await transaction.finish()
        return "done"
      case .pending:
        return "pending"
      case .userCancelled:
        return "cancelled"
      @unknown default:
        return "failed"
      }
    } catch {
      NSLog("VesperPurchase: buy \(id) failed: \(error)")
      return "failed"
    }
  }

  /// tvOS has no manage sheet: Settings > Users and Accounts (Dart says so).
  static func manage() async -> Bool { false }

}
