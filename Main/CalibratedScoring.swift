import Foundation

/// Converts raw sub-metric scores (each 0–100) into a weighted final score
/// and returns an updated `SessionMetrics` ready for display.
public enum CalibratedScoring {

    public struct Result {
        public let metrics: SessionMetrics
    }

    /// Applies a fixed weighted blend of the four sub-metrics to produce a
    /// `finalScore`, then returns a copy of the metrics with that score set.
    ///
    /// Weights (must sum to 1.0):
    ///   - pitchAccuracy:  40 %
    ///   - stability:      25 %
    ///   - vibratoControl: 20 %
    ///   - expression:     15 %
    public static func calibrate(_ raw: SessionMetrics) -> Result {
        let weighted =
            Double(raw.pitchAccuracy)  * 0.40 +
            Double(raw.stability)      * 0.25 +
            Double(raw.vibratoControl) * 0.20 +
            Double(raw.expression)     * 0.15

        let finalScore = max(0, min(100, Int(weighted.rounded())))

        var calibrated = raw
        calibrated.finalScore = finalScore
        return Result(metrics: calibrated)
    }
}
