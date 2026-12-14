import SwiftUI

/// Reusable procedure row displaying category icon, title, step progress, circular indicator, and chevron.
struct ProcedureRowView: View {
    let procedure: Procedure
    let progressSummary: ProcedureProgressSummary
    var showChevron: Bool = true

    var body: some View {
        HStack(spacing: 14) {
            CategoryIconView(
                symbolName: procedure.iconName,
                color: procedure.category.accentColor
            )

            VStack(alignment: .leading, spacing: 3) {
                Text(procedure.title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Text(progressSummary.stepCountSubtitle)
                    .font(.footnote)
                    .foregroundStyle(progressSummary.status == .waitingForApproval ? .orange : .secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            CircularProgressView(
                progress: progressSummary.fraction,
                percentage: progressSummary.percentage,
                status: progressSummary.status,
                accentColor: procedure.category.accentColor
            )

            if showChevron {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
