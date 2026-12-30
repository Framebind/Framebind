import XCTest

/// Measures one card list and one page change in several apps with XCTest's own metrics, on one
/// iPhone. Every part is a fresh start of the app. Before and during its measured time nothing asks
/// the app for its element tree: an app that is asked builds the tree and keeps it up to date from
/// then on. The first round, which is not measured, finds where `Open` is and warms every app up.
///
/// A finding is an activity `LAB key=value`; the numbers are XCTest's `measured [...]` lines.
/// Environment: `LAB_APPS` (letters, default all), `LAB_PLAN` (`full` or `look`).
final class FrameworksLab: XCTestCase {
  private struct App {
    let letter: Character
    let id: String
    let arguments: (Screen) -> [String]
  }

  private enum Screen: String { case feed, transition }

  private struct Part {
    let app: App
    let screen: Screen
  }

  private static let every = [
    App(letter: "G", id: "dev.framebind.gallery") {
      ["--lab", $0 == .feed ? "report=0,open=s2" : "report=0,open=s7"]
    },
    App(letter: "S", id: "dev.framebind.swiftuitwin") { ["--open", $0.rawValue] },
    App(letter: "F", id: "dev.framebind.fluttertwin") { ["--route=/\($0.rawValue)?footer=off"] },
    App(letter: "O", id: "dev.framebind.onetwin") { ["--open", $0.rawValue] },
    App(letter: "R", id: "dev.framebind.runetwin") { ["--open", $0.rawValue] },
  ]

  private static let environment = ProcessInfo.processInfo.environment
  private static let isLook = environment["LAB_PLAN"] == "look"
  private static let letters = environment["LAB_APPS"] ?? "GSFOR"

  private static func round(_ order: String) -> [Part] {
    [Screen.feed, .transition].flatMap { screen in
      order.filter { letters.contains($0) }.compactMap { letter in
        every.first { $0.letter == letter }.map { Part(app: $0, screen: screen) }
      }
    }
  }

  /// The second pass runs backwards and the third is mixed, so no app is always early.
  private static let parts: [Part] =
    isLook ? round("GSFOR") : round("GSFOR") + round("GSFOR").reversed() + round("FRGOS")

  /// Where the first card's `Open` is, by app.
  private static var openPoints: [Character: CGPoint] = [:]
  /// The warm-ups that did what they should; no other part is measured.
  private static var ready: Set<String> = []
  private static let started = Date()

  /// Test Lab ends a run after 45 minutes; what was not started by then is left out.
  private static let lastStart: TimeInterval = 39 * 60

  /// Two gestures and their rest: four of them and a tenth of a minute more is about Android's part.
  private static let step: TimeInterval = isLook ? 2 : 4
  private static let measured = isLook ? 1 : 5

  private let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")

  override func setUp() { continueAfterFailure = true }

  @MainActor func test00WarmUp() {
    let info = ProcessInfo.processInfo
    record("os", info.operatingSystemVersionString)
    record("low_power", info.isLowPowerModeEnabled)
    record("max_fps", UIScreen.main.maximumFramesPerSecond)
    record("reduce_motion", UIAccessibility.isReduceMotionEnabled)
    record("size", springboard.frame.size)
    // A lab phone may lie on its side. The Simulator's check starts that way on purpose.
    XCUIDevice.shared.orientation = .landscapeLeft
    Thread.sleep(forTimeInterval: 1)
    if !Self.isLook { XCUIDevice.shared.orientation = .portrait }
    Thread.sleep(forTimeInterval: 1)
    let parts = Self.round("GSFOR")
    for part in parts where part.screen == .feed { warmUp(part) }
    chooseBack(parts.filter { $0.screen == .transition && "GS".contains($0.app.letter) })
    for part in parts where part.screen == .transition { warmUp(part) }
  }

  /// Which way of sending a drag moves a native list as a finger does. Only in the `look` plan.
  @MainActor func test00Probe() {
    guard Self.isLook, let part = Self.round("S").first else { return }
    let size = screenSize
    let low = CGPoint(x: size.width / 2, y: size.height * 0.6)
    let high = CGPoint(x: size.width / 2, y: size.height * 0.4)
    for way in ["one move", "60 a second", "XCTest"] {
      let app = start(part)
      let begin = Date()
      switch way {
      case "one move": touch(low, high, 0.3)
      case "60 a second": touch(low, high, 0.3, rate: 60)
      default:
        let corner = springboard.coordinate(withNormalizedOffset: .zero)
        corner.withOffset(CGVector(dx: low.x, dy: low.y)).press(
          forDuration: 0.02, thenDragTo: corner.withOffset(CGVector(dx: high.x, dy: high.y)),
          withVelocity: XCUIGestureVelocity(580), thenHoldForDuration: 0)
      }
      record("probe_time \(way)", Date().timeIntervalSince(begin))
      Thread.sleep(forTimeInterval: 2)
      keepPicture("probe-\(way)")
      for card in 2...6 {
        let title = element(app, "label == 'Card \(card)'")
        if title.exists { record("probe \(way) card\(card)", title.frame.minY) }
      }
      app.terminate()
    }
  }

