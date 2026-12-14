-- ============================================================================
-- Naples Journey — COMPLETE Seed Data for Supabase Free Tier
-- Contains 100% of the catalog:
--   • 26 Guides (Procedures, Resources, and Opportunities across all 4 categories)
--   • 41 Procedure Steps
--   • 5 Official Sources
--   • 20 Curated Naples Places (across all 8 Map categories)
--   • 8 Starter Community Posts + 6 Replies (across all 7 Community categories)
--
-- Safe to run on top of an existing database: uses ON CONFLICT (id) DO NOTHING
-- so any edits or extra steps you already created in Supabase are preserved!
-- ============================================================================

-- ============================================================================
-- 1. ALL 26 GUIDES (PROCEDURES, RESOURCES & OPPORTUNITIES)
-- ============================================================================

insert into public.procedures (
    id, title, subtitle, category, icon_name, content_kind, short_description,
    applicability, estimated_completion_time, default_due_offset_days,
    info_sections, relevant_place_ids, related_procedure_ids, prerequisite_procedure_ids,
    produces_document_title, produces_document_category, is_demonstration_content, display_order
) values
-- Legal Documents (8)
(
    'tax-code', 'Tax code', 'Codice fiscale', 'legal_documents', 'doc.text', 'procedure',
    'Obtain your Italian tax identification code (Codice Fiscale), needed for university enrollment, rental contracts, SIM cards, and banking.',
    'allStudents', '1–5 business days', 5,
    '[]'::jsonb,
    array['place-agenzia-entrate-napoli'], array['university-enrollment', 'bank-account', 'residence-permit'], '{}',
    'Tax Code (Codice Fiscale)', 'personal', true, 10
),
(
    'residence-permit', 'Residence permit', 'Permesso di soggiorno', 'legal_documents', 'person.text.rectangle', 'procedure',
    'Non-EU students staying over 90 days must apply for a student residence permit within 8 working days of arrival in Italy.',
    'nonEUOnly', '4–12 weeks (initial submission within 8 working days)', 1,
    '[]'::jsonb,
    array['place-poste-napoli-centro', 'place-questura-napoli'], array['tax-code', 'healthcare-registration'], array['tax-code'],
    'Residence Permit (Permesso di Soggiorno)', 'personal', true, 20
),
(
    'identity-card', 'Identity card', 'Carta d''identità (CIE)', 'legal_documents', 'person.crop.rectangle', 'procedure',
    'Once officially registered as a resident in Naples, you can apply for an Italian Electronic Identity Card (CIE).',
    'optional', '2–4 weeks', null,
    '[]'::jsonb,
    '{}', '{}', array['residence-registration'],
    'Italian Identity Card (CIE)', 'personal', true, 30
),
(
    'health-card', 'Health card', 'Tessera sanitaria', 'legal_documents', 'cross.case', 'procedure',
    'Receive your Italian Health Card after registering with the regional National Health Service (SSN).',
    'optional', '2–6 weeks', null,
    '[]'::jsonb,
    '{}', '{}', array['healthcare-registration'],
    'Health Card (Tessera Sanitaria)', 'personal', true, 40
),
(
    'healthcare-registration', 'Healthcare registration', 'Iscrizione al SSN (ASL)', 'legal_documents', 'heart.text.square', 'procedure',
    'Register with the Italian National Health Service (SSN) via ASL Napoli to access a family doctor and public healthcare.',
    'nonEUOnly', '1–2 weeks', null,
    '[]'::jsonb,
    array['place-asl-napoli'], array['health-card'], array['tax-code'],
    null, null, true, 50
),
(
    'residence-registration', 'Residence registration', 'Iscrizione anagrafica', 'legal_documents', 'building.columns', 'procedure',
    'Register your official residence with Comune di Napoli if you are staying long-term (typically required for stays over 90 days for EU students).',
    'optional', '2–6 weeks', null,
    '[]'::jsonb,
    '{}', '{}', array['tax-code', 'accommodation'],
    null, null, true, 60
),
(
    'student-visa-guidance', 'Student visa guidance', 'Visto per studio (Type D)', 'legal_documents', 'airplane.departure', 'resource',
    'Overview of Italian Type D national student visas for non-EU citizens coming to study in Naples.',
    'nonEUOnly', null, null,
    '[
      {
        "id": "visa-sec-1",
        "heading": "Who needs a student visa?",
        "body": "Citizens of non-EU/EEA/Switzerland countries studying in Italy for more than 90 days generally require a Type D National Study Visa issued before arrival.",
        "bulletPoints": [
          "Apply through the Italian Embassy or Consulate in your country of residence.",
          "Pre-enrollment for Italian universities is typically completed via the Universitaly portal.",
          "Keep copies of all visa documents—you will need them again for your Permesso di Soggiorno in Naples."
        ]
      },
      {
        "id": "visa-sec-2",
        "heading": "Typical documents requested (demonstration overview)",
        "body": "Requirements vary by consulate; always verify the exact checklist on your local Italian consulate website.",
        "bulletPoints": [
          "Valid passport and visa application form",
          "University admission or Universitaly pre-enrollment summary",
          "Proof of accommodation and sufficient financial means",
          "Valid health insurance coverage"
        ]
      }
    ]'::jsonb,
    '{}', array['residence-permit'], '{}',
    null, null, true, 70
),
(
    'spid-digital-identity', 'SPID and digital identity', 'Identità digitale', 'legal_documents', 'key.fill', 'resource',
    'Learn how SPID and CIE enable access to Italian public administration portals, scholarships, and healthcare online.',
    'allStudents', null, null,
    '[
      {
        "id": "spid-sec-1",
        "heading": "What is SPID?",
        "body": "SPID (Sistema Pubblico di Identità Digitale) is Italy''s unified login for public services such as INPS, regional scholarship portals, and healthcare records.",
        "bulletPoints": [
          "Requires a Codice Fiscale, an Italian identity document (or residence permit depending on provider), email, and mobile number.",
          "If you have an Italian CIE (Electronic Identity Card), you can also log in using the CieID app."
        ]
      }
    ]'::jsonb,
    '{}', array['tax-code', 'identity-card'], '{}',
    null, null, true, 80
),

