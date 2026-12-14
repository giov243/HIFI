import Foundation

/// Guide catalog covering Procedures, Resources, and Opportunities
/// across the four core student categories.
enum GuideCatalog {
    static let allItems: [Procedure] =
        legalDocuments + university + transportation + everydayLife

    static func item(withID id: String) -> Procedure? {
        allItems.first { $0.id == id }
    }

    static func items(in category: GuideCategory) -> [Procedure] {
        allItems.filter { $0.category == category }
    }

    static var actionableProcedures: [Procedure] {
        allItems.filter(\.isActionableProcedure)
    }

    // MARK: - 1. Legal Documents

    private static let legalDocuments: [Procedure] = [
        Procedure(
            id: "tax-code",
            title: "Tax code",
            subtitle: "Codice fiscale",
            category: .legalDocuments,
            iconName: "doc.text",
            contentKind: .procedure,
            shortDescription: "Obtain your Italian tax identification code (Codice Fiscale), needed for university enrollment, rental contracts, SIM cards, and banking.",
            applicability: .allStudents,
            estimatedCompletionTime: "1–5 business days",
            defaultDueOffsetDays: 5,
            steps: [
                ProcedureStep(
                    id: "tax-code-1",
                    order: 1,
                    title: "Check the requirements",
                    description: "Verify whether you can apply through your university welcome desk, Italian consulate before departure, or Agenzia delle Entrate in Naples.",
                    instructions: [
                        "Confirm whether your university offers an institutional Codice Fiscale request service for incoming students.",
                        "Download Form AA4/8 (Domanda di attribuzione del codice fiscale) from the official Agenzia delle Entrate website.",
                        "Note that EU students can apply with a valid national ID or passport, while non-EU students typically present a passport and visa."
                    ],
                    requiredDocuments: ["Valid passport or EU national ID", "University admission or invitation letter"],
                    estimatedDuration: "15 min",
                    cost: "Free",
                    officialWebsiteURL: URL(string: "https://www.agenziaentrate.gov.it"),
                    officialWebsiteLabel: "Agenzia delle Entrate",
                    placeID: "place-agenzia-entrate-napoli",
                    locationHint: "Agenzia delle Entrate — Naples territorial office (demo)"
                ),
                ProcedureStep(
                    id: "tax-code-2",
                    order: 2,
                    title: "Collect the required documents",
                    description: "Prepare printed copies of your identification, completed AA4/8 form, and proof of study in Naples.",
                    instructions: [
                        "Complete and sign Form AA4/8 accurately using your exact passport name and birth details.",
                        "Make clear photocopies of your passport photo page (and student visa page, if applicable).",
                        "Bring your university acceptance or Erasmus confirmation letter."
                    ],
                    requiredDocuments: ["Completed Form AA4/8", "Photocopy of passport / ID", "University acceptance letter"],
                    estimatedDuration: "20 min",
                    cost: "Free"
                ),
                ProcedureStep(
                    id: "tax-code-3",
                    order: 3,
                    title: "Submit the application",
                    description: "Book an appointment or visit the designated tax office (or submit via your university international desk).",
                    instructions: [
                        "Book an appointment online via Agenzia delle Entrate or check walk-in availability.",
                        "Bring both originals and photocopies of all documents.",
                        "Ask for a stamped certificate confirming your assigned alphanumeric code."
                    ],
                    requiredDocuments: ["Original passport / ID", "Signed Form AA4/8 and copies"],
                    estimatedDuration: "45–60 min",
                    cost: "Free",
                    placeID: "place-agenzia-entrate-napoli",
                    locationHint: "Agenzia delle Entrate — Naples office (demo)"
                ),
                ProcedureStep(
                    id: "tax-code-4",
                    order: 4,
                    title: "Receive and store your tax code",
                    description: "Keep the official paper certificate safe and save a digital copy in your Wallet for quick reference.",
                    instructions: [
                        "Double-check the spelling of your name, date of birth, and country of birth on the certificate.",
                        "Save a copy in the Wallet tab so you have it ready for housing, banking, and healthcare."
                    ],
                    requiredDocuments: ["Official Codice Fiscale certificate"],
                    estimatedDuration: "10 min",
                    cost: "Free"
                )
            ],
            officialSources: [
                OfficialSource(
                    id: "src-ade",
                    title: "Agenzia delle Entrate — Tax Code for Foreign Citizens",
                    url: URL(string: "https://www.agenziaentrate.gov.it")!,
                    note: "Verify current appointment procedures and Form AA4/8 instructions."
                )
            ],
            relevantPlaceIDs: ["place-agenzia-entrate-napoli"],
            relatedProcedureIDs: ["university-enrollment", "bank-account", "residence-permit"],
            producesDocumentTitle: "Tax Code (Codice Fiscale)",
            producesDocumentCategory: .personal
        ),
        Procedure(
            id: "residence-permit",
            title: "Residence permit",
            subtitle: "Permesso di soggiorno",
            category: .legalDocuments,
            iconName: "person.text.rectangle",
            contentKind: .procedure,
            shortDescription: "Non-EU students staying over 90 days must apply for a student residence permit within 8 working days of arrival in Italy.",
            applicability: .nonEUOnly,
            estimatedCompletionTime: "4–12 weeks (initial submission within 8 working days)",
            defaultDueOffsetDays: 1,
            steps: [
                ProcedureStep(
                    id: "res-permit-1",
                    order: 1,
                    title: "Pick up the postal kit (Kit Postale)",
                    description: "Collect the yellow-stripe residence permit application kit from an authorized Poste Italiane office (Sportello Amico).",
                    instructions: [
                        "Visit a Poste Italiane branch with a Sportello Amico counter.",
                        "Request the 'Kit per il permesso di soggiorno' — the kit itself is free."
                    ],
                    requiredDocuments: ["Passport"],
                    estimatedDuration: "20 min",
                    cost: "Free kit",
                    placeID: "place-poste-napoli-centro",
                    locationHint: "Poste Italiane — Sportello Amico (demo)"
                ),
                ProcedureStep(
                    id: "res-permit-2",
                    order: 2,
                    title: "Complete the application and gather documents",
                    description: "Fill out Modulo 1 inside the kit, buy the revenue stamp (marca da bollo), and attach required photocopies.",
                    instructions: [
                        "Purchase a €16 revenue stamp (marca da bollo) at a tobacco shop (Tabaccheria).",
                        "Include copies of your passport pages, student visa, university enrollment certificate, proof of health insurance, and financial means.",
                        "Do not seal the envelope before visiting the post office counter."
                    ],
                    requiredDocuments: [
                        "Completed Modulo 1",
                        "€16 Marca da bollo",
                        "Passport & visa copies",
                        "Health insurance policy",
                        "University enrollment letter"
                    ],
                    estimatedDuration: "60 min",
                    cost: "€16 stamp + permit & postal fees (verify current rates)"
                ),
                ProcedureStep(
                    id: "res-permit-3",
                    order: 3,
                    title: "Submit the kit at Poste Italiane",
                    description: "Pay the postal bulletin fees and receive your official postal receipt (Ricevuta) with your Questura appointment date.",
                    instructions: [
                        "Present the unsealed kit and original passport at the Sportello Amico counter.",
                        "Pay the postal fee and electronic permit fee.",
                        "Keep your Ricevuta safely — it serves as temporary proof of your application."
                    ],
                    requiredDocuments: ["Unsealed Kit Postale", "Original passport"],
                    estimatedDuration: "45 min",
                    placeID: "place-poste-napoli-centro",
                    locationHint: "Poste Italiane — Sportello Amico (demo)",
                    deadlineHint: "Within 8 working days of arrival"
                ),
                ProcedureStep(
                    id: "res-permit-4",
                    order: 4,
                    title: "Attend your Questura fingerprinting appointment",
                    description: "Go to the Naples Immigration Office (Questura) on your assigned date with original documents and passport photos.",
                    instructions: [
                        "Bring your postal receipt, original passport, 4 passport-sized photos, and originals of all submitted documents.",
                        "After this appointment, you can mark this procedure as 'Waiting for approval' until SMS pickup notification arrives."
                    ],
                    requiredDocuments: ["Postal receipt (Ricevuta)", "4 passport photos", "Original supporting documents"],
                    estimatedDuration: "1–3 hours",
                    placeID: "place-questura-napoli",
                    locationHint: "Questura di Napoli — Ufficio Immigrazione (demo)"
                ),
                ProcedureStep(
                    id: "res-permit-5",
                    order: 5,
                    title: "Collect your electronic Permesso di Soggiorno card",
                    description: "Return to the designated Questura office once notified to collect your card.",
                    instructions: [
                        "Check your application status online using your postal receipt code.",
                        "Collect your card and record its expiration date in Wallet to receive renewal reminders."
                    ],
                    requiredDocuments: ["Passport", "Postal receipt (Ricevuta)"],
                    estimatedDuration: "30–60 min"
                )
            ],
            officialSources: [
                OfficialSource(
                    id: "src-portale-immigrazione",
                    title: "Portale Immigrazione",
                    url: URL(string: "https://www.portaleimmigrazione.it")!,
                    note: "Official portal for residence permit information and status tracking."
                )
            ],
            relevantPlaceIDs: ["place-poste-napoli-centro", "place-questura-napoli"],
            relatedProcedureIDs: ["tax-code", "healthcare-registration"],
            prerequisiteProcedureIDs: ["tax-code"],
            producesDocumentTitle: "Residence Permit (Permesso di Soggiorno)",
            producesDocumentCategory: .personal
        ),
        Procedure(
            id: "identity-card",
            title: "Identity card",
            subtitle: "Carta d'identità (CIE)",
            category: .legalDocuments,
            iconName: "person.crop.rectangle",
            contentKind: .procedure,
            shortDescription: "Once officially registered as a resident in Naples, you can apply for an Italian Electronic Identity Card (CIE).",
            applicability: .optional,
            estimatedCompletionTime: "2–4 weeks",
            steps: [
                ProcedureStep(
                    id: "id-card-1",
                    order: 1,
                    title: "Confirm municipal residence registration",
                    description: "Ensure your Anagrafe residence registration in Naples is finalized before booking a CIE appointment.",
                    instructions: ["Confirm you have your residency confirmation from Comune di Napoli."],
                    requiredDocuments: ["Residency confirmation", "Passport / Permit of stay"],
                    estimatedDuration: "15 min"
                ),
                ProcedureStep(
                    id: "id-card-2",
                    order: 2,
                    title: "Book an appointment at Comune di Napoli",
                    description: "Reserve a CIE appointment through the national booking portal.",
                    instructions: ["Use the official Prenotazione CIE portal to choose a municipal office in Naples."],
                    requiredDocuments: ["Codice Fiscale", "Passport photo"],
                    estimatedDuration: "15 min",
                    officialWebsiteURL: URL(string: "https://www.prenotazionicie.interno.gov.it"),
                    officialWebsiteLabel: "Prenotazione CIE"
                ),
                ProcedureStep(
                    id: "id-card-3",
                    order: 3,
                    title: "Attend appointment and receive your CIE",
                    description: "Complete biometric registration and pay the municipal issuance fee.",
                    instructions: ["Attend in person with original documents and choose home delivery or office pickup."],
                    requiredDocuments: ["Original passport / residence permit", "Codice Fiscale", "1 passport photo"],
                    estimatedDuration: "30 min",
                    cost: "Approx. €22 (verify current municipal fee)"
                )
            ],
            prerequisiteProcedureIDs: ["residence-registration"],
            producesDocumentTitle: "Italian Identity Card (CIE)",
            producesDocumentCategory: .personal
        ),
        Procedure(
            id: "health-card",
            title: "Health card",
            subtitle: "Tessera sanitaria",
            category: .legalDocuments,
            iconName: "cross.case",
            contentKind: .procedure,
            shortDescription: "Receive your Italian Health Card after registering with the regional National Health Service (SSN).",
            applicability: .optional,
            estimatedCompletionTime: "2–6 weeks",
            steps: [
                ProcedureStep(
                    id: "health-card-1",
                    order: 1,
                    title: "Complete regional healthcare registration",
                    description: "Register with ASL Napoli first so your health card can be issued automatically.",
                    instructions: ["Complete ASL registration and obtain your temporary paper health certificate."],
                    requiredDocuments: ["ASL registration certificate"],
                    estimatedDuration: "20 min"
                ),
                ProcedureStep(
                    id: "health-card-2",
                    order: 2,
                    title: "Verify your mailing address",
                    description: "Confirm your current Naples address so the physical card reaches you.",
                    instructions: ["Double-check the residential address listed on your ASL and Agenzia delle Entrate records."],
                    estimatedDuration: "10 min"
                ),
                ProcedureStep(
                    id: "health-card-3",
                    order: 3,
                    title: "Receive and store your Tessera Sanitaria",
                    description: "Keep the card with you for doctor visits and pharmacies.",
                    instructions: ["Once delivered, record the card expiration date in Wallet."],
                    estimatedDuration: "5 min"
                )
            ],
            prerequisiteProcedureIDs: ["healthcare-registration"],
            producesDocumentTitle: "Health Card (Tessera Sanitaria)",
            producesDocumentCategory: .personal
        ),
        Procedure(
            id: "healthcare-registration",
            title: "Healthcare registration",
            subtitle: "Iscrizione al SSN (ASL)",
            category: .legalDocuments,
            iconName: "heart.text.square",
            contentKind: .procedure,
            shortDescription: "Register with the Italian National Health Service (SSN) via ASL Napoli to access a family doctor and public healthcare.",
            applicability: .nonEUOnly,
            estimatedCompletionTime: "1–2 weeks",
            steps: [
                ProcedureStep(
                    id: "ssn-1",
                    order: 1,
                    title: "Check your eligibility (EHIC vs voluntary SSN)",
                    description: "EU students may use their European Health Insurance Card (EHIC); non-EU students can opt for voluntary SSN enrollment.",
                    instructions: [
                        "Verify whether your home insurance or EHIC covers your stay.",
                        "If opting into voluntary SSN as a student, verify the current annual contribution rate for Campania."
                    ],
                    estimatedDuration: "20 min"
                ),
                ProcedureStep(
                    id: "ssn-2",
                    order: 2,
                    title: "Pay the annual student SSN contribution (if applicable)",
                    description: "Complete the F24 payment for voluntary student registration.",
                    instructions: ["Verify the latest official regional student contribution amount before paying via F24."],
                    requiredDocuments: ["Codice Fiscale"],
                    estimatedDuration: "20 min"
                ),
                ProcedureStep(
                    id: "ssn-3",
                    order: 3,
                    title: "Register at your local ASL Napoli district office",
                    description: "Submit your documentation and choose a general practitioner (Medico di Base).",
                    instructions: [
                        "Bring your passport, residence permit/receipt, Codice Fiscale, university enrollment, and payment receipt.",
                        "Select a general practitioner near your accommodation."
                    ],
                    requiredDocuments: ["Passport", "Residence permit or receipt", "Codice Fiscale", "University enrollment"],
                    estimatedDuration: "45 min",
                    placeID: "place-asl-napoli",
                    locationHint: "ASL Napoli 1 Centro district office (demo)"
                )
            ],
            relatedProcedureIDs: ["health-card"],
            prerequisiteProcedureIDs: ["tax-code"]
        ),
        Procedure(
            id: "residence-registration",
            title: "Residence registration",
            subtitle: "Iscrizione anagrafica",
            category: .legalDocuments,
            iconName: "building.columns",
            contentKind: .procedure,
            shortDescription: "Register your official residence with Comune di Napoli if you are staying long-term (typically required for stays over 90 days for EU students).",
            applicability: .optional,
            estimatedCompletionTime: "2–6 weeks",
            steps: [
                ProcedureStep(
                    id: "anagrafe-1",
                    order: 1,
                    title: "Prepare lease and identification documents",
                    description: "Ensure you have a registered rental contract (contratto registrato) or host declaration.",
                    instructions: ["Gather your registered lease, passport/ID, Codice Fiscale, and health insurance proof."],
                    requiredDocuments: ["Registered rental contract", "Passport / ID", "Codice Fiscale"],
                    estimatedDuration: "30 min"
                ),
                ProcedureStep(
                    id: "anagrafe-2",
                    order: 2,
                    title: "Submit declaration to Comune di Napoli",
                    description: "Submit your residency application online (ANPR) or at the local Municipalità office.",
                    instructions: ["Complete the Dichiarazione di Residenza form and keep your submission confirmation."],
                    estimatedDuration: "30 min"
                ),
                ProcedureStep(
                    id: "anagrafe-3",
                    order: 3,
                    title: "Complete residence verification",
                    description: "Municipal police may visit your address to confirm you live there.",
                    instructions: ["Ensure your surname is visible on the doorbell/mailbox during verification."],
                    estimatedDuration: "Up to 45 days"
                )
            ],
            prerequisiteProcedureIDs: ["tax-code", "accommodation"]
        ),
        Procedure(
            id: "student-visa-guidance",
            title: "Student visa guidance",
            subtitle: "Visto per studio (Type D)",
            category: .legalDocuments,
            iconName: "airplane.departure",
            contentKind: .resource,
            shortDescription: "Overview of Italian Type D national student visas for non-EU citizens coming to study in Naples.",
            applicability: .nonEUOnly,
            infoSections: [
                ResourceSection(
                    id: "visa-sec-1",
                    heading: "Who needs a student visa?",
                    body: "Citizens of non-EU/EEA/Switzerland countries studying in Italy for more than 90 days generally require a Type D National Study Visa issued before arrival.",
                    bulletPoints: [
                        "Apply through the Italian Embassy or Consulate in your country of residence.",
                        "Pre-enrollment for Italian universities is typically completed via the Universitaly portal.",
                        "Keep copies of all visa documents—you will need them again for your Permesso di Soggiorno in Naples."
                    ]
                ),
                ResourceSection(
                    id: "visa-sec-2",
                    heading: "Typical documents requested (demonstration overview)",
                    body: "Requirements vary by consulate; always verify the exact checklist on your local Italian consulate website.",
                    bulletPoints: [
                        "Valid passport and visa application form",
                        "University admission or Universitaly pre-enrollment summary",
                        "Proof of accommodation and sufficient financial means",
                        "Valid health insurance coverage"
                    ]
                )
            ],
            officialSources: [
                OfficialSource(
                    id: "src-vistoperitalia",
                    title: "Visto per l'Italia — Ministry of Foreign Affairs",
                    url: URL(string: "https://vistoperitalia.esteri.it")!,
                    note: "Official questionnaire to check visa requirements by nationality."
                )
            ],
            relatedProcedureIDs: ["residence-permit"]
        ),
        Procedure(
            id: "spid-digital-identity",
            title: "SPID and digital identity",
            subtitle: "Identità digitale",
            category: .legalDocuments,
            iconName: "key.fill",
            contentKind: .resource,
            shortDescription: "Learn how SPID and CIE enable access to Italian public administration portals, scholarships, and healthcare online.",
            applicability: .allStudents,
            infoSections: [
                ResourceSection(
                    id: "spid-sec-1",
                    heading: "What is SPID?",
                    body: "SPID (Sistema Pubblico di Identità Digitale) is Italy's unified login for public services such as INPS, regional scholarship portals, and healthcare records.",
                    bulletPoints: [
                        "Requires a Codice Fiscale, an Italian identity document (or residence permit depending on provider), email, and mobile number.",
                        "If you have an Italian CIE (Electronic Identity Card), you can also log in using the CieID app."
                    ]
                )
            ],
            officialSources: [
                OfficialSource(
                    id: "src-spid",
                    title: "SPID Official Portal",
                    url: URL(string: "https://www.spid.gov.it")!,
                    note: "List of accredited identity providers and eligibility details."
                )
            ],
            relatedProcedureIDs: ["tax-code", "identity-card"]
        )
    ]

