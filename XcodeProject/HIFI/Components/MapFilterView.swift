import SwiftUI

/// Horizontally scrollable category filter strip for Naples Map & Places List.
struct MapFilterView: View {
    @Binding var selectedCategory: PlaceCategory

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(PlaceCategory.allCases) { category in
                    let isSelected = selectedCategory == category

                    Button {
                        withAnimation(.snappy(duration: 0.25)) {
                            selectedCategory = category
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: category.iconName)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(isSelected ? .white : category.color)

                            Text(category.title)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(isSelected ? .white : .primary)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            isSelected
                            ? AnyShapeStyle(category.color)
                            : AnyShapeStyle(.regularMaterial)
                        )
                        .clipShape(Capsule())
                        .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                    .accessibilityLabel("\(category.title) filter")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
        }
    }
}
