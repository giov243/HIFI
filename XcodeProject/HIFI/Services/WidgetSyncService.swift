import Foundation
import WidgetKit

/// Builds and publishes privacy-safe WidgetSnapshot updates from live SwiftData state.
enum WidgetSyncService {
    /// Pure snapshot builder — redacts personal document titles for Lock Screen widgets
    /// and selects the highest-priority next recommended checklist step.
    static func buildSnapshot(
        procedures: [Procedure] = GuideCatalog.actionableProcedures,
        progressRecords: [UserProgress],
        deadlines: [Deadline],
        referenceDate: Date = .now
    ) -> WidgetSnapshot {
        let progressByID = Dictionary(uniqueKeysWithValues: progressRecords.map { ($0.procedureID, $0) })
        let overall = ProgressCalculator.overallProgress(
            procedures: procedures,
            progressByProcedureID: progressByID
        )

        // Find next chronological active deadline
        let nextDeadline = deadlines
            .filter { !$0.isCompleted }
            .sorted { $0.dueDate < $1.dueDate }
            .first

        let homeDeadlineTitle = nextDeadline?.title
        let lockScreenSafeTitle: String?
        if let nextDeadline {
            if nextDeadline.associatedDocumentID != nil {
                // Never expose personal document names on the Lock Screen
                lockScreenSafeTitle = "Document renewal reminder"
            } else {
                lockScreenSafeTitle = "Student deadline"
            }
        } else {
            lockScreenSafeTitle = nil
        }

        // Find next recommended action: prioritize in-progress procedures first, then not-started
        let activeProcedures = procedures.filter { proc in
            guard proc.isActionableProcedure,
                  let rec = progressByID[proc.id],
                  rec.isInJourney,
                  !rec.isMarkedNotApplicable else {
                return false
            }
            let status = rec.status(for: proc)
            return status == .inProgress || status == .notStarted
        }.sorted { lhs, rhs in
            let lStatus = progressByID[lhs.id]?.status(for: lhs) ?? .notStarted
            let rStatus = progressByID[rhs.id]?.status(for: rhs) ?? .notStarted
            if lStatus != rStatus {
                return lStatus == .inProgress
            }
            return false
        }

        var nextAction: String?
        if let firstProc = activeProcedures.first,
           let record = progressByID[firstProc.id],
           let nextStep = firstProc.steps
            .sorted(by: { $0.order < $1.order })
            .first(where: { !record.isStepCompleted($0.id) }) {
            nextAction = "\(firstProc.title): \(nextStep.title)"
        }

        return WidgetSnapshot(
            overallPercentage: overall.percentage,
            completedSteps: overall.completedSteps,
            totalSteps: overall.totalSteps,
            nextDeadlineTitle: homeDeadlineTitle,
            nextDeadlineLockScreenSafeTitle: lockScreenSafeTitle,
            nextDeadlineDueDate: nextDeadline?.dueDate,
            nextRecommendedAction: nextAction,
            updatedAt: referenceDate
        )
    }

    static func publish(
        procedures: [Procedure] = GuideCatalog.actionableProcedures,
        progressRecords: [UserProgress],
        deadlines: [Deadline]
    ) {
        let snapshot = buildSnapshot(
            procedures: procedures,
            progressRecords: progressRecords,
            deadlines: deadlines
        )
        WidgetSnapshotStore.save(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
