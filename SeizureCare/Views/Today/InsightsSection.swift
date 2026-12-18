import SwiftUI
import Combine

// One article card: illustration on top with the category in a translucent pill,
// then the title and reading time.
struct ArticleCard: View {
    let article: Article

    var body: some View {
        VStack(spacing: 0) {
            Color.clear
                .frame(height: 150)
                .overlay {
                    Image(article.imageName)
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
                .overlay(alignment: .topLeading) {
                    Text(article.category)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.primaryText)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(12)
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(article.title)
                    .font(.headline)
                    .foregroundColor(.primaryText)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text("\(article.minutes) min read")
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(14)
        }
        .frame(width: 250, height: 250)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }
}

// "Insights": epilepsy articles in cards you scroll sideways
struct InsightsSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Insights").font(.title2.bold()).foregroundColor(.primaryText)
                Text("Articles on epilepsy").font(.subheadline).foregroundColor(.secondaryText)
            }

            ScrollView(.horizontal) {
                LazyHStack(spacing: 12) {
                    ForEach(ArticleData.all) { article in
                        NavigationLink(value: TodayRoute.article(article.id)) {
                            ArticleCard(article: article)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, 20)
            }
            .scrollIndicators(.hidden)
            .scrollTargetBehavior(.viewAligned)
            .padding(.horizontal, -20)   // lets the cards scroll to the screen edges
        }
    }
}
