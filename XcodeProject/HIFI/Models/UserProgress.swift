import Foundation
import SwiftData

enum ProcedureStatus: String, CaseIterable, Codable, Identifiable {
    case notStarted = "not_started"
    case inProgress = "in_progress"
    case waitingForApproval = "waiting_for_approval"
    case completed = "completed"
    case notApplicable = "not_applicable"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .notStarted: return "Not started"
        case .inProgress: return "In progress"
        case .waitingForApproval: return "Waiting for approval"
        case .completed: return "Completed"
        case .notApplicable: return "Not applicable"
        }
    }
}

/// Persisted user progress for a single procedure, cleanly decoupled from static catalog content.
@Model
final class UserProgress {
    @Attribute(.unique) var procedureID: String
    var completedStepIDs: [String]
    var isInJourney: Bool
    var isWaitingForApproval: Bool
    var isMarkedNotApplicable: Bool
    var fulfilledExternally: Bool
    var updatedAt: Date

    init(
        procedureID: String,
        completedStepIDs: [String] = [],
        isInJourney: Bool = false,
        isWaitingForApproval: Bool = false,
        isMarkedNotApplicable: Bool = false,
        fulfilledExternally: Bool = false
    ) {
        self.procedureID = procedureID
        self.completedStepIDs = completedStepIDs
        self.isInJourney = isInJourney
        self.isWaitingForApproval = isWaitingForApproval
        self.isMarkedNotApplicable = isMarkedNotApplicable
        self.fulfilledExternally = fulfilledExternally
        self.updatedAt = .now
    }

    func isStepCompleted(_ stepID: String) -> Bool {
        completedStepIDs.contains(stepID)
    }

    func toggleStep(_ stepID: String, totalSteps: Int) {
        if let index = completedStepIDs.firstIndex(of: stepID) {
            completedStepIDs.remove(at: index)
        } else {
            completedStepIDs.append(stepID)
        }

        // Completing every step clears any "waiting for approval" state automatically.
        if completedStepIDs.count >= totalSteps && totalSteps > 0 {
            isWaitingForApproval = false
        }
        updatedAt = .now
    }

    func status(for procedure: Procedure) -> ProcedureStatus {
        if isMarkedNotApplicable {
            return .notApplicable
        }
        if fulfilledExternally {
            return .completed
        }

        let validStepIDs = Set(procedure.steps.map(\.id))
        let completedCount = completedStepIDs.filter { validStepIDs.contains($0) }.count

        if !procedure.steps.isEmpty && completedCount >= procedure.steps.count {
            return .completed
        }
        if isWaitingForApproval {
            return .waitingForApproval
        }
        if completedCount > 0 {
            return .inProgress
        }
        return .notStarted
    }
}
