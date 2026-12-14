import SwiftUI

/// Renders the designer's original OnboardingBackground.pdf vector asset as crisp
/// thin lavender contour lines over the light gray upper onboarding background.
///
/// OnboardingBackground.pdf stores lavender-filled regions separated by transparent contour strokes;
/// compositing it with `.destinationOut` over a lavender fill reveals the exact original vector curves.
struct OnboardingBackgroundPatternView: View {
    var lineColor: Color = Theme.onboardingLavender

    var body: some View {
        ZStack {
            lineColor
            Image("OnboardingBackground")
                .resizable()
                .scaledToFill()
                .scaleEffect(1.18)
                .blendMode(.destinationOut)
        }
        .compositingGroup()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
