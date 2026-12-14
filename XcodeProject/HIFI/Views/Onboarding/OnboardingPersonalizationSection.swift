import SwiftUI

struct OnboardingPersonalizationSection: View {
    @Binding var firstName: String
    @Binding var passportOrigin: PassportOrigin
    @Binding var university: NaplesUniversity
    @Binding var preferredLanguage: PreferredLanguage
    @Binding var studentType: StudentType
    @Binding var showValidationError: Bool

    let onBackToWelcome: () -> Void
    let onComplete: () -> Void

    @FocusState private var isNameFieldFocused: Bool

    private let languageColumns = [
        GridItem(.adaptive(minimum: 94), spacing: 10)
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Theme.brandNavy

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 25) {
                        // Subtle pull-down affordance (also accessible via VoiceOver)
                        HStack {
                            Spacer()
                            Button(action: onBackToWelcome) {
                                Capsule()
                                    .fill(Color.white.opacity(0.28))
                                    .frame(width: 38, height: 5)
                                    .padding(.vertical, 8)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Return to welcome screen")
                            Spacer()
                        }
                        .padding(.top, max(12, geometry.safeAreaInsets.top + 4))

                        // Heading & subtitle
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Let's get to know you.")
                                .font(.system(.title, design: .rounded, weight: .bold))
                                .foregroundStyle(.white)

                            Text("We'll personalize your journey based on your needs.")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.78))
                        }

                        // 1. First name
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Your first name")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white)

                            TextField(
                                "",
                                text: $firstName,
                                prompt: Text("e.g. Sofia").foregroundStyle(Color.secondary)
                            )
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .submitLabel(.done)
                            .focused($isNameFieldFocused)
                            .onChange(of: firstName) { _, newValue in
                                if !newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    showValidationError = false
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 13)
                            .background(Theme.onboardingCardSurface)
                            .foregroundStyle(Color.black)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(showValidationError ? Color.orange : Color.clear, lineWidth: 2)
                            )
                            .accessibilityLabel("First name")

                            if showValidationError {
                                Text("Please enter your preferred first name to personalize your home screen.")
                                    .font(.caption)
                                    .foregroundStyle(Color.orange)
                            }
                        }

                        // 2. Passport origin (two selectable cards)
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Where is your passport from?")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white)

                            HStack(spacing: 12) {
                                ForEach(PassportOrigin.allCases) { origin in
                                    passportCard(for: origin)
                                }
                            }
                        }

                        // 3. University picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Your university")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white)

                            Menu {
                                Picker("Your university", selection: $university) {
                                    ForEach(NaplesUniversity.allCases) { uni in
                                        Text(uni.displayName).tag(uni)
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(university.displayName)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(Color.black)
                                        .lineLimit(1)
                                    Spacer()
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(.footnote.weight(.semibold))
                                        .foregroundStyle(Theme.brandNavy)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 13)
                                .background(Theme.onboardingCardSurface)
                                .clipShape(Capsule())
                            }
                            .accessibilityLabel("University, currently \(university.displayName)")
                        }

                        // 4. Student type (compact 2-pill selector)
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Study program")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white)

                            HStack(spacing: 10) {
                                ForEach(StudentType.allCases) { type in
                                    let isSelected = studentType == type
                                    Button {
                                        studentType = type
                                    } label: {
                                        Text(type.displayName)
                                            .font(.footnote.weight(.semibold))
                                            .foregroundStyle(isSelected ? .white : Theme.brandNavy)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 11)
                                            .background(isSelected ? Theme.actionBlue : Theme.onboardingCardSurface)
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                                }
                            }
                        }

                        // 5. Preferred App Language
                        VStack(alignment: .leading, spacing: 10) {
                            Text("App Language")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white)

                            LazyVGrid(columns: languageColumns, alignment: .leading, spacing: 10) {
                                ForEach(PreferredLanguage.allCases) { language in
                                    let isSelected = preferredLanguage == language
                                    Button {
                                        preferredLanguage = language
                                    } label: {
                                        Text(language.displayName)
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(isSelected ? .white : Color.black)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .padding(.horizontal, 10)
                                            .background(isSelected ? Theme.actionBlue : Theme.onboardingCardSurface)
                                            .clipShape(Capsule())
                                            .overlay(
                                                Capsule()
                                                    .stroke(isSelected ? Color.white.opacity(0.6) : Color.clear, lineWidth: 1.5)
                                            )
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                                }
                            }

                            if !preferredLanguage.isSupportedLanguage {
                                Text("English is currently the supported app language. Your preference is saved for upcoming translations.")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.72))
                            }
                        }

                        Spacer(minLength: 10)

                        // Primary Get Started button
                        Button {
                            isNameFieldFocused = false
                            onComplete()
                        } label: {
                            Text("Get started")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Theme.actionBlue)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 4)
                        .padding(.bottom, max(28, geometry.safeAreaInsets.bottom + 16))
                    }
                    .padding(.horizontal, 24)
                    .frame(minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    isNameFieldFocused = false
                }
            }
        }
    }

    @ViewBuilder
    private func passportCard(for origin: PassportOrigin) -> some View {
        let isSelected = passportOrigin == origin

        Button {
            passportOrigin = origin
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: origin.iconName)
                        .font(.title2)
                        .foregroundStyle(isSelected ? Theme.actionBlue : Theme.brandNavy)
                    Spacer()
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(isSelected ? Theme.actionBlue : Color.secondary.opacity(0.5))
                }

                Spacer(minLength: 0)

                Text(origin.title)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.black)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
            .background(Theme.onboardingCardSurface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isSelected ? Theme.actionBlue : Color.clear, lineWidth: 2.5)
            )
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(origin.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
