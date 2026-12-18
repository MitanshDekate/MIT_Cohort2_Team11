import SwiftUI
import Combine

// An article page: illustration, intro and the blocks of the article (light theme)
struct ArticleDetailView: View {
    let articleID: String

    var body: some View {
        if let article = ArticleData.article(articleID) {
            ScrollView {
                VStack(spacing: 0) {
                    Color.clear
                        .frame(height: 300)
                        .overlay {
                            Image(article.imageName)
                                .resizable()
                                .scaledToFill()
                        }
                        .clipped()

                    VStack(alignment: .leading, spacing: 22) {
                        Text("\(article.category), \(article.minutes) min read")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.primaryPurple)
                        Text(article.title)
                            .font(.title.bold())
                            .foregroundColor(.primaryText)
                        Text(article.intro)
                            .font(.body)
                            .foregroundColor(.secondaryText)

                        ForEach(article.blocks.indices, id: \.self) { index in
                            ArticleBlockView(block: article.blocks[index])
                        }

                        readNext(article)
                        sources(article)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.appBackground)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28))
                    .padding(.top, -28)   // the page slides over the bottom of the illustration
                }
            }
            .ignoresSafeArea(edges: .top)
            .background(Color.appBackground.ignoresSafeArea())
            .toolbarBackground(.hidden, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .tabBar)
        }
    }

    @ViewBuilder
    private func readNext(_ article: Article) -> some View {
        if let next = article.readNextID.flatMap(ArticleData.article) {
            NavigationLink(value: TodayRoute.article(next.id)) {
                HStack(spacing: 12) {
                    Color.clear
                        .frame(width: 64, height: 64)
                        .overlay {
                            Image(next.imageName).resizable().scaledToFill()
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Read next").font(.caption).foregroundColor(.secondaryText)
                        Text(next.title)
                            .font(.headline)
                            .foregroundColor(.primaryText)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 8)
                    GlassChevron()
                }
                .cardStyle()
            }
            .buttonStyle(.plain)
        }
    }

    private func sources(_ article: Article) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Sources").font(.caption.weight(.semibold)).foregroundColor(.secondaryText)
            ForEach(article.sources, id: \.self) { source in
                Text(source).font(.caption2).foregroundColor(.secondaryText)
            }
            Text("This is general information. Ask your doctor about your own care.")
                .font(.caption2)
                .foregroundColor(.secondaryText)
                .padding(.top, 2)
        }
    }
}

// Draws one block of an article
struct ArticleBlockView: View {
    let block: ArticleBlock

    var body: some View {
        switch block {
        case .paragraph(let heading, let text):
            VStack(alignment: .leading, spacing: 6) {
                Text(heading).font(.title3.bold()).foregroundColor(.primaryText)
                Text(text).font(.body).foregroundColor(.secondaryText)
            }

        case .research(let stat, let text):
            VStack(alignment: .leading, spacing: 6) {
                Text("What research says").font(.caption.weight(.semibold)).foregroundColor(.primaryPurple)
                Text(stat).font(.title.bold()).foregroundColor(.primaryText)
                Text(text).font(.subheadline).foregroundColor(.secondaryText)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.lavenderTint)
            .clipShape(RoundedRectangle(cornerRadius: 20))

        case .numbered(let heading, let items):
            VStack(alignment: .leading, spacing: 12) {
                Text(heading).font(.title3.bold()).foregroundColor(.primaryText)
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(index + 1)")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.primaryPurple)
                            .frame(width: 26, height: 26)
                            .background(Color.softLavender)
                            .clipShape(Circle())
                        Text(item).font(.body).foregroundColor(.primaryText)
                    }
                }
            }

        case .checklist(let heading, let items):
            VStack(alignment: .leading, spacing: 12) {
                Text(heading).font(.title3.bold()).foregroundColor(.primaryText)
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.green)
                        Text(item).font(.body).foregroundColor(.primaryText)
                    }
                }
            }

        case .dont(let heading, let items):
            VStack(alignment: .leading, spacing: 12) {
                Text(heading).font(.title3.bold()).foregroundColor(.primaryText)
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.warningRed)
                        Text(item).font(.body).foregroundColor(.primaryText)
                    }
                }
            }

        case .warning(let heading, let items):
            VStack(alignment: .leading, spacing: 12) {
                Text(heading).font(.headline).foregroundColor(.primaryText)
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 7))
                            .foregroundColor(.warningRed)
                            .padding(.top, 7)
                        Text(item).font(.subheadline).foregroundColor(.primaryText)
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.warningBackground)
            .clipShape(RoundedRectangle(cornerRadius: 20))

        case .quote(let heading, let text):
            VStack(alignment: .leading, spacing: 8) {
                Text(heading).font(.title3.bold()).foregroundColor(.primaryText)
                Text(text)
                    .font(.body)
                    .foregroundColor(.primaryText)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
    }
}
