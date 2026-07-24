import Foundation

struct WishlistItem: Codable, Identifiable, Sendable {
    let id: UUID
    let userId: UUID
    let plantKnowledgeId: UUID
    let createdAt: Date
    let plantKnowledge: PlantKnowledge?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case plantKnowledgeId = "plant_knowledge_id"
        case createdAt = "created_at"
        case plantKnowledge = "plant_knowledge"
    }
}
