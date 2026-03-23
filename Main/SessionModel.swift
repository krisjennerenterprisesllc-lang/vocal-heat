import Foundation

/// Persisted record for a single vocal-session take.
public struct SessionModel: Identifiable, Codable, Equatable {
    public let id: UUID
    public var title: String
    public var createdAt: Date
    public var metrics: SessionMetrics?
    public var audioURL: URL?

    public init(
        id: UUID = UUID(),
        title: String = "",
        createdAt: Date = Date(),
        metrics: SessionMetrics? = nil,
        audioURL: URL? = nil
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.metrics = metrics
        self.audioURL = audioURL
    }
}