-- University (8)
(
    'university-enrollment', 'University enrollment', 'Immatricolazione / Registration', 'university', 'graduationcap', 'procedure',
    'Complete your official enrollment or Erasmus check-in at your Naples university to activate your student credentials and badge.',
    'allStudents', '1–2 weeks', 10,
    '[]'::jsonb,
    array['place-federico-ii'], array['tax-code', 'scholarship-application', 'transport-pass'], array['tax-code'],
    'University Enrollment Certificate', 'university', true, 90
),
(
    'scholarship-application', 'Scholarship application', 'Borsa di studio (ADISURC)', 'university', 'rosette', 'procedure',
    'Apply for regional right-to-study scholarships (ADISURC Campania) or merit grants to support tuition, housing, and meals.',
    'degreeSeekingOnly', '1–3 weeks', 3,
    '[]'::jsonb,
    '{}', array['university-enrollment', 'student-benefits'], array['isee-parificato'],
    'Scholarship Application Receipt', 'university', true, 100
),
(
    'isee-parificato', 'ISEE / ISEE Parificato', 'Economic assessment for tuition & aid', 'university', 'chart.bar.doc.horizontal', 'procedure',
    'Obtain an ISEE Universitario or ISEE Parificato through a CAF office to calculate reduced tuition fees and scholarship eligibility.',
    'degreeSeekingOnly', '1–3 weeks', null,
    '[]'::jsonb,
    '{}', array['scholarship-application'], array['tax-code'],
    null, null, true, 110
),
(
    'student-benefits', 'Student benefits', 'Canteens, museums & discounts', 'university', 'sparkles', 'opportunity',
    'Explore subsidized university canteens (mense), cultural discounts, software licenses, and sports facilities available to students in Naples.',
    'allStudents', null, null,
    '[
      {
        "id": "ben-1",
        "heading": "Campus & City Perks",
        "body": "Your student badge unlocks practical savings across Naples.",
        "bulletPoints": [
          "Subsidized meals at regional university canteens (Mensa universitaria).",
          "Reduced or free entry at many museums and archaeological sites for EU/eligible students under 25.",
          "University-provided software licenses, Wi-Fi (eduroam), and library access.",
          "Discounted gym and sports center memberships through CUS Napoli."
        ]
      }
    ]'::jsonb,
    '{}', array['university-enrollment', 'student-transport-discounts'], '{}',
    null, null, true, 120
),
(
    'part-time-work', 'Part-time work opportunities', '150/200-hour campus collaborations & jobs', 'university', 'briefcase', 'opportunity',
    'Understand student work rules in Italy and university part-time collaboration calls (collaborazioni studentesche).',
    'allStudents', null, null,
    '[
      {
        "id": "work-1",
        "heading": "Key guidelines for international students",
        "body": "Both on-campus collaborations and off-campus part-time roles can help support your studies.",
        "bulletPoints": [
          "Non-EU student residence permits typically allow part-time work up to 20 hours per week (within an annual cap—verify current law).",
          "Check your university''s annual ''Collaborazioni Studentesche'' calls for paid library, lab, or welcome-desk hours.",
          "You will need a Codice Fiscale and an Italian/SEPA bank account to receive payments."
        ]
      }
    ]'::jsonb,
    '{}', array['tax-code', 'bank-account'], '{}',
    null, null, true, 130
),
(
    'placement-tests', 'Placement tests', 'TOLC & Italian language assessments', 'university', 'checklist', 'resource',
    'Information on university entry tests (TOLC) and free or discounted Italian language placement courses for international students.',
    'allStudents', null, null,
    '[
      {
        "id": "place-1",
        "heading": "Language & Entry Assessments",
        "body": "Most Naples universities offer Italian language centers (CLA) with placement tests at the start of each semester.",
        "bulletPoints": [
          "Check your university''s Centro Linguistico di Ateneo (CLA) registration dates early.",
          "Degree-seeking applicants should verify TOLC or department entry test schedules via CISIA."
        ]
      }
    ]'::jsonb,
    '{}', '{}', '{}',
    null, null, true, 140
),
(
    'university-services', 'University services', 'Libraries, counseling, Wi-Fi & tutoring', 'university', 'books.vertical', 'resource',
    'Overview of core campus services including eduroam Wi-Fi, study halls, tutoring, and psychological support desks.',
    'allStudents', null, null,
    '[
      {
        "id": "uniserv-1",
        "heading": "Essential campus services",
        "body": "Take advantage of student support services available across Naples universities.",
        "bulletPoints": [
          "eduroam Wi-Fi works across departments and partner European institutions.",
          "Department libraries offer quiet study spaces and digital journal access.",
          "International offices and peer tutors help with course registration and exam booking."
        ]
      }
    ]'::jsonb,
    '{}', '{}', '{}',
    null, null, true, 150
),
(
    'student-associations', 'Student associations', 'ESN Napoli, cultural clubs & language exchanges', 'university', 'person.3', 'opportunity',
    'Meet local and international students through Erasmus Student Network (ESN) chapters, tandem language nights, and university clubs.',
    'allStudents', null, null,
    '[
      {
        "id": "assoc-1",
        "heading": "Getting involved in Naples",
        "body": "Joining a student group is one of the fastest ways to make friends and discover the city.",
        "bulletPoints": [
          "ESN Napoli organizes welcome weeks, day trips, and language exchanges.",
          "Department clubs host cultural nights, sports tournaments, and study groups.",
          "Use the Community tab to discover student recommendations and upcoming events."
        ]
      }
    ]'::jsonb,
    '{}', '{}', '{}',
    null, null, true, 160
),

