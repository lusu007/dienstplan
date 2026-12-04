import Flutter
import UIKit
import XCTest

@testable import Runner

class RunnerTests: XCTestCase {

  func testExample() {
    // If you add code to the Runner application, consider adding tests here.
    // See https://developer.apple.com/documentation/xctest for more information about using XCTest.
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
