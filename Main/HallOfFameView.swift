import SwiftUI

/// Shows the user's top-scoring sessions in a "Hall of Fame" format.
struct HallOfFameView: View {
    @EnvironmentObject private var sessionStore: SessionStore

    private var topSessions: [SessionModel] {
        sessionStore.sessions
            .filter { $0.metrics != nil }
            .sorted { ($0.metrics?.finalScore ?? 0) > ($1.metrics?.finalScore ?? 0) }
            .prefix(10)
            .map { $0 }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.vhBackgroundTop, Color.vhBackgroundBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            if topSessions.isEmpty {
                emptyState
            } else {
                ScrollView {
                    LazyVStack(spacing: 14) {
                        ForEach(topSessions) { session in
                            HallOfFameCard(session: session)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
            }
        }
        .navigationTitle("Hall of Fame")
        .navigationBarTitleDisplayMode(.inline)
        .environment(\.colorScheme, .dark)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "star.slash")
                .font(.system(size: 44, weight: .light))
                .foregroundColor(.white.opacity(0.4))
            Text("No entries yet")
                .font(.system(size: 17, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.6))
            Text("Save a session to earn your spot.")
                .font(.system(size: 13, weight: .regular, design: .rounded))
                .foregroundColor(.white.opacity(0.4))
        }
    }
}