    // MARK: - 2. University

    private static let university: [Procedure] = [
        Procedure(
            id: "university-enrollment",
            title: "University enrollment",
            subtitle: "Immatricolazione / Registration",
            category: .university,
            iconName: "graduationcap",
            contentKind: .procedure,
            shortDescription: "Complete your official enrollment or Erasmus check-in at your Naples university to activate your student credentials and badge.",
            applicability: .allStudents,
            estimatedCompletionTime: "1–2 weeks",
            defaultDueOffsetDays: 10,
            steps: [
                ProcedureStep(
                    id: "uni-enroll-1",
                    order: 1,
                    title: "Activate your university online portal",
                    description: "Create or verify your student portal account (e.g., Segrepass / Esse3 depending on your university) and upload required identity files.",
                    instructions: [
                        "Check your admission email for portal activation credentials.",
                        "Upload your passport/ID, Codice Fiscale, and learning agreement or academic transcripts."
                    ],
                    requiredDocuments: ["Passport / ID", "Codice Fiscale", "Admission letter / Learning Agreement"],
                    estimatedDuration: "30 min"
                ),
                ProcedureStep(
                    id: "uni-enroll-2",
                    order: 2,
                    title: "Verify documents at the International Student Office",
                    description: "Check in with your university's International Relations or Segreteria Studenti office to validate your arrival.",
                    instructions: [
                        "Book a check-in appointment if required by your department.",
                        "Have your Certificate of Arrival stamped (for exchange students) or finalize tuition installment registration (for degree students)."
                    ],
                    requiredDocuments: ["Original passport / ID", "Arrival certificate or admission documents"],
                    estimatedDuration: "45 min",
                    placeID: "place-federico-ii",
                    locationHint: "University Student Secretariat / International Office (demo)"
                ),
                ProcedureStep(
                    id: "uni-enroll-3",
                    order: 3,
                    title: "Receive your student ID (Matricola) & enrollment certificate",
                    description: "Download your enrollment certificate and collect your student card for library, canteen, and transport discounts.",
                    instructions: [
                        "Download the official enrollment PDF from your student portal.",
                        "Save your enrollment certificate in the Wallet tab."
                    ],
                    requiredDocuments: ["Enrollment confirmation"],
                    estimatedDuration: "15 min"
                )
            ],
            relevantPlaceIDs: ["place-federico-ii"],
            relatedProcedureIDs: ["tax-code", "scholarship-application", "transport-pass"],
            prerequisiteProcedureIDs: ["tax-code"],
            producesDocumentTitle: "University Enrollment Certificate",
            producesDocumentCategory: .university
        ),
        Procedure(
            id: "scholarship-application",
            title: "Scholarship application",
            subtitle: "Borsa di studio (ADISURC)",
            category: .university,
            iconName: "rosette",
            contentKind: .procedure,
            shortDescription: "Apply for regional right-to-study scholarships (ADISURC Campania) or merit grants to support tuition, housing, and meals.",
            applicability: .degreeSeekingOnly,
            estimatedCompletionTime: "1–3 weeks",
            defaultDueOffsetDays: 3,
            steps: [
                ProcedureStep(
                    id: "scholar-1",
                    order: 1,
                    title: "Review the annual ADISURC call (Bando)",
                    description: "Check eligibility rules, credit requirements, and submission deadlines for the current academic year.",
                    instructions: [
                        "Read the official ADISURC Campania scholarship call carefully.",
                        "Note separate deadlines for first-year students vs returning students."
                    ],
                    estimatedDuration: "30 min",
                    officialWebsiteURL: URL(string: "https://www.adisurcampania.it"),
                    officialWebsiteLabel: "ADISURC Campania"
                ),
                ProcedureStep(
                    id: "scholar-2",
                    order: 2,
                    title: "Prepare ISEE / ISEE Parificato documentation",
                    description: "Obtain your economic equivalence calculation through a CAF office.",
                    instructions: ["Complete the ISEE / ISEE Parificato guide before submitting your scholarship form."],
                    requiredDocuments: ["ISEE / ISEE Parificato certificate"],
                    estimatedDuration: "1–2 weeks"
                ),
                ProcedureStep(
                    id: "scholar-3",
                    order: 3,
                    title: "Submit the online application before the deadline",
                    description: "Complete all sections on the regional scholarship portal and download the submission receipt.",
                    instructions: [
                        "Verify all bank IBAN and university details.",
                        "Mark this procedure as 'Waiting for approval' once submitted until provisional and final rankings are published."
                    ],
                    requiredDocuments: ["Digital credentials", "ISEE certificate", "University enrollment"],
                    estimatedDuration: "45 min"
                )
            ],
            relatedProcedureIDs: ["university-enrollment", "student-benefits"],
            prerequisiteProcedureIDs: ["isee-parificato"],
            producesDocumentTitle: "Scholarship Application Receipt",
            producesDocumentCategory: .university
        ),
        Procedure(
            id: "isee-parificato",
            title: "ISEE / ISEE Parificato",
            subtitle: "Economic assessment for tuition & aid",
            category: .university,
            iconName: "chart.bar.doc.horizontal",
            contentKind: .procedure,
            shortDescription: "Obtain an ISEE Universitario or ISEE Parificato through a CAF office to calculate reduced tuition fees and scholarship eligibility.",
            applicability: .degreeSeekingOnly,
            estimatedCompletionTime: "1–3 weeks",
            steps: [
                ProcedureStep(
                    id: "isee-1",
                    order: 1,
                    title: "Collect family income and property documents",
                    description: "Gather officially translated and legalized family composition, income, and asset statements from your home country.",
                    instructions: [
                        "Check which reference calendar year is required by your university.",
                        "Verify whether apostille or consular legalization is required for your country."
                    ],
                    requiredDocuments: ["Family composition certificate", "Income statements", "Property/bank balance statements"],
                    estimatedDuration: "1–2 weeks"
                ),
                ProcedureStep(
                    id: "isee-2",
                    order: 2,
                    title: "Book a CAF appointment in Naples",
                    description: "Visit an authorized CAF (Centro di Assistenza Fiscale) affiliated with your university.",
                    instructions: ["Bring originals, translations, passport, and Codice Fiscale to the CAF office."],
                    requiredDocuments: ["Translated financial docs", "Codice Fiscale", "Passport"],
                    estimatedDuration: "45 min",
                    cost: "Often free via university-affiliated CAF"
                ),
                ProcedureStep(
                    id: "isee-3",
                    order: 3,
                    title: "Upload the ISEE certificate to your university portal",
                    description: "Submit the resulting certificate so tuition fees and scholarship bands update accordingly.",
                    instructions: ["Confirm the portal displays your calculated ISEE value before the tuition deadline."],
                    estimatedDuration: "15 min"
                )
            ],
            relatedProcedureIDs: ["scholarship-application"],
            prerequisiteProcedureIDs: ["tax-code"]
        ),
        Procedure(
            id: "student-benefits",
            title: "Student benefits",
            subtitle: "Canteens, museums & discounts",
            category: .university,
            iconName: "sparkles",
            contentKind: .opportunity,
            shortDescription: "Explore subsidized university canteens (mense), cultural discounts, software licenses, and sports facilities available to students in Naples.",
            applicability: .allStudents,
            infoSections: [
                ResourceSection(
                    id: "ben-1",
                    heading: "Campus & City Perks",
                    body: "Your student badge unlocks practical savings across Naples.",
                    bulletPoints: [
                        "Subsidized meals at regional university canteens (Mensa universitaria).",
                        "Reduced or free entry at many museums and archaeological sites for EU/eligible students under 25.",
                        "University-provided software licenses, Wi-Fi (eduroam), and library access.",
                        "Discounted gym and sports center memberships through CUS Napoli."
                    ]
                )
            ],
            relatedProcedureIDs: ["university-enrollment", "student-transport-discounts"]
        ),
        Procedure(
            id: "part-time-work",
            title: "Part-time work opportunities",
            subtitle: "150/200-hour campus collaborations & jobs",
            category: .university,
            iconName: "briefcase",
            contentKind: .opportunity,
            shortDescription: "Understand student work rules in Italy and university part-time collaboration calls (collaborazioni studentesche).",
            applicability: .allStudents,
            infoSections: [
                ResourceSection(
                    id: "work-1",
                    heading: "Key guidelines for international students",
                    body: "Both on-campus collaborations and off-campus part-time roles can help support your studies.",
                    bulletPoints: [
                        "Non-EU student residence permits typically allow part-time work up to 20 hours per week (within an annual cap—verify current law).",
                        "Check your university's annual 'Collaborazioni Studentesche' calls for paid library, lab, or welcome-desk hours.",
                        "You will need a Codice Fiscale and an Italian/SEPA bank account to receive payments."
                    ]
                )
            ],
            relatedProcedureIDs: ["tax-code", "bank-account"]
        ),
        Procedure(
            id: "placement-tests",
            title: "Placement tests",
            subtitle: "TOLC & Italian language assessments",
            category: .university,
            iconName: "checklist",
            contentKind: .resource,
            shortDescription: "Information on university entry tests (TOLC) and free or discounted Italian language placement courses for international students.",
            applicability: .allStudents,
            infoSections: [
                ResourceSection(
                    id: "place-1",
                    heading: "Language & Entry Assessments",
                    body: "Most Naples universities offer Italian language centers (CLA) with placement tests at the start of each semester.",
                    bulletPoints: [
                        "Check your university's Centro Linguistico di Ateneo (CLA) registration dates early.",
                        "Degree-seeking applicants should verify TOLC or department entry test schedules via CISIA."
                    ]
                )
            ]
        ),
        Procedure(
            id: "university-services",
            title: "University services",
            subtitle: "Libraries, counseling, Wi-Fi & tutoring",
            category: .university,
            iconName: "books.vertical",
            contentKind: .resource,
            shortDescription: "Overview of core campus services including eduroam Wi-Fi, study halls, tutoring, and psychological support desks.",
            applicability: .allStudents,
            infoSections: [
                ResourceSection(
                    id: "uniserv-1",
                    heading: "Essential campus services",
                    body: "Take advantage of student support services available across Naples universities.",
                    bulletPoints: [
                        "eduroam Wi-Fi works across departments and partner European institutions.",
                        "Department libraries offer quiet study spaces and digital journal access.",
                        "International offices and peer tutors help with course registration and exam booking."
                    ]
                )
            ]
        ),
        Procedure(
            id: "student-associations",
            title: "Student associations",
            subtitle: "ESN Napoli, cultural clubs & language exchanges",
            category: .university,
            iconName: "person.3",
            contentKind: .opportunity,
            shortDescription: "Meet local and international students through Erasmus Student Network (ESN) chapters, tandem language nights, and university clubs.",
            applicability: .allStudents,
            infoSections: [
                ResourceSection(
                    id: "assoc-1",
                    heading: "Getting involved in Naples",
                    body: "Joining a student group is one of the fastest ways to make friends and discover the city.",
                    bulletPoints: [
                        "ESN Napoli organizes welcome weeks, day trips, and language exchanges.",
                        "Department clubs host cultural nights, sports tournaments, and study groups.",
                        "Use the Community tab to discover student recommendations and upcoming events."
                    ]
                )
            ]
        )
    ]

