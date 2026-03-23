import SwiftUI
import AVFoundation

/// Presents a recorded take for playback review, shows analysis results, and
/// lets the user choose to save the session or discard it.
struct TakeReviewView: View {
    let recordedURL: URL
    let feedbackMode: SessionFeedbackMode
    let analysis: AnalysisStatus
    let onDismiss: (Bool) -> Void   // Bool = was saved

    @EnvironmentObject private var sessionStore: SessionStore
    @Environment(\.dismiss) private var dismiss

    @State private var sessionTitle: String = ""
    @State private var isSaving: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.vhBackgroundTop, Color.vhBackgroundBottom],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 24) {
                    scoreSection
                    subMetricsSection
                    titleField
                    Spacer(minLength: 8)
                    actionButtons
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
            .navigationTitle("Review Take")
            .navigationBarTitleDisplayMode(.inline)
            .environment(\.colorScheme, .dark)
        }
    }

    // MARK: - Sections

    private var scoreSection: some View {
        VStack(spacing: 8) {
            Text(scoreLabelText)
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .foregroundStyle(scoreGradient)

            Text(scoreCaption)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
    }

    private var subMetricsSection: some View {
        Group {
            if case .analyzed(let metrics) = analysis {
                VStack(spacing: 12) {
                    HStack(spacing: 16) {
                        metricChip("Pitch", metrics.pitchAccuracy)
                        metricChip("Vibrato", metrics.vibratoControl)
                    }
                    HStack(spacing: 16) {
                        metricChip("Stability", metrics.stability)
                        metricChip("Expression", metrics.expression)
                    }
                }
            }
        }
    }

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Session title (optional)")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.6))
            TextField("My take…", text: $sessionTitle)
                .font(.system(size: 15, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                saveSession()
            } label: {
                HStack(spacing: 8) {
                    if isSaving {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "square.and.arrow.down.fill")
                    }
                    Text("Save Session")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(colors: [Color.purple, Color.pink],
                                   startPoint: .leading, endPoint: .trailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .disabled(isSaving)

            Button {
                onDismiss(false)
                dismiss()
            } label: {
                Text("Discard")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
    }

    // MARK: - Helpers

    private var scoreLabelText: String {
        switch analysis {
        case .analyzed(let m): return "\(m.finalScore)"
        case .tooShort: return "—"
        case .error: return "—"
        case .notAnalyzed: return "…"
        }
    }

    private var scoreGradient: LinearGradient {
        LinearGradient(colors: [Color.cyan, Color.pink],
                       startPoint: .leading, endPoint: .trailing)
    }

    private var scoreCaption: String {
        switch analysis {
        case .analyzed(let m):
            switch m.finalScore {
            case 90...: return "Outstanding performance!"
            case 75...: return "Great job — keep it up."
            case 60...: return "Solid take with room to grow."
            default:    return "Keep practising — you'll get there."
            }
        case .tooShort(let min):
            return "Recording too short (minimum \(min)s)."
        case .error(_, let msg):
            return "Analysis failed: \(msg)"
        case .notAnalyzed:
            return "Analysis pending…"
        }
    }

    private func metricChip(_ label: String, _ value: Int) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func saveSession() {
        guard case .analyzed(let metrics) = analysis else { return }
        isSaving = true
        let title = sessionTitle.trimmingCharacters(in: .whitespaces)
        let session = SessionModel(
            title: title.isEmpty ? "Session \(DateFormatter.shortDate.string(from: Date()))" : title,
            createdAt: Date(),
            metrics: metrics,
            audioURL: recordedURL
        )
        sessionStore.add(session)
        isSaving = false
        onDismiss(true)
        dismiss()
    }
}

// MARK: - DateFormatter helper

private extension DateFormatter {
    static let shortDate: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .short
        df.timeStyle = .short
        return df
    }()
}
