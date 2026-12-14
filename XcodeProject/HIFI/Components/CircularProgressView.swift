import SwiftUI

/// Small circular progress indicator for procedure rows, displaying a completion checkmark
/// instead of a percentage when finished.
struct CircularProgressView: View {
    let progress: Double
    let percentage: Int
    let status: ProcedureStatus
    let accentColor: Color
    var size: CGFloat = 38
    var lineWidth: CGFloat = 3

    var body: some View {
        ZStack {
            switch status {
            case .completed:
                Circle()
                    .stroke(Color.green, lineWidth: lineWidth)
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.38, weight: .semibold))
                    .foregroundStyle(.green)

            case .notApplicable:
                Circle()
                    .stroke(Color.secondary.opacity(0.3), lineWidth: lineWidth)
                Image(systemName: "minus")
                    .font(.system(size: size * 0.34, weight: .semibold))
                    .foregroundStyle(.secondary)

            case .waitingForApproval:
                Circle()
                    .stroke(Color.secondary.opacity(0.2), lineWidth: lineWidth)
                Circle()
                    .trim(from: 0, to: max(0.08, min(1, progress)))
                    .stroke(Color.orange, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: "clock")
                    .font(.system(size: size * 0.34, weight: .semibold))
                    .foregroundStyle(.orange)

            case .notStarted, .inProgress:
                Circle()
                    .stroke(Color.secondary.opacity(0.22), lineWidth: lineWidth)
                Circle()
                    .trim(from: 0, to: max(0, min(1, progress)))
                    .stroke(accentColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(percentage)%")
                    .font(.system(size: size * 0.25, weight: .semibold, design: .rounded))
                    .foregroundStyle(percentage > 0 ? .primary : .secondary)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(width: size, height: size)
        .animation(.snappy(duration: 0.3), value: progress)
        .animation(.snappy(duration: 0.3), value: status)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        switch status {
        case .completed: return "Completed"
        case .waitingForApproval: return "Waiting for approval, \(percentage) percent"
        case .notApplicable: return "Not applicable"
        case .notStarted, .inProgress: return "\(percentage) percent complete"
        }
    }
}