    // MARK: - 3. Transportation

    private static let transportation: [Procedure] = [
        Procedure(
            id: "transport-pass",
            title: "Transport pass",
            subtitle: "Abbonamento UnicoCampania / ANM",
            category: .transportation,
            iconName: "tram.fill",
            contentKind: .procedure,
            shortDescription: "Set up your monthly or annual public transport subscription for Naples metro, buses, funiculars, and regional rail.",
            applicability: .allStudents,
            estimatedCompletionTime: "1–3 days",
            defaultDueOffsetDays: 7,
            steps: [
                ProcedureStep(
                    id: "trans-1",
                    order: 1,
                    title: "Choose the right pass type",
                    description: "Decide between an urban Naples pass (ANM / Unico Napoli) or a regional UnicoCampania pass if you commute from nearby towns.",
                    instructions: [
                        "Check which lines you use daily: Metro Linea 1 & 6 (ANM), Linea 2 (Trenitalia), Circumvesuviana/Cumana (EAV), buses, and funiculars.",
                        "Check if you qualify for regional student transport subsidies."
                    ],
                    estimatedDuration: "15 min",
                    officialWebsiteURL: URL(string: "https://www.unicocampania.it"),
                    officialWebsiteLabel: "UnicoCampania"
                ),
                ProcedureStep(
                    id: "trans-2",
                    order: 2,
                    title: "Register on the UnicoCampania app or ticket desk",
                    description: "Create your passenger profile with a photo and student verification to issue a digital or smartcard pass.",
                    instructions: [
                        "Upload a clear passport-style photo and your Codice Fiscale.",
                        "Alternatively visit an ANM / UnicoCampania ticket office at major stations (e.g., Piazza Garibaldi or Toledo)."
                    ],
                    requiredDocuments: ["ID / Passport", "Codice Fiscale", "Digital photo", "Enrollment certificate (for student rate)"],
                    estimatedDuration: "20 min",
                    placeID: "place-garibaldi-station",
                    locationHint: "Piazza Garibaldi / Stazione Centrale transport hub (demo)"
                ),
                ProcedureStep(
                    id: "trans-3",
                    order: 3,
                    title: "Activate your pass and set a renewal reminder",
                    description: "Purchase your monthly or annual pass and save its expiration date in Wallet.",
                    instructions: [
                        "Remember to validate tickets/passes at station gates or bus readers.",
                        "Add the pass expiration date in Wallet so you get notified before it expires."
                    ],
                    estimatedDuration: "10 min"
                )
            ],
            relevantPlaceIDs: ["place-garibaldi-station"],
            relatedProcedureIDs: ["student-transport-discounts", "metro-buses-funiculars"],
            producesDocumentTitle: "Naples Transport Pass",
            producesDocumentCategory: .transportation
        ),
        Procedure(
            id: "student-transport-discounts",
            title: "Student transport discounts",
            subtitle: "Campania regional student pass",
            category: .transportation,
            iconName: "percent",
            contentKind: .opportunity,
            shortDescription: "Campania frequently offers discounted or subsidized annual transport passes for eligible students under 26 with an ISEE within limits.",
            applicability: .allStudents,
            infoSections: [
                ResourceSection(
                    id: "trdisc-1",
                    heading: "Who may qualify?",
                    body: "Eligibility depends on annual regional funding rules, residency, age, and ISEE thresholds.",
                    bulletPoints: [
                        "Check the official UnicoCampania student portal each autumn before the window closes.",
                        "Keep your enrollment certificate and ISEE ready if applying for regional subsidies."
                    ]
                )
            ],
            officialSources: [
                OfficialSource(
                    id: "src-unico-stud",
                    title: "UnicoCampania — Student Subscriptions",
                    url: URL(string: "https://www.unicocampania.it")!,
                    note: "Verify current regional student eligibility rules and dates."
                )
            ],
            relatedProcedureIDs: ["transport-pass", "isee-parificato"]
        ),
        Procedure(
            id: "regional-transportation",
            title: "Regional transportation",
            subtitle: "Trains, ferries & Campania connections",
            category: .transportation,
            iconName: "train.side.front.car",
            contentKind: .resource,
            shortDescription: "Navigate regional connections from Naples to Pompeii, Sorrento, Caserta, Salerno, and the islands (Capri, Ischia, Procida).",
            applicability: .allStudents,
            infoSections: [
                ResourceSection(
                    id: "reg-1",
                    heading: "Main regional operators",
                    body: "Different operators serve different lines around the Bay of Naples.",
                    bulletPoints: [
                        "Trenitalia: Regional and high-speed trains from Napoli Centrale (Piazza Garibaldi).",
                        "EAV (Circumvesuviana, Cumana, Circumflegrea): Connects Naples with Ercolano, Pompeii, Sorrento, and Pozzuoli.",
                        "Ferries & hydrofoils depart from Molo Beverello and Calata Porta di Massa."
                    ]
                )
            ]
        ),
        Procedure(
            id: "metro-buses-funiculars",
            title: "Metro, buses, and funiculars",
            subtitle: "Getting around Naples daily",
            category: .transportation,
            iconName: "bus.fill",
            contentKind: .resource,
            shortDescription: "Practical guide to Naples Metro Linea 1, Linea 2, Linea 6, funiculars connecting the hills, and contactless Tap&Go ticketing.",
            applicability: .allStudents,
            infoSections: [
                ResourceSection(
                    id: "metro-1",
                    heading: "Everyday city transit tips",
                    body: "Naples combines underground metro lines with historic hillside funiculars.",
                    bulletPoints: [
                        "Metro Linea 1 (ANM) connects Garibaldi, Centro Storico, Toledo, Vomero, and Piscinola.",
                        "Metro Linea 2 (Trenitalia) runs east–west through Garibaldi, Cavour, Montesanto, Mergellina, and Campi Flegrei.",
                        "Four funiculars (Centrale, Chiaia, Montesanto, Mergellina) link Vomero and Posillipo with downtown.",
                        "Many ANM stations support Tap&Go contactless bank cards—always tap the same card in and out where required."
                    ]
                )
            ],
            relatedProcedureIDs: ["transport-pass"]
        )
    ]

