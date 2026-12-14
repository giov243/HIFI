import SwiftUI

/// Centralized color and spacing tokens adapting to Light Mode and Dark Mode.
enum Theme {
    // MARK: - Brand Palette (Asset Catalog)
    static let brandNavy = Color("BrandNavy")             // #20345E
    static let brandLavender = Color("BrandLavender")     // #777FC9 (adaptive in dark mode)
    static let actionBlue = Color("ActionBlue")           // #3B87F1
    static let appBackground = Color("AppBackground")     // #E7E8EC (adaptive in dark mode)
    static let appSurface = Color("AppSurface")           // #FFFFFF (adaptive in dark mode)

    // MARK: - Fixed Brand Surfaces (for Onboarding)
    static let onboardingLightTop = Color(red: 0.906, green: 0.910, blue: 0.925) // #E7E8EC
    static let onboardingLavender = Color(red: 0.467, green: 0.498, blue: 0.788) // #777FC9
    static let onboardingCardSurface = Color(red: 0.933, green: 0.937, blue: 0.953)

    // MARK: - Semantic Layout Constants
    static let cardCornerRadius: CGFloat = 18
    static let compactCornerRadius: CGFloat = 12
    static let horizontalPadding: CGFloat = 20
    static let sectionSpacing: CGFloat = 22
}