-- Transportation (4)
(
    'transport-pass', 'Transport pass', 'Abbonamento UnicoCampania / ANM', 'transportation', 'tram.fill', 'procedure',
    'Set up your monthly or annual public transport subscription for Naples metro, buses, funiculars, and regional rail.',
    'allStudents', '1–3 days', 7,
    '[]'::jsonb,
    array['place-garibaldi-station'], array['student-transport-discounts', 'metro-buses-funiculars'], '{}',
    'Naples Transport Pass', 'transportation', true, 170
),
(
    'student-transport-discounts', 'Student transport discounts', 'Campania regional student pass', 'transportation', 'percent', 'opportunity',
    'Campania frequently offers discounted or subsidized annual transport passes for eligible students under 26 with an ISEE within limits.',
    'allStudents', null, null,
    '[
      {
        "id": "trdisc-1",
        "heading": "Who may qualify?",
        "body": "Eligibility depends on annual regional funding rules, residency, age, and ISEE thresholds.",
        "bulletPoints": [
          "Check the official UnicoCampania student portal each autumn before the window closes.",
          "Keep your enrollment certificate and ISEE ready if applying for regional subsidies."
        ]
      }
    ]'::jsonb,
    '{}', array['transport-pass', 'isee-parificato'], '{}',
    null, null, true, 180
),
(
    'regional-transportation', 'Regional transportation', 'Trains, ferries & Campania connections', 'transportation', 'train.side.front.car', 'resource',
    'Navigate regional connections from Naples to Pompeii, Sorrento, Caserta, Salerno, and the islands (Capri, Ischia, Procida).',
    'allStudents', null, null,
    '[
      {
        "id": "reg-1",
        "heading": "Main regional operators",
        "body": "Different operators serve different lines around the Bay of Naples.",
        "bulletPoints": [
          "Trenitalia: Regional and high-speed trains from Napoli Centrale (Piazza Garibaldi).",
          "EAV (Circumvesuviana, Cumana, Circumflegrea): Connects Naples with Ercolano, Pompeii, Sorrento, and Pozzuoli.",
          "Ferries & hydrofoils depart from Molo Beverello and Calata Porta di Massa."
        ]
      }
    ]'::jsonb,
    '{}', '{}', '{}',
    null, null, true, 190
),
(
    'metro-buses-funiculars', 'Metro, buses, and funiculars', 'Getting around Naples daily', 'transportation', 'bus.fill', 'resource',
    'Practical guide to Naples Metro Linea 1, Linea 2, Linea 6, funiculars connecting the hills, and contactless Tap&Go ticketing.',
    'allStudents', null, null,
    '[
      {
        "id": "metro-1",
        "heading": "Everyday city transit tips",
        "body": "Naples combines underground metro lines with historic hillside funiculars.",
        "bulletPoints": [
          "Metro Linea 1 (ANM) connects Garibaldi, Centro Storico, Toledo, Vomero, and Piscinola.",
          "Metro Linea 2 (Trenitalia) runs east–west through Garibaldi, Cavour, Montesanto, Mergellina, and Campi Flegrei.",
          "Four funiculars (Centrale, Chiaia, Montesanto, Mergellina) link Vomero and Posillipo with downtown.",
          "Many ANM stations support Tap&Go contactless bank cards—always tap the same card in and out where required."
        ]
      }
    ]'::jsonb,
    '{}', array['transport-pass'], '{}',
    null, null, true, 200
),

-- Everyday Life (6)
(
    'accommodation', 'Accommodation', 'Finding & registering housing in Naples', 'everyday_life', 'house.fill', 'procedure',
    'Find safe student housing in Naples, review your rental contract, and verify contract registration.',
    'allStudents', '1–4 weeks', null,
    '[]'::jsonb,
    '{}', array['tax-code', 'residence-registration'], '{}',
    'Rental Contract', 'certificates_and_receipts', true, 210
),
(
    'bank-account', 'Opening a bank account', 'Conto corrente & Italian IBAN', 'everyday_life', 'creditcard', 'procedure',
    'Open a student-friendly Italian or European IBAN account for rent, scholarships, and everyday payments.',
    'optional', '1–5 days', null,
    '[]'::jsonb,
    '{}', '{}', array['tax-code'],
    null, null, true, 220
),
(
    'sim-card', 'Mobile phone and SIM card', 'Italian mobile number & data', 'everyday_life', 'simcard', 'procedure',
    'Get an Italian prepaid SIM or eSIM for affordable local data and receiving SMS codes from public offices and couriers.',
    'optional', '30 minutes', null,
    '[]'::jsonb,
    '{}', '{}', '{}',
    null, null, true, 230
),
(
    'healthcare-services', 'Healthcare services', 'Pharmacies, Guardia Medica & hospitals', 'everyday_life', 'cross.vial', 'resource',
    'Know where to go in Naples for everyday prescriptions, after-hours medical care, and urgent emergencies.',
    'allStudents', null, null,
    '[
      {
        "id": "health-1",
        "heading": "Navigating healthcare in Naples",
        "body": "Use the appropriate service depending on urgency so you receive faster care.",
        "bulletPoints": [
          "Pharmacies (Farmacia, marked by a green cross): First stop for minor symptoms and prescriptions; night-duty pharmacies rotate daily.",
          "Family doctor (Medico di Base): For routine visits and specialist referrals once registered with ASL.",
          "Emergency Room (Pronto Soccorso) or 112 / 118: For serious or life-threatening emergencies."
        ]
      }
    ]'::jsonb,
    '{}', array['healthcare-registration', 'health-card'], '{}',
    null, null, true, 240
),
(
    'essential-local-services', 'Essential local services', 'Post offices, tabaccherie, recycling & supermarkets', 'everyday_life', 'bag.fill', 'resource',
    'Everyday practical tips for living smoothly in Naples, from buying revenue stamps to sorting household waste.',
    'allStudents', null, null,
    '[
      {
        "id": "local-1",
        "heading": "Daily essentials in Italy",
        "body": "A few local institutions play a big role in everyday student life.",
        "bulletPoints": [
          "Tabaccheria (marked with a ''T'' sign): Sells bus tickets, revenue stamps (marche da bollo), and postal stamps.",
          "Poste Italiane: Handles residence permit kits, parcels, and bill payments (download the Poste app to book queue tickets).",
          "Recycling (Raccolta Differenziata): Check your building''s pickup schedule for paper, plastic/metal, glass, organic, and general waste."
        ]
      }
    ]'::jsonb,
    '{}', '{}', '{}',
    null, null, true, 250
),
(
    'emergency-contacts-guide', 'Emergency contacts', 'Offline emergency numbers', 'everyday_life', 'phone.badge.waveform.fill', 'resource',
    'Essential emergency phone numbers in Italy, always available offline.',
    'allStudents', null, null,
    '[
      {
        "id": "emerg-1",
        "heading": "Official Italian Emergency Numbers",
        "body": "These numbers are free to call from any phone in Italy, even without credit.",
        "bulletPoints": [
          "112 — Single European Emergency Number (Police, Ambulance, Fire)",
          "118 — Medical Emergency / Ambulance",
          "113 — State Police (Polizia di Stato)",
          "115 — Fire Brigade (Vigili del Fuoco)"
        ]
      }
    ]'::jsonb,
    '{}', '{}', '{}',
    null, null, false, 260
)
on conflict (id) do nothing;

