import Foundation
import SwiftData

enum PassportOrigin: String, CaseIterable, Codable, Identifiable {
    case euEEASwitzerland = "eu_eea_switzerland"
    case outsideEUEEASwitzerland = "outside_eu_eea_switzerland"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .euEEASwitzerland:
            return "EU, EEA or Switzerland"
        case .outsideEUEEASwitzerland:
            return "Outside the EU, EEA or Switzerland"
        }
    }

    var shortCardTitle: String {
        switch self {
        case .euEEASwitzerland:
            return "EU, EEA or Switzerland"
        case .outsideEUEEASwitzerland:
            return "Outside the EU"
        }
    }

    var iconName: String {
        switch self {
        case .euEEASwitzerland:
            return "globe.europe.africa.fill"
        case .outsideEUEEASwitzerland:
            return "globe"
        }
    }
}

enum NaplesUniversity: String, CaseIterable, Codable, Identifiable {
    case federicoII = "federico_ii"
    case lorientale = "lorientale"
    case parthenope = "parthenope"
    case suorOrsola = "suor_orsola"
    case other = "other"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .federicoII:
            return "University of Naples Federico II"
        case .lorientale:
            return "University of Naples L'Orientale"
        case .parthenope:
            return "University of Naples Parthenope"
        case .suorOrsola:
            return "University Suor Orsola Benincasa"
        case .other:
            return "Other"
        }
    }
}

enum PreferredLanguage: String, CaseIterable, Codable, Identifiable {
    case english = "en"
    case italian = "it"
    case spanish = "es"
    case french = "fr"
    case german = "de"
    case other = "other"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .italian: return "Italiano"
        case .spanish: return "Español"
        case .french: return "Français"
        case .german: return "Deutsch"
        case .other: return "Other"
        }
    }

    var isSupportedLanguage: Bool {
        self == .english
    }
}

enum StudentType: String, CaseIterable, Codable, Identifiable {
    case exchange = "exchange"
    case degreeSeeking = "degree_seeking"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .exchange: return "Exchange student"
        case .degreeSeeking: return "Degree-seeking student"
        }
    }
}

@Model
final class StudentProfile {
    @Attribute(.unique) var id: String
    var firstName: String
    var passportOriginRaw: String
    var universityRaw: String
    var preferredLanguageRaw: String
    var studentTypeRaw: String
    var expectedArrivalDate: Date?
    var durationOfStayMonths: Int?
    var hasArrivedInNaples: Bool
    var hasCompletedOnboarding: Bool
    var notificationsEnabled: Bool
    var createdAt: Date
    var updatedAt: Date

    init(
        id: String = "primary-student-profile",
        firstName: String = "",
        passportOrigin: PassportOrigin = .euEEASwitzerland,
        university: NaplesUniversity = .federicoII,
        preferredLanguage: PreferredLanguage = .english,
        studentType: StudentType = .exchange,
        expectedArrivalDate: Date? = nil,
        durationOfStayMonths: Int? = 6,
        hasArrivedInNaples: Bool = false,
        hasCompletedOnboarding: Bool = false,
        notificationsEnabled: Bool = false
    ) {
        self.id = id
        self.firstName = firstName
        self.passportOriginRaw = passportOrigin.rawValue
        self.universityRaw = university.rawValue
        self.preferredLanguageRaw = preferredLanguage.rawValue
        self.studentTypeRaw = studentType.rawValue
        self.expectedArrivalDate = expectedArrivalDate
        self.durationOfStayMonths = durationOfStayMonths
        self.hasArrivedInNaples = hasArrivedInNaples
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.notificationsEnabled = notificationsEnabled
        self.createdAt = .now
        self.updatedAt = .now
    }

    var passportOrigin: PassportOrigin {
        get { PassportOrigin(rawValue: passportOriginRaw) ?? .euEEASwitzerland }
        set {
            passportOriginRaw = newValue.rawValue
            updatedAt = .now
        }
    }

    var university: NaplesUniversity {
        get { NaplesUniversity(rawValue: universityRaw) ?? .federicoII }
        set {
            universityRaw = newValue.rawValue
            updatedAt = .now
        }
    }

    var preferredLanguage: PreferredLanguage {
        get { PreferredLanguage(rawValue: preferredLanguageRaw) ?? .english }
        set {
            preferredLanguageRaw = newValue.rawValue
            updatedAt = .now
        }
    }

    var studentType: StudentType {
        get { StudentType(rawValue: studentTypeRaw) ?? .exchange }
        set {
            studentTypeRaw = newValue.rawValue
            updatedAt = .now
        }
    }

    var displayName: String {
        let trimmed = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Student" : trimmed
    }
}
