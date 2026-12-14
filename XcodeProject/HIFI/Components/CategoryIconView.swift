import SwiftUI

/// Category icon inside a lightly tinted rounded square.
struct CategoryIconView: View {
    let symbolName: String
    let color: Color
    var size: CGFloat = 40
    var cornerRadius: CGFloat = 11

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(color.opacity(0.14))
            Image(systemName: symbolName)
                .font(.system(size: size * 0.44, weight: .medium))
                .foregroundStyle(color)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