  @MainActor func test01() { run(1) }
  @MainActor func test02() { run(2) }
  @MainActor func test03() { run(3) }
  @MainActor func test04() { run(4) }
  @MainActor func test05() { run(5) }
  @MainActor func test06() { run(6) }
  @MainActor func test07() { run(7) }
  @MainActor func test08() { run(8) }
  @MainActor func test09() { run(9) }
  @MainActor func test10() { run(10) }
  @MainActor func test11() { run(11) }
  @MainActor func test12() { run(12) }
  @MainActor func test13() { run(13) }
  @MainActor func test14() { run(14) }
  @MainActor func test15() { run(15) }
  @MainActor func test16() { run(16) }
  @MainActor func test17() { run(17) }
  @MainActor func test18() { run(18) }
  @MainActor func test19() { run(19) }
  @MainActor func test20() { run(20) }
  @MainActor func test21() { run(21) }
  @MainActor func test22() { run(22) }
  @MainActor func test23() { run(23) }
  @MainActor func test24() { run(24) }
  @MainActor func test25() { run(25) }
  @MainActor func test26() { run(26) }
  @MainActor func test27() { run(27) }
  @MainActor func test28() { run(28) }
  @MainActor func test29() { run(29) }
  @MainActor func test30() { run(30) }

  // MARK: - One part

  /// Both screens unmeasured, with every gesture of the measured part, then the tree.
  @MainActor
  private func warmUp(_ part: Part) {
    let name = "warm-\(part.app.letter)-\(part.screen.rawValue)"
    let app = start(part)
    keepPicture(name)
    if Self.openPoints[part.app.letter] == nil {
      let open = element(app, "label == 'Open'")
      guard open.waitForExistence(timeout: 5) else {
        keepTree(app, name)
        record(name, "no Open")
        app.terminate()
        return
      }
      let frame = open.frame
      Self.openPoints[part.app.letter] = CGPoint(x: frame.midX, y: frame.midY)
      record("open_\(part.app.letter)", frame)
      keepTree(app, name)
    }
    for _ in 0..<(Self.isLook ? 1 : 3) { gestures(part, step: 2) }
    let works = check(app, part, name)
    if works { Self.ready.insert(name) }
    record(name, works ? "ok" : "WRONG SCREEN")
    app.terminate()
  }

  @MainActor
  private func run(_ number: Int) {
    guard number <= Self.parts.count else { return }
    let part = Self.parts[number - 1]
    let name = String(format: "%02d-%@-%@", number, String(part.app.letter), part.screen.rawValue)
    guard Self.ready.contains("warm-\(part.app.letter)-\(part.screen.rawValue)") else {
      return record(name, "left out: its warm-up did not work")
    }
    guard Date().timeIntervalSince(Self.started) < Self.lastStart else {
      return record(name, "left out: too late")
    }
    record("part", name)
    record("thermal", ProcessInfo.processInfo.thermalState.rawValue)
    for other in Self.every where other.letter != part.app.letter {
      let app = XCUIApplication(bundleIdentifier: other.id)
      if app.state != .notRunning { app.terminate() }
    }
    let app = start(part)
    keepPicture("\(name)-before")

    let options = XCTMeasureOptions()
    options.iterationCount = Self.measured
    var metrics: [XCTMetric] = [
      XCTClockMetric(), XCTCPUMetric(application: app), XCTMemoryMetric(application: app),
    ]
    if #available(iOS 26.0, *) { metrics.append(XCTHitchMetric(application: app)) }
    measure(metrics: metrics, options: options) { gestures(part, step: Self.step) }

    keepPicture("\(name)-after")
    record("result \(name)", check(app, part, name) ? "ok" : "WRONG SCREEN")
    app.terminate()
  }

  @MainActor
  private func start(_ part: Part) -> XCUIApplication {
    let app = XCUIApplication(bundleIdentifier: part.app.id)
    app.launchArguments = part.app.arguments(part.screen)
    app.launch()
    Thread.sleep(forTimeInterval: 3)
    return app
  }

  /// Two flings, there and back, or two page changes, each there and back: always `4 * step / 2`.
  @MainActor
  private func gestures(_ part: Part, step: TimeInterval) {
    let start = Date()
    func wait(until offset: TimeInterval) {
      Thread.sleep(until: start.addingTimeInterval(offset))
    }
    switch part.screen {
    case .feed:
      fling(up: true)
      wait(until: step)
      fling(up: false)
      wait(until: 2 * step)
    case .transition:
      for cycle in 0..<2 {
        let begin = Double(cycle) * step
        tapOpen(part.app)
        wait(until: begin + step / 2)
        swipeBack()
        wait(until: begin + step)
      }
    }
  }

