import SwiftUI

struct EmergencyContactsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label {
                        Text("These numbers are stored locally on your device so you can access them even without an internet connection.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } icon: {
                        Image(systemName: "wifi.slash")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Official Italian Emergency Numbers") {
                    ForEach(EmergencyContactsData.officialItalianServices) { contact in
                        contactRow(contact)
                    }
                }

                Section {
                    ForEach(EmergencyContactsData.illustrativeStudentSupport) { contact in
                        contactRow(contact)
                    }
                } header: {
                    Text("Consular & Local Support")
                } footer: {
                    Text("Verify official university and consulate contact numbers on their institutional websites.")
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Emergency Contacts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func contactRow(_ contact: EmergencyContact) -> some View {
        HStack(alignment: .top, spacing: 12) {
            CategoryIconView(
                symbolName: contact.symbolName,
                color: contact.isOfficialItalianNumber ? .red : .orange,
                size: 38,
                cornerRadius: 10
            )

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(contact.name)
                        .font(.body.weight(.medium))
                    Spacer()
                    Text(contact.number)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(contact.isOfficialItalianNumber ? .red : .secondary)
                }

                Text(contact.description)
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                if contact.isOfficialItalianNumber,
                   let url = URL(string: "tel://\(contact.number.filter(\.isNumber))") {
                    Button {
                        openURL(url)
                    } label: {
                        Label("Call \(contact.number)", systemImage: "phone.fill")
                            .font(.footnote.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                    .padding(.top, 4)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    EmergencyContactsView()
}
