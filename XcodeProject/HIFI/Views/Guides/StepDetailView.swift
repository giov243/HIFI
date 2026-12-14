import SwiftUI

/// Native sheet displaying detailed step instructions, required documents, cost, duration,
/// official links, and location navigation.
struct StepDetailView: View {
    let procedure: Procedure
    let step: ProcedureStep
    let isCompleted: Bool
    let onToggleCompletion: () -> Void
    let onShowOnMap: (String) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Step \(step.order) of \(procedure.steps.count)")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(procedure.category.accentColor)
                                .textCase(.uppercase)

                            Spacer()

                            if isCompleted {
                                Label("Completed", systemImage: "checkmark.circle.fill")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.green)
                            }
                        }

                        Text(step.title)
                            .font(.title3.weight(.bold))

                        Text(step.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                if step.estimatedDuration != nil || step.cost != nil || step.deadlineHint != nil {
                    Section("Key Details") {
                        if let duration = step.estimatedDuration {
                            LabeledContent("Estimated time", value: duration)
                        }
                        if let cost = step.cost {
                            LabeledContent("Estimated cost", value: cost)
                        }
                        if let deadlineHint = step.deadlineHint {
                            LabeledContent("Timing") {
                                Text(deadlineHint)
                                    .foregroundStyle(.orange)
                            }
                        }
                    }
                }

                if !step.instructions.isEmpty {
                    Section("How to Complete This Step") {
                        ForEach(Array(step.instructions.enumerated()), id: \.offset) { index, instruction in
                            HStack(alignment: .top, spacing: 10) {
                                Text("\(index + 1).")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(procedure.category.accentColor)
                                    .frame(width: 20, alignment: .leading)
                                Text(instruction)
                                    .font(.subheadline)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }

                if !step.requiredDocuments.isEmpty {
                    Section("Required Documents") {
                        ForEach(step.requiredDocuments, id: \.self) { doc in
                            Label(doc, systemImage: "doc.text")
                                .font(.subheadline)
                        }
                    }
                }

                if step.locationHint != nil || step.officialWebsiteURL != nil {
                    Section("Helpful Links & Location") {
                        if let locationHint = step.locationHint {
                            if let placeID = step.placeID {
                                Button {
                                    onShowOnMap(placeID)
                                } label: {
                                    HStack {
                                        Label(locationHint, systemImage: "mappin.and.ellipse")
                                        Spacer()
                                        Text("Show on Map")
                                            .font(.footnote.weight(.semibold))
                                    }
                                }
                            } else {
                                Label(locationHint, systemImage: "mappin.and.ellipse")
                                    .foregroundStyle(.secondary)
                            }
                        }

                        if let url = step.officialWebsiteURL {
                            Link(destination: url) {
                                HStack {
                                    Label(step.officialWebsiteLabel ?? "Official website", systemImage: "safari")
                                    Spacer()
                                    Image(systemName: "arrow.up.right.square")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Step Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                VStack {
                    Button {
                        onToggleCompletion()
                        dismiss()
                    } label: {
                        Label(
                            isCompleted ? "Mark as Incomplete" : "Mark Step as Completed",
                            systemImage: isCompleted ? "arrow.uturn.backward.circle" : "checkmark.circle.fill"
                        )
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(isCompleted ? Color.secondary : Theme.actionBlue)
                    .clipShape(Capsule())
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                }
                .background(.bar)
            }
        }
    }
}
