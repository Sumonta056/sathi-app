import Foundation
import SathiCore
import Testing

@Suite("Recent search")
struct RecentSearchTests {
    private let pool = [
        RecentActivity(text: "Write spec", category: "Coding", length: 1800),
        RecentActivity(text: "Café chat", category: nil, length: 900),
        RecentActivity(text: "Task 3", category: "Review", length: 1800),
        RecentActivity(text: "Spec review", category: "Writing", length: 2700),
        RecentActivity(text: "Mail", category: "Admin", length: 600)
    ]

    @Test(arguments: ["", "   ", "\n"])
    func anEmptyQueryMatchesEverything(_ query: String) {
        #expect(RecentSearch.matches(query, text: "Write spec", category: "Coding"))
        #expect(RecentSearch.matches(query, text: "Mail", category: nil))
    }

    @Test(arguments: ["spec", "SPEC", "Spec", "rite sp"])
    func aQueryMatchesPartOfTheTextInAnyCase(_ query: String) {
        #expect(RecentSearch.matches(query, text: "Write spec", category: nil))
    }

    @Test func aQueryIgnoresAccents() {
        #expect(RecentSearch.matches("cafe", text: "Café chat", category: nil))
        #expect(RecentSearch.matches("café", text: "Cafe chat", category: nil))
    }

    @Test func aQueryMatchesTheCategory() {
        #expect(RecentSearch.matches("review", text: "Task 3", category: "Review"))
        #expect(RecentSearch.matches("REV", text: "Task 3", category: "Review"))
    }

    @Test func spacesAroundTheQueryAreIgnored() {
        #expect(RecentSearch.matches("  spec  ", text: "Write spec", category: nil))
    }

    @Test func aQueryWithNoHitInTextOrCategoryDoesNotMatch() {
        #expect(!RecentSearch.matches("xyz", text: "Write spec", category: "Coding"))
        #expect(!RecentSearch.matches("review", text: "Mail", category: nil))
    }

    @Test func filterKeepsEveryMatchInPoolOrder() {
        #expect(RecentSearch.filter("spec", in: pool).map(\.text) == ["Write spec", "Spec review"])
    }

    @Test func filterFindsByCategory() {
        #expect(RecentSearch.filter("review", in: pool).map(\.text) == ["Task 3", "Spec review"])
    }

    @Test func filterWithNoHitIsEmpty() {
        #expect(RecentSearch.filter("zzz", in: pool).isEmpty)
    }

    @Test(arguments: ["", "  "])
    func filterWithAnEmptyQueryReturnsThePool(_ query: String) {
        #expect(RecentSearch.filter(query, in: pool) == pool)
    }
}