-- ============================================================================
-- 2. ALL 41 PROCEDURE STEPS
-- ============================================================================

insert into public.procedure_steps (
    id, procedure_id, step_order, title, description, instructions, required_documents,
    estimated_duration, cost, official_website_url, official_website_label, place_id, location_hint, deadline_hint
) values
-- Tax code (4)
(
    'tax-code-1', 'tax-code', 1, 'Check the requirements',
    'Verify whether you can apply through your university welcome desk, Italian consulate before departure, or Agenzia delle Entrate in Naples.',
    array['Confirm whether your university offers an institutional Codice Fiscale request service for incoming students.', 'Download Form AA4/8 (Domanda di attribuzione del codice fiscale) from the official Agenzia delle Entrate website.', 'Note that EU students can apply with a valid national ID or passport, while non-EU students typically present a passport and visa.'],
    array['Valid passport or EU national ID', 'University admission or invitation letter'],
    '15 min', 'Free', 'https://www.agenziaentrate.gov.it', 'Agenzia delle Entrate',
    'place-agenzia-entrate-napoli', 'Agenzia delle Entrate — Naples territorial office (demo)', null
),
(
    'tax-code-2', 'tax-code', 2, 'Collect the required documents',
    'Prepare printed copies of your identification, completed AA4/8 form, and proof of study in Naples.',
    array['Complete and sign Form AA4/8 accurately using your exact passport name and birth details.', 'Make clear photocopies of your passport photo page (and student visa page, if applicable).', 'Bring your university acceptance or Erasmus confirmation letter.'],
    array['Completed Form AA4/8', 'Photocopy of passport / ID', 'University acceptance letter'],
    '20 min', 'Free', null, null, null, null, null
),
(
    'tax-code-3', 'tax-code', 3, 'Submit the application',
    'Book an appointment or visit the designated tax office (or submit via your university international desk).',
    array['Book an appointment online via Agenzia delle Entrate or check walk-in availability.', 'Bring both originals and photocopies of all documents.', 'Ask for a stamped certificate confirming your assigned alphanumeric code.'],
    array['Original passport / ID', 'Signed Form AA4/8 and copies'],
    '45–60 min', 'Free', null, null, 'place-agenzia-entrate-napoli', 'Agenzia delle Entrate — Naples office (demo)', null
),
(
    'tax-code-4', 'tax-code', 4, 'Receive and store your tax code',
    'Keep the official paper certificate safe and save a digital copy in your Wallet for quick reference.',
    array['Double-check the spelling of your name, date of birth, and country of birth on the certificate.', 'Save a copy in the Wallet tab so you have it ready for housing, banking, and healthcare.'],
    array['Official Codice Fiscale certificate'],
    '10 min', 'Free', null, null, null, null, null
),

-- Residence permit (5)
(
    'res-permit-1', 'residence-permit', 1, 'Pick up the postal kit (Kit Postale)',
    'Collect the yellow-stripe residence permit application kit from an authorized Poste Italiane office (Sportello Amico).',
    array['Visit a Poste Italiane branch with a Sportello Amico counter.', 'Request the ''Kit per il permesso di soggiorno'' — the kit itself is free.'],
    array['Passport'], '20 min', 'Free kit', null, null, 'place-poste-napoli-centro', 'Poste Italiane — Sportello Amico (demo)', null
),
(
    'res-permit-2', 'residence-permit', 2, 'Complete the application and gather documents',
    'Fill out Modulo 1 inside the kit, buy the revenue stamp (marca da bollo), and attach required photocopies.',
    array['Purchase a €16 revenue stamp (marca da bollo) at a tobacco shop (Tabaccheria).', 'Include copies of your passport pages, student visa, university enrollment certificate, proof of health insurance, and financial means.', 'Do not seal the envelope before visiting the post office counter.'],
    array['Completed Modulo 1', '€16 Marca da bollo', 'Passport & visa copies', 'Health insurance policy', 'University enrollment letter'],
    '60 min', '€16 stamp + permit & postal fees (verify current rates)', null, null, null, null, null
),
(
    'res-permit-3', 'residence-permit', 3, 'Submit the kit at Poste Italiane',
    'Pay the postal bulletin fees and receive your official postal receipt (Ricevuta) with your Questura appointment date.',
    array['Present the unsealed kit and original passport at the Sportello Amico counter.', 'Pay the postal fee and electronic permit fee.', 'Keep your Ricevuta safely — it serves as temporary proof of your application.'],
    array['Unsealed Kit Postale', 'Original passport'], '45 min', null, null, null, 'place-poste-napoli-centro', 'Poste Italiane — Sportello Amico (demo)', 'Within 8 working days of arrival'
),
(
    'res-permit-4', 'residence-permit', 4, 'Attend your Questura fingerprinting appointment',
    'Go to the Naples Immigration Office (Questura) on your assigned date with original documents and passport photos.',
    array['Bring your postal receipt, original passport, 4 passport-sized photos, and originals of all submitted documents.', 'After this appointment, you can mark this procedure as ''Waiting for approval'' until SMS pickup notification arrives.'],
    array['Postal receipt (Ricevuta)', '4 passport photos', 'Original supporting documents'], '1–3 hours', null, null, null, 'place-questura-napoli', 'Questura di Napoli — Ufficio Immigrazione (demo)', null
),
(
    'res-permit-5', 'residence-permit', 5, 'Collect your electronic Permesso di Soggiorno card',
    'Return to the designated Questura office once notified to collect your card.',
    array['Check your application status online using your postal receipt code.', 'Collect your card and record its expiration date in Wallet to receive renewal reminders.'],
    array['Passport', 'Postal receipt (Ricevuta)'], '30–60 min', null, null, null, null, null, null
),

