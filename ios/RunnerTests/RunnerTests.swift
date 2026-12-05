import Flutter
import UIKit
import XCTest

@testable import Runner

class RunnerTests: XCTestCase {

  @MainActor
  func testAppLaunchCreatesFlutterSceneAndRegistersPlugins() async throws {
    for _ in 0..<150 {
      let hasFlutterWindow = UIApplication.shared.connectedScenes
        .compactMap { $0 as? UIWindowScene }
        .flatMap { $0.windows }
        .contains { $0.rootViewController is FlutterViewController }
      if hasFlutterWindow { break }
      try await Task.sleep(nanoseconds: 100_000_000)
    }

    let scene = try XCTUnwrap(UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .first { $0.windows.contains { $0.rootViewController is FlutterViewController } })
    XCTAssertTrue(scene.delegate is FlutterSceneDelegate)
    let controller = try XCTUnwrap(scene.windows
      .compactMap { $0.rootViewController as? FlutterViewController }.first)
    XCTAssertEqual(controller.engine?.hasPlugin("SqflitePlugin"), true)
  }

  @available(iOS 16.0, *)
  func testVoiceDatesPreserveLocalCalendarDay() {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(secondsFromGMT: 7200)!
    let instant = ISO8601DateFormatter().date(from: "2026-09-14T22:30:00Z")!
    XCTAssertEqual(AskDienstplanIntent.calendarDate(instant, calendar: calendar), "2026-09-15")
  }

  @available(iOS 16.0, *)
  func testSpokenQuestionPresetsBindTheirDistinguishingParameters() {
    XCTAssertEqual(DienstplanQuestion.nextPartnerDuty.parameters()["subject"] as? String, "partner")
    XCTAssertEqual(DienstplanQuestion.previousShift.parameters()["direction"] as? String, "previous")
    XCTAssertEqual(DienstplanQuestion.weekend.parameters()["period"] as? String, "weekend")
    XCTAssertEqual(DienstplanQuestion.nextNightDuty.parameters(nightDutyTypeId: "NIGHT")["dutyTypeId"] as? String, "NIGHT")
    XCTAssertEqual(DienstplanQuestion.groupNextNight.parameters()["subject"] as? String, "group")
  }

}
