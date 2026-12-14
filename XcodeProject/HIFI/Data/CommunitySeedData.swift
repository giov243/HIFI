import Foundation
import SwiftData

/// Seeds initial locally stored demonstration community discussions across all 7 categories.
/// All sample posts are local to the device and clearly marked as demonstration content.
enum CommunitySeedData {
    @MainActor
    static func seedIfNeeded(existingPosts: [CommunityPost], context: ModelContext) {
        guard existingPosts.isEmpty else { return }

        let calendar = Calendar.current
        let now = Date.now

        let posts: [(CommunityPost, [(String, String, Int, String)])] = [
            (
                CommunityPost(
                    id: "demo-post-tax-code",
                    authorName: "Mateo R.",
                    authorAvatarSymbol: "person.crop.circle.fill",
                    publishedAt: calendar.date(byAdding: .hour, value: -5, to: now) ?? now,
                    category: .documents,
                    title: "Tip for getting your Codice Fiscale faster",
                    bodyText: "Before booking directly at Agenzia delle Entrate, check whether your university welcome office submits batch requests for Erasmus and international students. Mine got mine back in 4 days without queuing!",
                    helpfulCount: 14,
                    relatedProcedureID: "tax-code",
                    isLocalDemonstration: true
                ),
                [
                    ("Lina K.", "person.crop.circle", -3, "Confirming this for Federico II—bring both a printed copy of Form AA4/8 and a clear photocopy of your passport photo page."),
                    ("Jonas M.", "person.crop.circle", -1, "Super helpful, thank you! Having the Codice Fiscale early also made getting my Italian SIM much smoother.")
                ]
            ),
            (
                CommunityPost(
                    id: "demo-post-residence-permit",
                    authorName: "Amina B.",
                    authorAvatarSymbol: "person.crop.circle.fill",
                    publishedAt: calendar.date(byAdding: .day, value: -1, to: now) ?? now,
                    category: .documents,
                    title: "Don't seal the Kit Postale envelope before Poste Italiane!",
                    bodyText: "Quick reminder for non-EU students applying for the Permesso di Soggiorno: the Sportello Amico clerk needs to check your passport and documents first, so keep the envelope open until they ask you to seal it.",
                    helpfulCount: 19,
                    relatedProcedureID: "residence-permit",
                    isLocalDemonstration: true
                ),
                [
                    ("Diego S.", "person.crop.circle", -18, "Also remember to buy the €16 marca da bollo at a Tabaccheria before going to the post office—they don't sell it at the postal counter.")
                ]
            ),
            (
                CommunityPost(
                    id: "demo-post-enrollment",
                    authorName: "Chloé D.",
                    authorAvatarSymbol: "person.crop.circle.fill",
                    publishedAt: calendar.date(byAdding: .day, value: -2, to: now) ?? now,
                    category: .university,
                    title: "Where to find quiet study halls near Corso Umberto?",
                    bodyText: "I just completed my university check-in and want to discover quiet libraries or study rooms with reliable eduroam Wi-Fi in the historic center. Any favorites?",
                    helpfulCount: 9,
                    relatedProcedureID: "university-enrollment",
                    isLocalDemonstration: true
                ),
                [
                    ("Sara V.", "person.crop.circle", -36, "The humanities library near Via Porta di Massa is peaceful in the mornings, and Piazza Bellini cafés are great if you like background buzz.")
                ]
            ),
            (
                CommunityPost(
                    id: "demo-post-transport",
                    authorName: "Noah T.",
                    authorAvatarSymbol: "person.crop.circle.fill",
                    publishedAt: calendar.date(byAdding: .day, value: -3, to: now) ?? now,
                    category: .transportation,
                    title: "Metro Linea 1 vs Linea 2 — quick student breakdown",
                    bodyText: "Took me a week to realize Linea 1 is run by ANM and Linea 2 is Trenitalia! If you commute between Fuorigrotta and Garibaldi, an integrated Unico pass covers both without buying separate tickets.",
                    helpfulCount: 22,
                    relatedProcedureID: "transport-pass",
                    isLocalDemonstration: true
                ),
                [
                    ("Elena P.", "person.crop.circle", -50, "And don't forget the funiculars up to Vomero! They save so much uphill walking.")
                ]
            ),
            (
                CommunityPost(
                    id: "demo-post-housing",
                    authorName: "Hanna W.",
                    authorAvatarSymbol: "person.crop.circle.fill",
                    publishedAt: calendar.date(byAdding: .day, value: -4, to: now) ?? now,
                    category: .housing,
                    title: "Checklist before signing a Naples student room contract",
                    bodyText: "Always ask upfront whether condominio fees, electricity, and internet are included in the monthly rent, and confirm the landlord will register the contract with Agenzia delle Entrate.",
                    helpfulCount: 16,
                    relatedProcedureID: "accommodation",
                    isLocalDemonstration: true
                ),
                []
            ),
            (
                CommunityPost(
                    id: "demo-post-events",
                    authorName: "Lucas G.",
                    authorAvatarSymbol: "person.crop.circle.fill",
                    publishedAt: calendar.date(byAdding: .day, value: -2, to: now) ?? now,
                    category: .events,
                    title: "Language exchange & welcome coffee this Friday (Demo Event)",
                    bodyText: "A few exchange students from Federico II and L'Orientale are meeting near Piazza Bellini at 18:00 to practice Italian and English together. Beginners completely welcome!",
                    helpfulCount: 11,
                    relatedProcedureID: "student-associations",
                    isLocalDemonstration: true
                ),
                [
                    ("Yuki H.", "person.crop.circle", -20, "Count me in! Just arrived in Naples this week and would love to meet people.")
                ]
            ),
            (
                CommunityPost(
                    id: "demo-post-social",
                    authorName: "Sofia L.",
                    authorAvatarSymbol: "person.crop.circle.fill",
                    publishedAt: calendar.date(byAdding: .day, value: -5, to: now) ?? now,
                    category: .socialLife,
                    title: "Best sunset spots on a student budget",
                    bodyText: "Grab a takeaway pizza or sfogliatella and head to Lungomare Caracciolo or the panoramic terrace near Castel Sant'Elmo in Vomero—unbeatable views of Vesuvius at golden hour.",
                    helpfulCount: 27,
                    relatedProcedureID: nil,
                    isLocalDemonstration: true
                ),
                []
            ),
            (
                CommunityPost(
                    id: "demo-post-general",
                    authorName: "Priya N.",
                    authorAvatarSymbol: "person.crop.circle.fill",
                    publishedAt: calendar.date(byAdding: .day, value: -6, to: now) ?? now,
                    category: .general,
                    title: "What surprised you most in your first week in Naples?",
                    bodyText: "For me it was how friendly local shopkeepers are when you try even two words of Italian, plus learning that Tabaccherie sell almost everything from bus tickets to revenue stamps!",
                    helpfulCount: 15,
                    relatedProcedureID: "essential-local-services",
                    isLocalDemonstration: true
                ),
                []
            )
        ]

        for (post, replySpecs) in posts {
            context.insert(post)
            for (index, spec) in replySpecs.enumerated() {
                let replyDate = calendar.date(byAdding: .hour, value: spec.2, to: now) ?? now
                let reply = CommunityReply(
                    id: "\(post.id)-reply-\(index)",
                    authorName: spec.0,
                    authorAvatarSymbol: spec.1,
                    publishedAt: replyDate,
                    bodyText: spec.3,
                    post: post
                )
                context.insert(reply)
            }
        }

        try? context.save()
    }
}
