import SwiftUI

/// Smooth upward-arching curve separating the upper welcome canvas from the navy lower section.
struct WelcomeArchShape: Shape {
    var archHeight: CGFloat = 34

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: archHeight))
        path.addQuadCurve(
            to: CGPoint(x: rect.width, y: archHeight),
            control: CGPoint(x: rect.midX, y: -archHeight * 0.6)
        )
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()
        return path
    }
}

struct OnboardingWelcomeSection: View {
    let onSwipeUpTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var animateChevron = false

    var body: some View {
        GeometryReader { geometry in
            let topHeight = max(240, geometry.size.height * 0.40)

            ZStack(alignment: .top) {
                // Continuous navy foundation
                Theme.brandNavy

                // Upper light canvas with original vector curves from OnboardingBackground.pdf
                ZStack {
                    Theme.onboardingLightTop
                    OnboardingBackgroundPatternView()
                }
                .frame(width: geometry.size.width, height: topHeight + 36)
                .clipped()

                // Curved navy surface overlapping bottom edge of upper canvas
                WelcomeArchShape(archHeight: 34)
                    .fill(Theme.brandNavy)
                    .frame(width: geometry.size.width, height: geometry.size.height - topHeight + 34)
                    .offset(y: topHeight - 34)

                // Foreground content
                VStack(spacing: 0) {
                    // App logo inside upper curved region
                    Spacer()
                        .frame(height: max(geometry.safeAreaInsets.top + 36, topHeight * 0.34))

                    Image("AppLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 112, height: 112)
                        .shadow(color: Color.black.opacity(0.14), radius: 14, x: 0, y: 6)
                        .accessibilityLabel("\(AppIdentity.workingTitle) logo")

                    Spacer()
                        .frame(height: max(36, topHeight - (geometry.safeAreaInsets.top + 36 + 112) + 28))

                    // App title & introductory copy in navy section
                    VStack(alignment: .leading, spacing: 14) {
                        Text(AppIdentity.workingTitle)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.onboardingLavender)
                            .textCase(.uppercase)
                            .tracking(1.0)

                        Text(AppIdentity.tagline)
                            .font(.system(.largeTitle, design: .default).weight(.bold))
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: false, vertical: true)

                        Text(AppIdentity.welcomeDescription)
                            .font(.body)
                            .foregroundStyle(.white.opacity(0.84))
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 28)

                    Spacer(minLength: 24)

                    // Subtle animated upward chevron (tappable accessible alternative to swiping)
                    Button(action: onSwipeUpTap) {
                        VStack(spacing: 8) {
                            Image(systemName: "chevron.up")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.9))
                                .offset(y: (!reduceMotion && animateChevron) ? -6 : 0)

                            Text("Swipe up to get started")
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(.white.opacity(0.78))
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 24)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Get started")
                    .accessibilityHint("Moves to student personalization")
                    .padding(.bottom, max(28, geometry.safeAreaInsets.bottom + 14))
                }
                .frame(width: geometry.size.width, height: geometry.size.height)
            }
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
                animateChevron = true
            }
        }
    }
}
