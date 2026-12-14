import SwiftUI

/// Restrained Apple Wallet-inspired personal document card.
struct DocumentCardView: View {
    let document: Document

    private var categoryColor: Color {
        switch document.category {
        case .personal: return .blue
        case .university: return .purple
        case .transportation: return .green
        case .certificatesAndReceipts: return .orange
        }
    }

    private var effectiveStatus: DocumentStatus {
        DocumentReminderSync.recommendedStatus(
            currentStatus: document.status,
            expirationDate: document.expirationDate
        )
    }

    private var statusColor: Color {
        switch effectiveStatus {
        case .active: return .green
        case .pending: return .orange
        case .expiringSoon: return .orange
        case .expired: return .red
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                CategoryIconView(
                    symbolName: document.category.iconName,
                    color: categoryColor,
                    size: 40,
                    cornerRadius: 11
                )

                VStack(alignment: .leading, spacing: 3) {
                    Text(document.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .lineLimit(2)

                    Text(document.category.title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                Text(effectiveStatus.label)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(statusColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor.opacity(0.14))
                    .clipShape(Capsule())
            }

            Divider()

            HStack(spacing: 14) {
                if let issueDate = document.issueDate {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Issued")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text(DateFormatters.shortDate.string(from: issueDate))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.primary)
                    }
                }

                if let expirationDate = document.expirationDate {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Expires")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text(DateFormatters.shortDate.string(from: expirationDate))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(effectiveStatus == .expired ? .red : (effectiveStatus == .expiringSoon ? .orange : .primary))
                    }
                } else {
                    Text("No expiration date")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                HStack(spacing: 8) {
                    if document.attachmentRelativePath != nil {
                        Image(systemName: "paperclip")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.brandLavender)
                            .accessibilityLabel("Has local attachment")
                    }

                    if document.renewalReminderEnabled && document.expirationDate != nil {
                        Image(systemName: "bell.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.actionBlue)
                            .accessibilityLabel("Renewal reminder enabled")
                    }

                    if document.isDemonstrationData {
                        Text("Demo")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.secondary.opacity(0.12))
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(16)
        .background(Theme.appSurface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius, style: .continuous))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(categoryColor)
                .frame(width: 4)
                .padding(.vertical, 14)
        }
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
        .accessibilityElement(children: .combine)
    }
}