-- Identity card (3)
(
    'id-card-1', 'identity-card', 1, 'Confirm municipal residence registration',
    'Ensure your Anagrafe residence registration in Naples is finalized before booking a CIE appointment.',
    array['Confirm you have your residency confirmation from Comune di Napoli.'],
    array['Residency confirmation', 'Passport / Permit of stay'], '15 min', null, null, null, null, null, null
),
(
    'id-card-2', 'identity-card', 2, 'Book an appointment at Comune di Napoli',
    'Reserve a CIE appointment through the national booking portal.',
    array['Use the official Prenotazione CIE portal to choose a municipal office in Naples.'],
    array['Codice Fiscale', 'Passport photo'], '15 min', null, 'https://www.prenotazionicie.interno.gov.it', 'Prenotazione CIE', null, null, null
),
(
    'id-card-3', 'identity-card', 3, 'Attend appointment and receive your CIE',
    'Complete biometric registration and pay the municipal issuance fee.',
    array['Attend in person with original documents and choose home delivery or office pickup.'],
    array['Original passport / residence permit', 'Codice Fiscale', '1 passport photo'], '30 min', 'Approx. €22 (verify current municipal fee)', null, null, null, null, null
),

-- Health card (3)
(
    'health-card-1', 'health-card', 1, 'Complete regional healthcare registration',
    'Register with ASL Napoli first so your health card can be issued automatically.',
    array['Complete ASL registration and obtain your temporary paper health certificate.'],
    array['ASL registration certificate'], '20 min', null, null, null, null, null, null
),
(
    'health-card-2', 'health-card', 2, 'Verify your mailing address',
    'Confirm your current Naples address so the physical card reaches you.',
    array['Double-check the residential address listed on your ASL and Agenzia delle Entrate records.'],
    '{}', '10 min', null, null, null, null, null, null
),
(
    'health-card-3', 'health-card', 3, 'Receive and store your Tessera Sanitaria',
    'Keep the card with you for doctor visits and pharmacies.',
    array['Once delivered, record the card expiration date in Wallet.'],
    '{}', '5 min', null, null, null, null, null, null
),

-- Healthcare registration (3)
(
    'ssn-1', 'healthcare-registration', 1, 'Check your eligibility (EHIC vs voluntary SSN)',
    'EU students may use their European Health Insurance Card (EHIC); non-EU students can opt for voluntary SSN enrollment.',
    array['Verify whether your home insurance or EHIC covers your stay.', 'If opting into voluntary SSN as a student, verify the current annual contribution rate for Campania.'],
    '{}', '20 min', null, null, null, null, null, null
),
(
    'ssn-2', 'healthcare-registration', 2, 'Pay the annual student SSN contribution (if applicable)',
    'Complete the F24 payment for voluntary student registration.',
    array['Verify the latest official regional student contribution amount before paying via F24.'],
    array['Codice Fiscale'], '20 min', null, null, null, null, null, null
),
(
    'ssn-3', 'healthcare-registration', 3, 'Register at your local ASL Napoli district office',
    'Submit your documentation and choose a general practitioner (Medico di Base).',
    array['Bring your passport, residence permit/receipt, Codice Fiscale, university enrollment, and payment receipt.', 'Select a general practitioner near your accommodation.'],
    array['Passport', 'Residence permit or receipt', 'Codice Fiscale', 'University enrollment'], '45 min', null, null, null, 'place-asl-napoli', 'ASL Napoli 1 Centro district office (demo)', null
),

-- Residence registration (3)
(
    'anagrafe-1', 'residence-registration', 1, 'Prepare lease and identification documents',
    'Ensure you have a registered rental contract (contratto registrato) or host declaration.',
    array['Gather your registered lease, passport/ID, Codice Fiscale, and health insurance proof.'],
    array['Registered rental contract', 'Passport / ID', 'Codice Fiscale'], '30 min', null, null, null, null, null, null
),
(
    'anagrafe-2', 'residence-registration', 2, 'Submit declaration to Comune di Napoli',
    'Submit your residency application online (ANPR) or at the local Municipalità office.',
    array['Complete the Dichiarazione di Residenza form and keep your submission confirmation.'],
    '{}', '30 min', null, null, null, null, null, null
),
(
    'anagrafe-3', 'residence-registration', 3, 'Complete residence verification',
    'Municipal police may visit your address to confirm you live there.',
    array['Ensure your surname is visible on the doorbell/mailbox during verification.'],
    '{}', 'Up to 45 days', null, null, null, null, null, null
),

-- University enrollment (3)
(
    'uni-enroll-1', 'university-enrollment', 1, 'Activate your university online portal',
    'Create or verify your student portal account (e.g., Segrepass / Esse3 depending on your university) and upload required identity files.',
    array['Check your admission email for portal activation credentials.', 'Upload your passport/ID, Codice Fiscale, and learning agreement or academic transcripts.'],
    array['Passport / ID', 'Codice Fiscale', 'Admission letter / Learning Agreement'], '30 min', null, null, null, null, null, null
),
(
    'uni-enroll-2', 'university-enrollment', 2, 'Verify documents at the International Student Office',
    'Check in with your university''s International Relations or Segreteria Studenti office to validate your arrival.',
    array['Book a check-in appointment if required by your department.', 'Have your Certificate of Arrival stamped (for exchange students) or finalize tuition installment registration (for degree students).'],
    array['Original passport / ID', 'Arrival certificate or admission documents'], '45 min', null, null, null, 'place-federico-ii', 'University Student Secretariat / International Office (demo)', null
),
(
    'uni-enroll-3', 'university-enrollment', 3, 'Receive your student ID (Matricola) & enrollment certificate',
    'Download your enrollment certificate and collect your student card for library, canteen, and transport discounts.',
    array['Download the official enrollment PDF from your student portal.', 'Save your enrollment certificate in the Wallet tab.'],
    array['Enrollment confirmation'], '15 min', null, null, null, null, null, null
),

-- Scholarship application (3)
(
    'scholar-1', 'scholarship-application', 1, 'Review the annual ADISURC call (Bando)',
    'Check eligibility rules, credit requirements, and submission deadlines for the current academic year.',
    array['Read the official ADISURC Campania scholarship call carefully.', 'Note separate deadlines for first-year students vs returning students.'],
    '{}', '30 min', null, 'https://www.adisurcampania.it', 'ADISURC Campania', null, null, null
),
(
    'scholar-2', 'scholarship-application', 2, 'Prepare ISEE / ISEE Parificato documentation',
    'Obtain your economic equivalence calculation through a CAF office.',
    array['Complete the ISEE / ISEE Parificato guide before submitting your scholarship form.'],
    array['ISEE / ISEE Parificato certificate'], '1–2 weeks', null, null, null, null, null, null
),
(
    'scholar-3', 'scholarship-application', 3, 'Submit the online application before the deadline',
    'Complete all sections on the regional scholarship portal and download the submission receipt.',
    array['Verify all bank IBAN and university details.', 'Mark this procedure as ''Waiting for approval'' once submitted until provisional and final rankings are published.'],
    array['Digital credentials', 'ISEE certificate', 'University enrollment'], '45 min', null, null, null, null, null, null
),

