import Foundation

struct Ingredient: Identifiable, Codable, Hashable, Sendable {
    var id: UUID = UUID()
    var name: String
    var quantity: String
    var unit: String?
}
