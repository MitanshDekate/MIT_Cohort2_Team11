import SwiftUI
import Combine

// Calming games: four cards
struct GamesView: View {
    private let columns = [GridItem(.flexible(), spacing: 12, alignment: .top), GridItem(.flexible(), alignment: .top)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("No scores, no timers. Play as long as you like.")
                    .font(.subheadline).foregroundColor(.secondaryText)
                    .padding(.leading, 4)

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(CalmGame.allCases) { game in
                        NavigationLink(value: StressRoute.game(game)) {
                            PictureCard(image: game.image, title: game.rawValue, text: game.subtitle)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Calming games")
    }
}

// White pill at the top of a game that says what to do
struct GameHint: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundColor(.primaryText)
            .padding(.horizontal, 18)
            .frame(minHeight: 40)
            .background(Color.cardBackground)
            .clipShape(Capsule())
            .padding(.top, 12)
            .allowsHitTesting(false)
    }
}

extension View {
    // Title and Done button shared by the four games
    func gameScreen(_ title: String, onDone: @escaping () -> Void) -> some View {
        self
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .tabBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", action: onDone)
                        .fontWeight(.semibold)
                        .tint(.primaryPurple)
                }
            }
    }
}