-- ISEE / ISEE Parificato (3)
(
    'isee-1', 'isee-parificato', 1, 'Collect family income and property documents',
    'Gather officially translated and legalized family composition, income, and asset statements from your home country.',
    array['Check which reference calendar year is required by your university.', 'Verify whether apostille or consular legalization is required for your country.'],
    array['Family composition certificate', 'Income statements', 'Property/bank balance statements'], '1–2 weeks', null, null, null, null, null, null
),
(
    'isee-2', 'isee-parificato', 2, 'Book a CAF appointment in Naples',
    'Visit an authorized CAF (Centro di Assistenza Fiscale) affiliated with your university.',
    array['Bring originals, translations, passport, and Codice Fiscale to the CAF office.'],
    array['Translated financial docs', 'Codice Fiscale', 'Passport'], '45 min', 'Often free via university-affiliated CAF', null, null, null, null, null
),
(
    'isee-3', 'isee-parificato', 3, 'Upload the ISEE certificate to your university portal',
    'Submit the resulting certificate so tuition fees and scholarship bands update accordingly.',
    array['Confirm the portal displays your calculated ISEE value before the tuition deadline.'],
    '{}', '15 min', null, null, null, null, null, null
),

-- Transport pass (3)
(
    'trans-1', 'transport-pass', 1, 'Choose the right pass type',
    'Decide between an urban Naples pass (ANM / Unico Napoli) or a regional UnicoCampania pass if you commute from nearby towns.',
    array['Check which lines you use daily: Metro Linea 1 & 6 (ANM), Linea 2 (Trenitalia), Circumvesuviana/Cumana (EAV), buses, and funiculars.', 'Check if you qualify for regional student transport subsidies.'],
    '{}', '15 min', null, 'https://www.unicocampania.it', 'UnicoCampania', null, null, null
),
(
    'trans-2', 'transport-pass', 2, 'Register on the UnicoCampania app or ticket desk',
    'Create your passenger profile with a photo and student verification to issue a digital or smartcard pass.',
    array['Upload a clear passport-style photo and your Codice Fiscale.', 'Alternatively visit an ANM / UnicoCampania ticket office at major stations (e.g., Piazza Garibaldi or Toledo).'],
    array['ID / Passport', 'Codice Fiscale', 'Digital photo', 'Enrollment certificate (for student rate)'], '20 min', null, null, null, 'place-garibaldi-station', 'Piazza Garibaldi / Stazione Centrale transport hub (demo)', null
),
(
    'trans-3', 'transport-pass', 3, 'Activate your pass and set a renewal reminder',
    'Purchase your monthly or annual pass and save its expiration date in Wallet.',
    array['Remember to validate tickets/passes at station gates or bus readers.', 'Add the pass expiration date in Wallet so you get notified before it expires.'],
    '{}', '10 min', null, null, null, null, null, null
),

-- Accommodation (3)
(
    'accom-1', 'accommodation', 1, 'Research neighborhoods and student housing options',
    'Compare commute times to your university campus across areas like Centro Storico, Vomero, Fuorigrotta, Chiaia, and San Giovanni.',
    array['Check university housing boards and reputable student housing portals.', 'Never wire deposits before viewing the apartment (in person or via verified video tour) and reviewing a written agreement.'],
    '{}', '3–7 days', null, null, null, null, null, null
),
(
    'accom-2', 'accommodation', 2, 'Review and sign your rental contract',
    'Confirm rent, utilities (condominio, electricity, gas, Wi-Fi), deposit terms, and notice period in writing.',
    array['Ask for a standard student contract (Contratto transitorio per studenti universitari).', 'Confirm whether utilities are included or billed separately.'],
    array['Passport / ID', 'Codice Fiscale', 'University enrollment / acceptance'], '1 hour', null, null, null, null, null, null
),
(
    'accom-3', 'accommodation', 3, 'Confirm contract registration (Agenzia delle Entrate)',
    'Request a copy of the official registration receipt (Modello RLI), required for residence registration and scholarships.',
    array['Landlords are legally required to register leases lasting over 30 days.', 'Save a copy of the signed contract and registration receipt in your Wallet.'],
    array['Signed lease', 'Registration receipt'], '1–2 weeks', null, null, null, null, null, null
),

-- Bank account (3)
(
    'bank-1', 'bank-account', 1, 'Compare student bank accounts',
    'Check whether you need an Italian IBAN (often helpful for local utilities or scholarships) and compare under-30 fee waivers.',
    array['Compare traditional Italian banks with branches in Naples and digital accounts offering an IT IBAN.'],
    '{}', '30 min', null, null, null, null, null, null
),
(
    'bank-2', 'bank-account', 2, 'Prepare your identification documents',
    'Gather your passport/ID, Codice Fiscale, proof of Naples address, and university enrollment.',
    array['Non-EU students are usually asked for their Permesso di Soggiorno or postal receipt.'],
    array['Passport / ID', 'Codice Fiscale', 'Residence permit / receipt (if non-EU)', 'Enrollment letter'], '20 min', null, null, null, null, null, null
),
(
    'bank-3', 'bank-account', 3, 'Complete onboarding and activate your card',
    'Apply online or at a branch, verify your identity, and activate mobile banking.',
    array['Save your IBAN securely for rent payments and scholarship disbursements.'],
    '{}', '30–60 min', null, null, null, null, null, null
),

-- SIM card (2)
(
    'sim-1', 'sim-card', 1, 'Check EU roaming vs local prepaid plan',
    'EU SIMs work under Roam Like at Home for short stays, while long-term students benefit from a local Italian number.',
    array['Compare prepaid offers and confirm whether your phone supports eSIM.'],
    '{}', '15 min', null, null, null, null, null, null
),
(
    'sim-2', 'sim-card', 2, 'Visit a carrier store or order online with ID',
    'Italian law requires ID registration for every SIM card.',
    array['Bring your passport/ID and Codice Fiscale to the carrier store.'],
    array['Passport / ID', 'Codice Fiscale'], '25 min', null, null, null, null, null, null
)
on conflict (id) do nothing;

