import SwiftUI
import Combine

// Calming games: four cards
struct GamesView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("No scores and no timers. Play as long as you like.")
                    .font(.subheadline).foregroundColor(.secondaryText)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) {
                    ForEach(CalmGame.allCases) { game in
                        NavigationLink(value: StressRoute.game(game)) {
                            VStack(alignment: .leading, spacing: 8) {
                                Image(systemName: game.symbol)
                                    .font(.title2)
                                    .foregroundColor(.primaryPurple)
                                    .frame(width: 48, height: 48)
                                    .background(Color.lavenderTint)
                                    .clipShape(Circle())
                                Spacer(minLength: 0)
                                Text(game.rawValue).font(.headline).foregroundColor(.primaryText)
                                Text(game.subtitle).font(.caption).foregroundColor(.secondaryText)
                                    .multilineTextAlignment(.leading)
                            }
                            .frame(maxWidth: .infinity, minHeight: 160, alignment: .leading)
                            .cardStyle()
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Calming games")
    }
}
