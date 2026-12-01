import SwiftUI
import Combine

struct ColorLevel {
    let name: String
    let grid: [String]                 // one digit per square
    let palette: [(number: Int, color: Color)]

    func color(for number: Int) -> Color {
        palette.first { $0.number == number }?.color ?? .clear
    }

    static let all = [
        ColorLevel(name: "Heart",
                   grid: ["1111111", "1321221", "1222221", "1222221", "1122211", "1112111", "1111111"],
                   palette: [(1, Color(hex: 0xD9CCFF)), (2, Color(hex: 0xF0647F)), (3, Color(hex: 0xFFB3C1))]),
        ColorLevel(name: "Flower",
                   grid: ["1112111", "1222221", "1223221", "1222221", "1112111", "1114111", "1144411"],
                   palette: [(1, Color(hex: 0xCFE9FF)), (2, Color(hex: 0xF08FB8)), (3, Color(hex: 0xFFD45E)), (4, Color(hex: 0x5FBF8F))]),
        ColorLevel(name: "Moon",
                   grid: ["3111111", "1122211", "1221111", "1221113", "1221111", "1122211", "1111113"],
                   palette: [(1, Color(hex: 0xCDD5FF)), (2, Color(hex: 0xFFD45E)), (3, Color(hex: 0x8F7CF0))])
    ]
}

struct ColorByNumberView: View {
    let onFinish: (SessionResult) -> Void
    @State private var levelIndex = 0
    @State private var startTime = Date()

    var body: some View {
        let level = ColorLevel.all[levelIndex]

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Pick a number, then tap its squares.")
                    .font(.subheadline).foregroundColor(.secondaryText)

                Picker("Picture", selection: $levelIndex) {
                    ForEach(ColorLevel.all.indices, id: \.self) { Text(ColorLevel.all[$0].name).tag($0) }
                }
                .pickerStyle(.menu)

                ColorBoard(level: level) {
                    onFinish(SessionResult(activity: "Color by number", detailTitle: "Picture", detailValue: level.name,
                                           minutes: minutesSince(startTime), hub: .games, next: .breathe))
                }
                .id(levelIndex)   // a new picture starts a fresh board
            }
            .padding(.horizontal, 20)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Color by number")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }
}

struct ColorBoard: View {
    let level: ColorLevel
    let onComplete: () -> Void
    @State private var filled: Set<Int> = []
    @State private var selected = 1
    @State private var wrongTaps = 0
    @AppStorage("stressHaptics") private var haptics = true

    private var numbers: [Int] { level.grid.joined().compactMap { Int(String($0)) } }

    private func remaining(_ number: Int) -> Int {
        numbers.indices.filter { numbers[$0] == number && !filled.contains($0) }.count
    }

    var body: some View {
        VStack(spacing: 16) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: level.grid.count), spacing: 4) {
                ForEach(numbers.indices, id: \.self) { index in
                    square(index)
                }
            }

            // Palette: pick which number to color
            HStack(spacing: 8) {
                ForEach(level.palette, id: \.number) { item in
                    let isSelected = selected == item.number
                    Button { selected = item.number } label: {
                        HStack(spacing: 6) {
                            Text("\(item.number)")
                                .font(.footnote.bold())
                                .foregroundColor(.primaryText)
                                .frame(width: 26, height: 26)
                                .background(item.color)
                                .clipShape(Circle())
                            Text("\(remaining(item.number)) left").font(.caption).foregroundColor(.secondaryText)
                        }
                        .padding(.horizontal, 10)
                        .frame(minHeight: 44)
                        .background(Color.cardBackground)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(isSelected ? Color.primaryPurple : Color.clear, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .opacity(remaining(item.number) == 0 ? 0.4 : 1)
                    .disabled(remaining(item.number) == 0)
                }
            }
        }
        .sensoryFeedback(trigger: wrongTaps) { _, _ in haptics ? .error : nil }
    }

    private func square(_ index: Int) -> some View {
        let isFilled = filled.contains(index)
        let number = numbers[index]
        return Button { tap(index) } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(isFilled ? level.color(for: number) : Color.lavenderTint)
                if !isFilled {
                    Text("\(number)").font(.callout.weight(.semibold)).foregroundColor(.secondaryText)
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                // Dashed outline on the squares of the selected number
                if !isFilled && number == selected {
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(Color.primaryPurple, style: StrokeStyle(lineWidth: 2, dash: [4]))
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Square \(number)")
    }

    private func tap(_ index: Int) {
        guard !filled.contains(index) else { return }
        guard numbers[index] == selected else { wrongTaps += 1; return }

        filled.insert(index)
        if remaining(selected) == 0,
           let next = level.palette.map(\.number).first(where: { remaining($0) > 0 }) {
            selected = next
        }
        if filled.count == numbers.count {
            Task {
                try? await Task.sleep(for: .milliseconds(700))
                onComplete()
            }
        }
    }
}