-- ============================================================================
-- 3. ALL 5 OFFICIAL SOURCES
-- ============================================================================

insert into public.official_sources (id, procedure_id, title, url, note) values
('src-ade', 'tax-code', 'Agenzia delle Entrate — Tax Code for Foreign Citizens', 'https://www.agenziaentrate.gov.it', 'Verify current appointment procedures and Form AA4/8 instructions.'),
('src-portale-immigrazione', 'residence-permit', 'Portale Immigrazione', 'https://www.portaleimmigrazione.it', 'Official portal for residence permit information and status tracking.'),
('src-vistoperitalia', 'student-visa-guidance', 'Visto per l''Italia — Ministry of Foreign Affairs', 'https://vistoperitalia.esteri.it', 'Official questionnaire to check visa requirements by nationality.'),
('src-spid', 'spid-digital-identity', 'SPID Official Portal', 'https://www.spid.gov.it', 'List of accredited identity providers and eligibility details.'),
('src-unico-stud', 'student-transport-discounts', 'UnicoCampania — Student Subscriptions', 'https://www.unicocampania.it', 'Verify current regional student eligibility rules and dates.')
on conflict (id) do nothing;

-- ============================================================================
-- 4. ALL 20 CURATED NAPLES PLACES (ALL 8 MAP CATEGORIES)
-- ============================================================================

insert into public.places (
    id, name, category, address, short_description, opening_hours, latitude, longitude, related_procedure_id, is_demonstration_content
) values
-- Public Offices (3)
('place-agenzia-entrate-napoli', 'Agenzia delle Entrate — Naples Area', 'publicOffices', 'Centro Direzionale / Naples (verify territorial office on portal)', 'Italian Revenue Agency offices handling Codice Fiscale (Tax Code) applications and rental contract registration.', null, 40.8576, 14.2815, 'tax-code', true),
('place-poste-napoli-centro', 'Poste Italiane — Piazza Matteotti Area', 'publicOffices', 'Piazza Matteotti, Napoli (check Sportello Amico availability)', 'Central post office area where authorized Sportello Amico counters distribute and accept Permesso di Soggiorno postal kits.', null, 40.8442, 14.2506, 'residence-permit', true),
('place-questura-napoli', 'Questura di Napoli — Immigration Area', 'publicOffices', 'Via Medina / Naples Immigration Office (verify assigned desk on receipt)', 'Provincial Police Headquarters and Immigration Office for residence permit fingerprinting appointments and card pickup.', null, 40.8424, 14.2528, 'residence-permit', true),

-- Universities (4)
('place-federico-ii', 'University of Naples Federico II', 'universities', 'Corso Umberto I, Napoli', 'Historic main rectorate and central student offices of Università degli Studi di Napoli Federico II.', null, 40.8473, 14.2577, 'university-enrollment', true),
('place-lorientale', 'University of Naples L''Orientale', 'universities', 'Palazzo Giusso / Piazza San Domenico Maggiore Area, Napoli', 'Historic center campuses specializing in languages, humanities, and international studies.', null, 40.8484, 14.2547, 'university-enrollment', true),
('place-parthenope', 'University of Naples Parthenope', 'universities', 'Via Ammiraglio Ferdinando Acton Area, Napoli', 'Waterfront main campus of Università degli Studi di Napoli Parthenope near Piazza Municipio.', null, 40.8371, 14.2535, 'university-enrollment', true),
('place-suor-orsola', 'University Suor Orsola Benincasa', 'universities', 'Corso Vittorio Emanuele Area, Napoli', 'Hillside historic monastery campus overlooking the Bay of Naples.', null, 40.8434, 14.2427, 'university-enrollment', true),

-- Transportation (3)
('place-garibaldi-station', 'Napoli Centrale & Piazza Garibaldi Hub', 'transportation', 'Piazza Garibaldi, Napoli', 'Primary railway station and interchange for Metro Linea 1, Metro Linea 2, Circumvesuviana, airport Alibus, and transport pass desks.', null, 40.8529, 14.2729, 'transport-pass', true),
('place-toledo-metro', 'Toledo Metro Station (Linea 1)', 'transportation', 'Via Toledo, Napoli', 'Central Metro Linea 1 art station connecting downtown shopping streets, universities, and Vomero.', null, 40.8427, 14.2489, 'metro-buses-funiculars', true),
('place-molo-beverello', 'Molo Beverello Ferry Terminal', 'transportation', 'Molo Beverello, Napoli', 'Main hydrofoil and ferry departure pier for Capri, Ischia, Procida, and Sorrento.', null, 40.8375, 14.2564, 'regional-transportation', true),

-- Healthcare (2)
('place-asl-napoli', 'ASL Napoli 1 Centro Area', 'healthcare', 'Centro Storico / Naples (check your assigned district office)', 'Local Health Authority offices for voluntary student SSN registration and selecting a family doctor (Medico di Base).', null, 40.8543, 14.2512, 'healthcare-registration', true),
('place-cardarelli-area', 'Zona Ospedaliera (Hospital District)', 'healthcare', 'Zona Ospedaliera / Policlinico Area, Napoli', 'Major Naples hospital district accessible via Metro Linea 1 (Policlinico station).', null, 40.8669, 14.2229, 'healthcare-services', true),

-- Restaurants & Cafés (2)
('place-piazza-bellini-cafes', 'Piazza Bellini Cafés & Study Spots', 'restaurantsAndCafes', 'Piazza Bellini, Centro Storico, Napoli', 'Popular student square lined with bookshop cafés, espresso bars, and informal evening hangouts.', null, 40.8501, 14.2519, null, true),
('place-via-tribunali-dining', 'Via dei Tribunali Food Quarter', 'restaurantsAndCafes', 'Via dei Tribunali, Centro Storico, Napoli', 'Historic street famous for affordable Neapolitan pizzerias, street food, and student-friendly trattorias.', null, 40.8511, 14.2582, null, true),

