import Foundation

// MARK: - Evidence Types

/// Discriminates what kind of measurement a `PitchEvidence` item represents.
/// The raw value is the JSON key used during Codable encoding.
public enum EvidenceType: String, Codable, Equatable {
    /// Absolute pitch value in MIDI cents (MIDI note * 100).  This is the
    /// primary type for per-frame pitch graph rendering.
    case pitchCents

    /// Timing offset in milliseconds between singer and reference at a given
    /// frame.  Only meaningful for *singer* lanes; the reference lane should
    /// never carry this evidence type.
    case timingMs

    /// Median pitch-detection confidence (0.0–1.0) across a segment.
    case pitchConfidenceMedian

    /// Indicator that the vibrato lock threshold was crossed (1.0 = locked).
    case vibratoLock

    /// Categorical voicing label encoded as a Double (0 = unvoiced, 1 = voiced).
    case voicingLabel

    /// Fraction of frames within a segment classified as voiced (0.0–1.0).
    case voicingRatio
}

// MARK: - Per-frame evidence

/// A single per-frame measurement, used to render the pitch graph and compute
/// segment-level statistics.
public struct PitchEvidence: Codable, Equatable {
    /// What this measurement represents.
    public let type: EvidenceType
    /// The numeric value (units depend on `type`; see `EvidenceType` docs).
    public let value: Double
    /// Position of this frame in the audio, in milliseconds from the start.
    /// This is *metadata* and is never used as the evidence value itself.
    public let timestampMs: Double

    public init(type: EvidenceType, value: Double, timestampMs: Double) {
        self.type = type
        self.value = value
        self.timestampMs = timestampMs
    }
}

// MARK: - Aggregate session metrics

/// Aggregate performance metrics for a vocal session, together with the
/// per-frame evidence array needed to render the pitch graph.
public struct SessionMetrics: Codable, Equatable {
    /// Weighted final score (0–100), set after calibration.
    public var finalScore: Int
    /// Pitch accuracy sub-score (0–100).
    public var pitchAccuracy: Int
    /// Vibrato control sub-score (0–100).
    public var vibratoControl: Int
    /// Stability sub-score (0–100).
    public var stability: Int
    /// Expression sub-score (0–100).
    public var expression: Int
    /// Duration of the analysed audio in seconds.
    public var duration: Double
    /// Non-nil only when analysis could not complete normally.
    public var errorMessage: String?
    /// Per-frame pitch evidence for graph rendering.
    /// An empty array means evidence has not been generated yet.
    public var pitchEvidence: [PitchEvidence]

    public init(
        finalScore: Int? = nil,
        pitchAccuracy: Int,
        vibratoControl: Int,
        stability: Int,
        expression: Int,
        duration: Double,
        errorMessage: String?,
        pitchEvidence: [PitchEvidence] = []
    ) {
        self.finalScore = finalScore ?? 0
        self.pitchAccuracy = pitchAccuracy
        self.vibratoControl = vibratoControl
        self.stability = stability
        self.expression = expression
        self.duration = duration
        self.errorMessage = errorMessage
        self.pitchEvidence = pitchEvidence
    }

    /// Convenience mock used in SwiftUI previews and placeholder UI.
    public static let mock = SessionMetrics(
        finalScore: 85,
        pitchAccuracy: 82,
        vibratoControl: 78,
        stability: 88,
        expression: 75,
        duration: 120,
        errorMessage: nil
    )
}
