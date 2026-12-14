import Foundation

struct ProcedureProgressSummary: Equatable {
    let completedSteps: Int
    let totalSteps: Int
    let fraction: Double
    let percentage: Int
    let status: ProcedureStatus

    var stepCountSubtitle: String {
        switch status {
        case .completed:
            return "Completed"
        case .notApplicable:
            return "Not applicable"
        case .waitingForApproval:
            return "Waiting for approval · \(completedSteps) of \(totalSteps) steps"
        case .notStarted:
            return "Not started"
        case .inProgress:
            return "\(completedSteps) of \(totalSteps) steps"
        }
    }
}

struct OverallProgressSummary: Equatable {
    let completedSteps: Int
    let totalSteps: Int
    let fraction: Double
    let percentage: Int
    let activeProcedureCount: Int
    let completedProcedureCount: Int
}

/// Computes dynamic progress from the single source of truth (catalog + persisted UserProgress).
/// Never uses hardcoded percentages.
enum ProgressCalculator {
    static func procedureProgress(
        for procedure: Procedure,
        record: UserProgress?
    ) -> ProcedureProgressSummary {
        let total = procedure.steps.count
        guard total > 0 else {
            return ProcedureProgressSummary(
                completedSteps: 0,
                totalSteps: 0,
                fraction: 0,
                percentage: 0,
                status: .notStarted
            )
        }

        guard let record else {
            return ProcedureProgressSummary(
                completedSteps: 0,
                totalSteps: total,
                fraction: 0,
                percentage: 0,
                status: .notStarted
            )
        }

        let status = record.status(for: procedure)

        if status == .notApplicable {
            return ProcedureProgressSummary(
                completedSteps: 0,
                totalSteps: total,
                fraction: 0,
                percentage: 0,
                status: .notApplicable
            )
        }

        if record.fulfilledExternally {
            return ProcedureProgressSummary(
                completedSteps: total,
                totalSteps: total,
                fraction: 1.0,
                percentage: 100,
                status: .completed
            )
        }

        let validStepIDs = Set(procedure.steps.map(\.id))
        let completed = min(total, record.completedStepIDs.filter { validStepIDs.contains($0) }.count)
        let fraction = Double(completed) / Double(total)
        let percentage = Int((fraction * 100.0).rounded())

        return ProcedureProgressSummary(
            completedSteps: completed,
            totalSteps: total,
            fraction: fraction,
            percentage: percentage,
            status: status
        )
    }

    /// Calculates overall student progress strictly across active journey procedures
    /// that are actionable and not marked as "Not applicable".
    static func overallProgress(
        procedures: [Procedure],
        progressByProcedureID: [String: UserProgress]
    ) -> OverallProgressSummary {
        var totalSteps = 0
        var completedSteps = 0
        var activeCount = 0
        var completedProcedureCount = 0

        for procedure in procedures where procedure.isActionableProcedure {
            guard let record = progressByProcedureID[procedure.id],
                  record.isInJourney,
                  !record.isMarkedNotApplicable else {
                continue
            }

            let summary = procedureProgress(for: procedure, record: record)
            activeCount += 1
            totalSteps += summary.totalSteps
            completedSteps += summary.completedSteps
            if summary.status == .completed {
                completedProcedureCount += 1
            }
        }

        let fraction = totalSteps > 0 ? Double(completedSteps) / Double(totalSteps) : 0.0
        let percentage = Int((fraction * 100.0).rounded())

        return OverallProgressSummary(
            completedSteps: completedSteps,
            totalSteps: totalSteps,
            fraction: fraction,
            percentage: percentage,
            activeProcedureCount: activeCount,
            completedProcedureCount: completedProcedureCount
        )
    }
}