-- Entertainment (2)
('place-lungomare', 'Lungomare Caracciolo & Castel dell''Ovo', 'entertainment', 'Via Partenope / Lungomare, Napoli', 'Pedestrian waterfront promenade ideal for sunset walks, jogging, and meeting fellow students.', null, 40.8294, 14.2478, 'student-associations', true),
('place-mann-museum', 'Museo Archeologico Nazionale (MANN)', 'entertainment', 'Piazza Museo, Napoli', 'World-renowned archaeological museum housing Pompeii artifacts; check youth and student discount eligibility.', null, 40.8534, 14.2505, 'student-benefits', true),

-- Supermarkets & Essentials (2)
('place-pignasecca-market', 'Mercato della Pignasecca', 'supermarketsAndEssentials', 'Via Pignasecca, Montesanto, Napoli', 'Lively daily street market near Montesanto station offering fresh produce, bakeries, and everyday student groceries.', null, 40.8473, 14.2470, 'essential-local-services', true),
('place-vomero-essentials', 'Vomero Shopping & Essentials (Piazza Vanvitelli)', 'supermarketsAndEssentials', 'Piazza Vanvitelli, Vomero, Napoli', 'Residential hilltop neighborhood with supermarkets, pharmacies, mobile carrier stores, and banks.', null, 40.8442, 14.2314, 'sim-card', true),

-- Accommodation (2)
('place-fuorigrotta-housing', 'Fuorigrotta Student Area', 'accommodation', 'Fuorigrotta / Piazzale Tecchio Area, Napoli', 'Well-connected residential area popular with engineering and science students near Metro Linea 2 and Cumana.', null, 40.8256, 14.1932, 'accommodation', true),
('place-centro-storico-housing', 'Centro Storico Student District', 'accommodation', 'Spaccanapoli / Università Area, Napoli', 'Central neighborhood within walking distance of humanities campuses, libraries, and metro lines.', null, 40.8492, 14.2562, 'accommodation', true)
on conflict (id) do nothing;

-- ============================================================================
-- 5. ALL 8 STARTER COMMUNITY POSTS + 6 REPLIES (ALL 7 CATEGORIES)
-- ============================================================================

insert into public.community_posts (
    id, author_name, author_avatar_symbol, category, title, body_text, helpful_count, related_procedure_id
) values
(
    'seed-post-tax-code', 'Mateo R.', 'person.crop.circle.fill', 'documents',
    'Tip for getting your Codice Fiscale faster',
    'Before booking directly at Agenzia delle Entrate, check whether your university welcome office submits batch requests for Erasmus and international students. Mine got mine back in 4 days without queuing!',
    14, 'tax-code'
),
(
    'seed-post-residence-permit', 'Amina B.', 'person.crop.circle.fill', 'documents',
    'Don''t seal the Kit Postale envelope before Poste Italiane!',
    'Quick reminder for non-EU students applying for the Permesso di Soggiorno: the Sportello Amico clerk needs to check your passport and documents first, so keep the envelope open until they ask you to seal it.',
    19, 'residence-permit'
),
(
    'seed-post-enrollment', 'Chloé D.', 'person.crop.circle.fill', 'university',
    'Where to find quiet study halls near Corso Umberto?',
    'I just completed my university check-in and want to discover quiet libraries or study rooms with reliable eduroam Wi-Fi in the historic center. Any favorites?',
    9, 'university-enrollment'
),
(
    'seed-post-transport', 'Noah T.', 'person.crop.circle.fill', 'transportation',
    'Metro Linea 1 vs Linea 2 — quick student breakdown',
    'Took me a week to realize Linea 1 is run by ANM and Linea 2 is Trenitalia! If you commute between Fuorigrotta and Garibaldi, an integrated Unico pass covers both without buying separate tickets.',
    22, 'transport-pass'
),
(
    'seed-post-housing', 'Hanna W.', 'person.crop.circle.fill', 'housing',
    'Checklist before signing a Naples student room contract',
    'Always ask upfront whether condominio fees, electricity, and internet are included in the monthly rent, and confirm the landlord will register the contract with Agenzia delle Entrate.',
    16, 'accommodation'
),
(
    'seed-post-events', 'Lucas G.', 'person.crop.circle.fill', 'events',
    'Language exchange & welcome coffee this Friday (Demo Event)',
    'A few exchange students from Federico II and L''Orientale are meeting near Piazza Bellini at 18:00 to practice Italian and English together. Beginners completely welcome!',
    11, 'student-associations'
),
(
    'seed-post-social', 'Sofia L.', 'person.crop.circle.fill', 'socialLife',
    'Best sunset spots on a student budget',
    'Grab a takeaway pizza or sfogliatella and head to Lungomare Caracciolo or the panoramic terrace near Castel Sant''Elmo in Vomero—unbeatable views of Vesuvius at golden hour.',
    27, null
),
(
    'seed-post-general', 'Priya N.', 'person.crop.circle.fill', 'general',
    'What surprised you most in your first week in Naples?',
    'For me it was how friendly local shopkeepers are when you try even two words of Italian, plus learning that Tabaccherie sell almost everything from bus tickets to revenue stamps!',
    15, 'essential-local-services'
)
on conflict (id) do nothing;

insert into public.community_replies (
    id, post_id, author_name, author_avatar_symbol, body_text
) values
('seed-reply-1', 'seed-post-tax-code', 'Lina K.', 'person.crop.circle', 'Confirming this for Federico II—bring both a printed copy of Form AA4/8 and a clear photocopy of your passport photo page.'),
('seed-reply-2', 'seed-post-tax-code', 'Jonas M.', 'person.crop.circle', 'Super helpful, thank you! Having the Codice Fiscale early also made getting my Italian SIM much smoother.'),
('seed-reply-3', 'seed-post-residence-permit', 'Diego S.', 'person.crop.circle', 'Also remember to buy the €16 marca da bollo at a Tabaccheria before going to the post office—they don''t sell it at the postal counter.'),
('seed-reply-4', 'seed-post-enrollment', 'Sara V.', 'person.crop.circle', 'The humanities library near Via Porta di Massa is peaceful in the mornings, and Piazza Bellini cafés are great if you like background buzz.'),
('seed-reply-5', 'seed-post-transport', 'Elena P.', 'person.crop.circle', 'And don''t forget the funiculars up to Vomero! They save so much uphill walking.'),
('seed-reply-6', 'seed-post-events', 'Yuki H.', 'person.crop.circle', 'Count me in! Just arrived in Naples this week and would love to meet people.')
on conflict (id) do nothing;
