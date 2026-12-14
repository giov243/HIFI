import SwiftUI

/// Upcoming deadline row using color sparingly (red for overdue, orange for urgent).
struct DeadlineRowView: View {
    let deadline: Deadline

    private var urgencyColor: Color {
        if deadline.isOverdue {
            return .red
        } else if deadline.isUrgent {
            return .orange
        } else {
            return Theme.brandLavender
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            CategoryIconView(
                symbolName: deadline.symbolName,
                color: urgencyColor,
                size: 36,
                cornerRadius: 10
            )

            VStack(alignment: .leading, spacing: 2) {
                Text(deadline.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .lineLimit(2)

                Text(DateFormatters.deadlineRelativeText(for: deadline.dueDate))
                    .font(.footnote)
                    .foregroundStyle(deadline.isOverdue ? .red : (deadline.isUrgent ? .orange : .secondary))
            }

            Spacer(minLength: 8)

            if deadline.isOverdue || deadline.isUrgent {
                Circle()
                    .fill(urgencyColor)
                    .frame(width: 8, height: 8)
                    .accessibilityLabel(deadline.isOverdue ? "Overdue" : "Urgent")
            }

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 11)
        .padding(.horizontal, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
