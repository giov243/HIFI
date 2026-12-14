import Foundation

struct EmergencyContact: Identifiable, Hashable {
    let id: String
    let name: String
    let number: String
    let description: String
    let symbolName: String
    let isOfficialItalianNumber: Bool
}

/// Offline-first emergency reference data.
/// Official national emergency numbers in Italy are separated from illustrative local demonstration entries.
enum EmergencyContactsData {
    static let officialItalianServices: [EmergencyContact] = [
        EmergencyContact(
            id: "eu-112",
            name: "European Emergency Number",
            number: "112",
            description: "Police, fire, and medical emergencies across Italy and the EU (English-speaking operators available).",
            symbolName: "phone.badge.waveform.fill",
            isOfficialItalianNumber: true
        ),
        EmergencyContact(
            id: "medical-118",
            name: "Medical Emergency (Ambulance)",
            number: "118",
            description: "Urgent medical assistance and ambulance dispatch in Italy.",
            symbolName: "cross.case.fill",
            isOfficialItalianNumber: true
        ),
        EmergencyContact(
            id: "police-113",
            name: "State Police (Polizia di Stato)",
            number: "113",
            description: "Immediate police assistance and public safety emergencies.",
            symbolName: "shield.fill",
            isOfficialItalianNumber: true
        ),
        EmergencyContact(
            id: "fire-115",
            name: "Fire Brigade (Vigili del Fuoco)",
            number: "115",
            description: "Fire and technical rescue emergencies.",
            symbolName: "flame.fill",
            isOfficialItalianNumber: true
        ),
        EmergencyContact(
            id: "guardia-medica-116117",
            name: "Non-Urgent Medical Care (Continuity of Care)",
            number: "116117",
            description: "European non-emergency medical advice number (availability varies by region; check local ASL Napoli 1).",
            symbolName: "stethoscope",
            isOfficialItalianNumber: true
        )
    ]

    static let illustrativeStudentSupport: [EmergencyContact] = [
        EmergencyContact(
            id: "consulate-embassy-note",
            name: "Your Country's Consulate or Embassy",
            number: "Check official directory",
            description: "Save your home country's consulate emergency hotline before arrival for lost passports or consular assistance.",
            symbolName: "building.columns.fill",
            isOfficialItalianNumber: false
        )
    ]
}
