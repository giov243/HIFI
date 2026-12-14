import Foundation
import SwiftData

/// Personalizes a student's active procedures and initial deadlines from their StudentProfile
/// while always preserving previously completed steps across profile updates.
enum JourneyPersonalizer {
    /// Core procedures included in every international student's initial journey.
    static let coreProcedureIDs: Set<String> = [
        "tax-code",
        "university-enrollment",
        "transport-pass",
        "accommodation"
    ]

    /// Determines whether a catalog procedure should be included by default for the given profile.
    static func isRecommendedByDefault(_ procedure: Procedure, for profile: StudentProfile) -> Bool {
        guard procedure.isActionableProcedure else { return false }

        if coreProcedureIDs.contains(procedure.id) {
            return true
        }

        switch procedure.applicability {
        case .allStudents:
            return false // Core ones are above; extra all-student procedures remain optional via "Add to my journey"
        case .nonEUOnly:
            return profile.passportOrigin == .outsideEUEEASwitzerland
        case .euOnly:
            return false
        case .degreeSeekingOnly:
            return profile.studentType == .degreeSeeking
        case .optional:
            return false
        }
    }

    /// Ensures every actionable catalog procedure has a UserProgress record and updates
    /// default journey inclusion when the student completes onboarding or edits their profile.
    @MainActor
    static func synchronizeJourney(
        for profile: StudentProfile,
        catalog: [Procedure] = GuideCatalog.allItems,
        existingProgress: [UserProgress],
        existingDeadlines: [Deadline],
        context: ModelContext,
        referenceDate: Date = .now
    ) {
        var progressMap = Dictionary(uniqueKeysWithValues: existingProgress.map { ($0.procedureID, $0) })

        for procedure in catalog where procedure.isActionableProcedure {
            let recommended = isRecommendedByDefault(procedure, for: profile)

            if let record = progressMap[procedure.id] {
                // Preserve user's completed steps and manual additions; automatically activate
                // newly required procedures (e.g., switching to Non-EU adds Residence Permit).
                if recommended && !record.isMarkedNotApplicable {
                    record.isInJourney = true
                } else if procedure.applicability == .nonEUOnly &&
                            profile.passportOrigin == .euEEASwitzerland &&
                            record.completedStepIDs.isEmpty &&
                            !record.fulfilledExternally {
                    // Remove unstarted non-EU-only procedures if user changes passport to EU.
                    record.isInJourney = false
                } else if procedure.applicability == .degreeSeekingOnly &&
                            profile.studentType == .exchange &&
                            record.completedStepIDs.isEmpty &&
                            !record.fulfilledExternally {
                    record.isInJourney = false
                }
            } else {
                let newRecord = UserProgress(
                    procedureID: procedure.id,
                    completedStepIDs: [],
                    isInJourney: recommended
                )
                context.insert(newRecord)
                progressMap[procedure.id] = newRecord
            }
        }

        // Seed initial upcoming deadlines for active procedures that specify default due dates,
        // without duplicating existing deadlines.
        let existingDeadlineIDs = Set(existingDeadlines.map(\.id))
        let calendar = Calendar.current

        for procedure in catalog where procedure.isActionableProcedure {
            guard let record = progressMap[procedure.id],
                  record.isInJourney,
                  let offsetDays = procedure.defaultDueOffsetDays else {
                continue
            }

            let deadlineID = "auto-deadline-\(procedure.id)"
            if !existingDeadlineIDs.contains(deadlineID) {
                let dueDate = calendar.date(byAdding: .day, value: offsetDays, to: referenceDate) ?? referenceDate
                let priority: DeadlinePriority = offsetDays <= 3 ? .high : .medium
                let deadline = Deadline(
                    id: deadlineID,
                    title: defaultDeadlineTitle(for: procedure),
                    associatedProcedureID: procedure.id,
                    dueDate: dueDate,
                    priority: priority,
                    isCompleted: record.status(for: procedure) == .completed,
                    notificationEnabled: profile.notificationsEnabled,
                    symbolName: procedure.iconName,
                    isUserCreated: false
                )
                context.insert(deadline)
            }
        }

        // Sync existing auto-deadlines for procedures removed from journey or completed
        // (never touch Wallet document renewal reminders, which have their own lifecycle)
        for deadline in existingDeadlines where deadline.associatedDocumentID == nil {
            guard let procedureID = deadline.associatedProcedureID,
                  let procedure = catalog.first(where: { $0.id == procedureID }),
                  let record = progressMap[procedureID] else {
                continue
            }

            let status = record.status(for: procedure)
            if status == .completed || status == .notApplicable {
                deadline.isCompleted = true
            }
        }

        try? context.save()
    }

    /// Updates deadlines tied to a procedure when its completion state changes.
    @MainActor
    static func syncDeadlines(
        for procedure: Procedure,
        record: UserProgress,
        allDeadlines: [Deadline],
        context: ModelContext
    ) {
        let status = record.status(for: procedure)
        let shouldMarkComplete = (status == .completed || status == .notApplicable)

        var updatedDeadlines: [Deadline] = []
        for deadline in allDeadlines where deadline.associatedProcedureID == procedure.id && deadline.associatedDocumentID == nil {
            if shouldMarkComplete {
                deadline.isCompleted = true
                NotificationService.shared.cancelNotifications(forDeadlineID: deadline.id)
            } else if !deadline.isUserCreated {
                // Re-open auto-generated deadline if user undoes completion.
                deadline.isCompleted = false
                updatedDeadlines.append(deadline)
            }
        }
        try? context.save()

        if !updatedDeadlines.isEmpty {
            Task {
                await NotificationService.shared.syncAllDeadlines(updatedDeadlines)
            }
        }
    }

    private static func defaultDeadlineTitle(for procedure: Procedure) -> String {
        switch procedure.id {
        case "residence-permit":
            return "Residence permit appointment"
        case "scholarship-application":
            return "Scholarship application"
        case "transport-pass":
            return "Transport pass registration"
        case "university-enrollment":
            return "University enrollment deadline"
        case "tax-code":
            return "Tax code application"
        default:
            return procedure.title
        }
    }
}