  /// Asks the app for its tree, so only after the measured time.
  @MainActor
  private func check(_ app: XCUIApplication, _ part: Part, _ name: String) -> Bool {
    let frame = app.frame
    guard frame.width < frame.height else {
      record("landscape_\(name)", frame.size)
      return false
    }
    let first = element(app, "label == 'Card 1'")
    guard app.state == .runningForeground, first.waitForExistence(timeout: 5) else { return false }
    let before = first.frame.minY
    guard before > 0, before < 200 else {
      record("card1_\(name)", before)
      return false
    }
    switch part.screen {
    case .feed:
      fling(up: true)
      Thread.sleep(forTimeInterval: 2.5)
      keepPicture("\(name)-flung")
      let after = first.exists ? first.frame.minY : -10_000
      record("moved_\(name)", before - after)
      return after < before - 100
    case .transition:
      tapOpen(part.app)
      Thread.sleep(forTimeInterval: 1.5)
      keepPicture("\(name)-pushed")
      let text = element(app, "label BEGINSWITH 'The first paragraph'").exists
      swipeBack()
      Thread.sleep(forTimeInterval: 1.5)
      let back = first.exists && first.isHittable
      record("pushed_\(name)", "text=\(text) back=\(back)")
      return text && back
    }
  }

  // MARK: - The finger

  @MainActor
  private func fling(up: Bool) {
    let size = screenSize
    let low = CGPoint(x: size.width / 2, y: size.height * 0.6)
    let high = CGPoint(x: size.width / 2, y: size.height * 0.4)
    touch(up ? low : high, up ? high : low, 0.3)
  }

  @MainActor
  private func tapOpen(_ app: App) {
    guard let point = Self.openPoints[app.letter] else { return }
    touch(point, point, 0.06)
  }

  /// Ways to send the swipe from the left edge. The system's edge recognizer does not take every
  /// one; the first that goes back in the apps that use it is then used for all apps.
  private static let backWays = ["x1 hold", "x0 hold", "x0 60 a second", "XCTest"]
  private static var backWay = 0

  @MainActor
  private func chooseBack(_ parts: [Part]) {
    for way in Self.backWays.indices {
      Self.backWay = way
      let works = parts.allSatisfy { part in
        let app = start(part)
        tapOpen(part.app)
        Thread.sleep(forTimeInterval: 1.5)
        swipeBack()
        Thread.sleep(forTimeInterval: 1.5)
        keepPicture("back-\(way)-\(part.app.letter)")
        let first = element(app, "label == 'Card 1'")
        let back = first.exists && first.isHittable
        record("back \(Self.backWays[way]) \(part.app.letter)", back)
        app.terminate()
        return back
      }
      if works { return record("back_way", Self.backWays[way]) }
    }
    record("back_way", "none works")
  }

  @MainActor
  private func swipeBack() {
    let size = screenSize
    let y = size.height * 0.55
    let end = CGPoint(x: size.width * 0.75, y: y)
    switch Self.backWay {
    case 0: touch(CGPoint(x: 1, y: y), end, 0.25, hold: 0.05)
    case 1: touch(CGPoint(x: 0, y: y), end, 0.25, hold: 0.05)
    case 2: touch(CGPoint(x: 0, y: y), end, 0.25, hold: 0.05, rate: 60)
    default:
      let corner = springboard.coordinate(withNormalizedOffset: .zero)
      corner.withOffset(CGVector(dx: 1, dy: y)).press(
        forDuration: 0.05, thenDragTo: corner.withOffset(CGVector(dx: end.x, dy: y)),
        withVelocity: XCUIGestureVelocity(1200), thenHoldForDuration: 0)
    }
  }

  private static var size: CGSize?

  @MainActor
  private var screenSize: CGSize {
    if let size = Self.size { return size }
    let size = springboard.frame.size
    Self.size = size
    return size
  }

  @MainActor
  private func touch(
    _ from: CGPoint, _ to: CGPoint, _ duration: TimeInterval, hold: TimeInterval = 0,
    rate: Double = 0
  ) {
    var problem: NSString?
    if !SendTouch(from, to, hold, duration, rate, &problem) {
      record("touch_failed", problem ?? "")
      XCTFail("a touch was not sent")
    }
  }

  // MARK: - What is kept

  @MainActor
  private func element(_ app: XCUIApplication, _ test: String) -> XCUIElement {
    app.descendants(matching: .any).matching(NSPredicate(format: test)).firstMatch
  }

  @MainActor
  private func keepPicture(_ name: String) {
    keep(XCTAttachment(screenshot: XCUIScreen.main.screenshot()), name)
  }

  @MainActor
  private func keepTree(_ app: XCUIApplication, _ name: String) {
    keep(XCTAttachment(string: app.debugDescription), "\(name)-tree")
  }

  @MainActor
  private func keep(_ attachment: XCTAttachment, _ name: String) {
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }

  @MainActor
  private func record(_ key: String, _ value: Any) {
    XCTContext.runActivity(named: "LAB \(key)=\(value)") { _ in }
  }
}
