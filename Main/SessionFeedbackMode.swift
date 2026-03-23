import Foundation

/// Controls the tone of AI-generated coaching feedback.
enum SessionFeedbackMode: String, CaseIterable, Codable {
    case raw
    case balanced
    case gentle
    case positive
}
