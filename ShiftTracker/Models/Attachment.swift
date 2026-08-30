import Foundation

enum AttachmentKind: String, Codable {
    case photo
    case document
}

/// Metadata for a photo or document attached to a specific duty date.
/// The actual file lives in Documents/Attachments/<filename>.
struct Attachment: Identifiable, Codable, Equatable {
    let id: UUID
    let dateKey: String // "yyyy-MM-dd"
    let filename: String
    let kind: AttachmentKind
    let addedAt: Date
}
