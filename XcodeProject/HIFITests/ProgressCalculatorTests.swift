import XCTest
@testable import HIFI

final class ProgressCalculatorTests: XCTestCase {

    func testOverallProgressMatchesSevenOfThirteenSteps() {
        let procedures = GuideCatalog.actionableProcedures
        let taxCode = UserProgress(
            procedureID: "tax-code",
            completedStepIDs: ["tax-code-1", "tax-code-2", "tax-code-3"],
            isInJourney: true
        )
        let enrollment = UserProgress(
            procedureID: "university-enrollment",
            completedStepIDs: ["uni-enroll-1"],
            isInJourney: true
        )
        let transport = UserProgress(
            procedureID: "transport-pass",
            completedStepIDs: ["trans-1", "trans-2", "trans-3"],
            isInJourney: true
        )
        let accommodation = UserProgress(
            procedureID: "accommodation",
            completedStepIDs: [],
            isInJourney: true
        )
        // Optional procedure NOT in journey must not contribute to overall progress
        let bankOptional = UserProgress(
            procedureID: "bank-account",
            completedStepIDs: ["bank-1"],
            isInJourney: false
        )

        let map: [String: UserProgress] = [
            taxCode.procedureID: taxCode,
            enrollment.procedureID: enrollment,
            transport.procedureID: transport,
            accommodation.procedureID: accommodation,
            bankOptional.procedureID: bankOptional
        ]

        let overall = ProgressCalculator.overallProgress(
            procedures: procedures,
            progressByProcedureID: map
        )

        XCTAssertEqual(overall.completedSteps, 7)
        XCTAssertEqual(overall.totalSteps, 13)
        XCTAssertEqual(overall.percentage, 54)
        XCTAssertEqual(overall.activeProcedureCount, 4)
        XCTAssertEqual(overall.completedProcedureCount, 1)
    }

    func testWaitingForApprovalIsDistinctFromCompleted() {
        guard let procedure = GuideCatalog.item(withID: "tax-code") else {
            XCTFail("Expected tax-code procedure in catalog")
            return
        }

        let record = UserProgress(
            procedureID: procedure.id,
            completedStepIDs: ["tax-code-1", "tax-code-2", "tax-code-3"],
            isInJourney: true,
            isWaitingForApproval: true
        )

        let summary = ProgressCalculator.procedureProgress(for: procedure, record: record)
        XCTAssertEqual(summary.status, .waitingForApproval)
        XCTAssertEqual(summary.percentage, 75)

        // Completing the final step automatically clears waitingForApproval and marks completed
        record.toggleStep("tax-code-4", totalSteps: procedure.steps.count)
        let updatedSummary = ProgressCalculator.procedureProgress(for: procedure, record: record)
        XCTAssertEqual(updatedSummary.status, .completed)
        XCTAssertFalse(record.isWaitingForApproval)
    }

    func testNotApplicableExcludedFromOverallProgress() {
        let procedures = GuideCatalog.actionableProcedures
        let taxCode = UserProgress(
            procedureID: "tax-code",
            completedStepIDs: ["tax-code-1", "tax-code-2", "tax-code-3", "tax-code-4"],
            isInJourney: true
        )
        let notApplicable = UserProgress(
            procedureID: "accommodation",
            completedStepIDs: [],
            isInJourney: true,
            isMarkedNotApplicable: true
        )

        let overall = ProgressCalculator.overallProgress(
            procedures: procedures,
            progressByProcedureID: [
                taxCode.procedureID: taxCode,
                notApplicable.procedureID: notApplicable
            ]
        )

        XCTAssertEqual(overall.activeProcedureCount, 1)
        XCTAssertEqual(overall.totalSteps, 4)
        XCTAssertEqual(overall.completedSteps, 4)
        XCTAssertEqual(overall.percentage, 100)
    }
}
