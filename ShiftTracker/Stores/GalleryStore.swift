import Foundation
import Combine
import UIKit

/// Manages duty-related photos and documents. Files are copied into the
/// app's on-device Documents/Attachments folder; metadata is kept as JSON
/// alongside it. Nothing is uploaded anywhere.
final class GalleryStore: ObservableObject {
    @Published private(set) var attachments: [Attachment] = []

    private let documentsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    private var metadataURL: URL { documentsDir.appendingPathComponent("attachments.json") }
    private var attachmentsDir: URL { documentsDir.appendingPathComponent("Attachments") }

    static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.calendar = Calendar(identifier: .gregorian)
        f.timeZone = TimeZone.current
        return f
    }()

    init() {
        try? FileManager.default.createDirectory(at: attachmentsDir, withIntermediateDirectories: true)
        load()
    }

    func fileURL(for attachment: Attachment) -> URL {
        attachmentsDir.appendingPathComponent(attachment.filename)
    }

    func attachments(for date: Date) -> [Attachment] {
        let key = Self.dateFormatter.string(from: date)
        return attachments.filter { $0.dateKey == key }.sorted { $0.addedAt > $1.addedAt }
    }

    /// All attachments grouped by date, newest date first.
    func groupedByDate() -> [(date: String, items: [Attachment])] {
        let groups = Dictionary(grouping: attachments, by: { $0.dateKey })
        return groups
            .map { (date: $0.key, items: $0.value.sorted { $0.addedAt > $1.addedAt }) }
            .sorted { $0.date > $1.date }
    }

    func addPhoto(data: Data, for date: Date) {
        let filename = "\(UUID().uuidString).jpg"
        let url = attachmentsDir.appendingPathComponent(filename)
        do {
            try data.write(to: url)
            let record = Attachment(
                id: UUID(),
                dateKey: Self.dateFormatter.string(from: date),
                filename: filename,
                kind: .photo,
                addedAt: Date()
            )
            attachments.append(record)
            save()
        } catch {
            print("Failed to save photo: \(error)")
        }
    }

    func addDocument(from sourceURL: URL, for date: Date) {
        let ext = sourceURL.pathExtension.isEmpty ? "dat" : sourceURL.pathExtension
        let filename = "\(UUID().uuidString).\(ext)"
        let destURL = attachmentsDir.appendingPathComponent(filename)
        let didAccess = sourceURL.startAccessingSecurityScopedResource()
        defer { if didAccess { sourceURL.stopAccessingSecurityScopedResource() } }
        do {
            if FileManager.default.fileExists(atPath: destURL.path) {
                try FileManager.default.removeItem(at: destURL)
            }
            try FileManager.default.copyItem(at: sourceURL, to: destURL)
            let record = Attachment(
                id: UUID(),
                dateKey: Self.dateFormatter.string(from: date),
                filename: filename,
                kind: .document,
                addedAt: Date()
            )
            attachments.append(record)
            save()
        } catch {
            print("Failed to save document: \(error)")
        }
    }

    func delete(_ attachment: Attachment) {
        let url = fileURL(for: attachment)
        try? FileManager.default.removeItem(at: url)
        attachments.removeAll { $0.id == attachment.id }
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: metadataURL) else { return }
        guard let decoded = try? JSONDecoder().decode([Attachment].self, from: data) else { return }
        attachments = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(attachments) else { return }
        try? data.write(to: metadataURL, options: .atomic)
    }
}
