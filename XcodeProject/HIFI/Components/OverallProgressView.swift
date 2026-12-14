import SwiftUI

/// Compact overall progress summary matching the Home Sketch mockup.
struct OverallProgressView: View {
    let summary: OverallProgressSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Overall progress")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    Text("\(summary.percentage)%")
                        .font(.system(.title, design: .rounded).weight(.bold))
                        .foregroundStyle(.primary)
                        .contentTransition(.numericText())

                    Spacer()

                    Text("\(summary.completedSteps) of \(summary.totalSteps) steps")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .contentTransition(.numericText())
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(summary.percentage)%")
                        .font(.system(.title, design: .rounded).weight(.bold))
                        .foregroundStyle(.primary)
                        .contentTransition(.numericText())

                    Text("\(summary.completedSteps) of \(summary.totalSteps) steps")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .contentTransition(.numericText())
                }
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.secondary.opacity(0.18))
                        .frame(height: 8)

                    Capsule()
                        .fill(Theme.brandLavender)
                        .frame(
                            width: max(summary.fraction > 0 ? 10 : 0, proxy.size.width * min(1, max(0, summary.fraction))),
                            height: 8
                        )
                        .animation(.snappy(duration: 0.35), value: summary.fraction)
                }
            }
            .frame(height: 8)
        }
        .padding(16)
        .background(Theme.appSurface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous))
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Overall progress, \(summary.percentage) percent, \(summary.completedSteps) of \(summary.totalSteps) steps completed")
    }
}
