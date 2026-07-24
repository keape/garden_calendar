import Foundation

enum TipoConcime: String, Codable, CaseIterable {
    case organico
    case minerale
}

struct Concime: Codable, Identifiable, Hashable {
    let id: UUID
    let userId: UUID
    let ortoId: UUID
    let nome: String
    let tipo: TipoConcime
    let npk: String?
    let marca: String?
    let note: String?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case ortoId = "orto_id"
        case nome
        case tipo
        case npk
        case marca
        case note
        case createdAt = "created_at"
    }
}

extension Concime {
    struct Create: Encodable {
        let userId: UUID
        let ortoId: UUID
        let nome: String
        let tipo: TipoConcime
        let npk: String?
        let marca: String?
        let note: String?

        enum CodingKeys: String, CodingKey {
            case userId = "user_id"
            case ortoId = "orto_id"
            case nome
            case tipo
            case npk
            case marca
            case note
        }
    }
}
