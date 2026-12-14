import SwiftUI

/// Native category-colored map annotation marker containing an SF Symbol.
struct PlaceAnnotationView: View {
    let place: Place
    let isSelected: Bool
    let isFavorite: Bool

    var body: some View {
        VStack(spacing: 2) {
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(place.category.color)
                    .frame(width: isSelected ? 42 : 34, height: isSelected ? 42 : 34)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: isSelected ? 3 : 2)
                    )
                    .shadow(color: Color.black.opacity(0.22), radius: isSelected ? 6 : 3, x: 0, y: 2)
                    .overlay {
                        Image(systemName: place.category.iconName)
                            .font(.system(size: isSelected ? 18 : 14, weight: .semibold))
                            .foregroundStyle(.white)
                    }

                if isFavorite {
                    Image(systemName: "star.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.yellow)
                        .padding(3)
                        .background(Circle().fill(Color.white))
                        .offset(x: 4, y: -4)
                }
            }

            Image(systemName: "arrowtriangle.down.fill")
                .font(.system(size: 9))
                .foregroundStyle(place.category.color)
                .offset(y: -3)
        }
        .scaleEffect(isSelected ? 1.08 : 1.0)
        .animation(.snappy(duration: 0.22), value: isSelected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(place.name), \(place.category.title)")
    }
}