    // MARK: - 4. Everyday Life

    private static let everydayLife: [Procedure] = [
        Procedure(
            id: "accommodation",
            title: "Accommodation",
            subtitle: "Finding & registering housing in Naples",
            category: .everydayLife,
            iconName: "house.fill",
            contentKind: .procedure,
            shortDescription: "Find safe student housing in Naples, review your rental contract, and verify contract registration.",
            applicability: .allStudents,
            estimatedCompletionTime: "1–4 weeks",
            steps: [
                ProcedureStep(
                    id: "accom-1",
                    order: 1,
                    title: "Research neighborhoods and student housing options",
                    description: "Compare commute times to your university campus across areas like Centro Storico, Vomero, Fuorigrotta, Chiaia, and San Giovanni.",
                    instructions: [
                        "Check university housing boards and reputable student housing portals.",
                        "Never wire deposits before viewing the apartment (in person or via verified video tour) and reviewing a written agreement."
                    ],
                    estimatedDuration: "3–7 days"
                ),
                ProcedureStep(
                    id: "accom-2",
                    order: 2,
                    title: "Review and sign your rental contract",
                    description: "Confirm rent, utilities (condominio, electricity, gas, Wi-Fi), deposit terms, and notice period in writing.",
                    instructions: [
                        "Ask for a standard student contract (Contratto transitorio per studenti universitari).",
                        "Confirm whether utilities are included or billed separately."
                    ],
                    requiredDocuments: ["Passport / ID", "Codice Fiscale", "University enrollment / acceptance"],
                    estimatedDuration: "1 hour"
                ),
                ProcedureStep(
                    id: "accom-3",
                    order: 3,
                    title: "Confirm contract registration (Agenzia delle Entrate)",
                    description: "Request a copy of the official registration receipt (Modello RLI), required for residence registration and scholarships.",
                    instructions: [
                        "Landlords are legally required to register leases lasting over 30 days.",
                        "Save a copy of the signed contract and registration receipt in your Wallet."
                    ],
                    requiredDocuments: ["Signed lease", "Registration receipt"],
                    estimatedDuration: "1–2 weeks"
                )
            ],
            relatedProcedureIDs: ["tax-code", "residence-registration"],
            producesDocumentTitle: "Rental Contract",
            producesDocumentCategory: .certificatesAndReceipts
        ),
        Procedure(
            id: "bank-account",
            title: "Opening a bank account",
            subtitle: "Conto corrente & Italian IBAN",
            category: .everydayLife,
            iconName: "creditcard",
            contentKind: .procedure,
            shortDescription: "Open a student-friendly Italian or European IBAN account for rent, scholarships, and everyday payments.",
            applicability: .optional,
            estimatedCompletionTime: "1–5 days",
            steps: [
                ProcedureStep(
                    id: "bank-1",
                    order: 1,
                    title: "Compare student bank accounts",
                    description: "Check whether you need an Italian IBAN (often helpful for local utilities or scholarships) and compare under-30 fee waivers.",
                    instructions: ["Compare traditional Italian banks with branches in Naples and digital accounts offering an IT IBAN."],
                    estimatedDuration: "30 min"
                ),
                ProcedureStep(
                    id: "bank-2",
                    order: 2,
                    title: "Prepare your identification documents",
                    description: "Gather your passport/ID, Codice Fiscale, proof of Naples address, and university enrollment.",
                    instructions: ["Non-EU students are usually asked for their Permesso di Soggiorno or postal receipt."],
                    requiredDocuments: ["Passport / ID", "Codice Fiscale", "Residence permit / receipt (if non-EU)", "Enrollment letter"],
                    estimatedDuration: "20 min"
                ),
                ProcedureStep(
                    id: "bank-3",
                    order: 3,
                    title: "Complete onboarding and activate your card",
                    description: "Apply online or at a branch, verify your identity, and activate mobile banking.",
                    instructions: ["Save your IBAN securely for rent payments and scholarship disbursements."],
                    estimatedDuration: "30–60 min"
                )
            ],
            prerequisiteProcedureIDs: ["tax-code"]
        ),
        Procedure(
            id: "sim-card",
            title: "Mobile phone and SIM card",
            subtitle: "Italian mobile number & data",
            category: .everydayLife,
            iconName: "simcard",
            contentKind: .procedure,
            shortDescription: "Get an Italian prepaid SIM or eSIM for affordable local data and receiving SMS codes from public offices and couriers.",
            applicability: .optional,
            estimatedCompletionTime: "30 minutes",
            steps: [
                ProcedureStep(
                    id: "sim-1",
                    order: 1,
                    title: "Check EU roaming vs local prepaid plan",
                    description: "EU SIMs work under Roam Like at Home for short stays, while long-term students benefit from a local Italian number.",
                    instructions: ["Compare prepaid offers and confirm whether your phone supports eSIM."],
                    estimatedDuration: "15 min"
                ),
                ProcedureStep(
                    id: "sim-2",
                    order: 2,
                    title: "Visit a carrier store or order online with ID",
                    description: "Italian law requires ID registration for every SIM card.",
                    instructions: ["Bring your passport/ID and Codice Fiscale to the carrier store."],
                    requiredDocuments: ["Passport / ID", "Codice Fiscale"],
                    estimatedDuration: "25 min"
                )
            ]
        ),
        Procedure(
            id: "healthcare-services",
            title: "Healthcare services",
            subtitle: "Pharmacies, Guardia Medica & hospitals",
            category: .everydayLife,
            iconName: "cross.vial",
            contentKind: .resource,
            shortDescription: "Know where to go in Naples for everyday prescriptions, after-hours medical care, and urgent emergencies.",
            applicability: .allStudents,
            infoSections: [
                ResourceSection(
                    id: "health-1",
                    heading: "Navigating healthcare in Naples",
                    body: "Use the appropriate service depending on urgency so you receive faster care.",
                    bulletPoints: [
                        "Pharmacies (Farmacia, marked by a green cross): First stop for minor symptoms and prescriptions; night-duty pharmacies rotate daily.",
                        "Family doctor (Medico di Base): For routine visits and specialist referrals once registered with ASL.",
                        "Emergency Room (Pronto Soccorso) or 112 / 118: For serious or life-threatening emergencies."
                    ]
                )
            ],
            relatedProcedureIDs: ["healthcare-registration", "health-card"]
        ),
        Procedure(
            id: "essential-local-services",
            title: "Essential local services",
            subtitle: "Post offices, tabaccherie, recycling & supermarkets",
            category: .everydayLife,
            iconName: "bag.fill",
            contentKind: .resource,
            shortDescription: "Everyday practical tips for living smoothly in Naples, from buying revenue stamps to sorting household waste.",
            applicability: .allStudents,
            infoSections: [
                ResourceSection(
                    id: "local-1",
                    heading: "Daily essentials in Italy",
                    body: "A few local institutions play a big role in everyday student life.",
                    bulletPoints: [
                        "Tabaccheria (marked with a 'T' sign): Sells bus tickets, revenue stamps (marche da bollo), and postal stamps.",
                        "Poste Italiane: Handles residence permit kits, parcels, and bill payments (download the Poste app to book queue tickets).",
                        "Recycling (Raccolta Differenziata): Check your building's pickup schedule for paper, plastic/metal, glass, organic, and general waste."
                    ]
                )
            ]
        ),
        Procedure(
            id: "emergency-contacts-guide",
            title: "Emergency contacts",
            subtitle: "Offline emergency numbers",
            category: .everydayLife,
            iconName: "phone.badge.waveform.fill",
            contentKind: .resource,
            shortDescription: "Essential emergency phone numbers in Italy, always available offline.",
            applicability: .allStudents,
            infoSections: [
                ResourceSection(
                    id: "emerg-1",
                    heading: "Official Italian Emergency Numbers",
                    body: "These numbers are free to call from any phone in Italy, even without credit.",
                    bulletPoints: [
                        "112 — Single European Emergency Number (Police, Ambulance, Fire)",
                        "118 — Medical Emergency / Ambulance",
                        "113 — State Police (Polizia di Stato)",
                        "115 — Fire Brigade (Vigili del Fuoco)"
                    ]
                )
            ],
            isDemonstrationContent: false
        )
    ]
}
