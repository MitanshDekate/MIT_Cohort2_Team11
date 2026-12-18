import SwiftUI
import Combine

// One part of a picture that can be colored. Points are on a 338 x 420 canvas.
struct ColorPart {
    let number: Int
    let label: CGPoint     // where the number is written
    let outline: String    // M = move, L = line, C = curve, Z = close
}

struct ColorLevel {
    let name: String
    let palette: [(number: Int, color: Color)]
    let parts: [ColorPart]             // from back to front

    static let canvas = CGSize(width: 338, height: 420)

    func color(for number: Int) -> Color {
        palette.first { $0.number == number }?.color ?? .clear
    }

    static let all: [ColorLevel] = [
        ColorLevel(name: "Flower", palette: [(1, Color(hex: 0xFF9FB0)), (2, Color(hex: 0xB39CF5)), (3, Color(hex: 0x79C9A2)), (4, Color(hex: 0xFFC95C)), (5, Color(hex: 0x9FD3F5))], parts: [
            ColorPart(number: 5, label: CGPoint(x: 56, y: 60),
                      outline: "M 0 0 L 338 0 L 338 420 L 0 420 Z"),
            ColorPart(number: 4, label: CGPoint(x: 286, y: 54),
                      outline: "M 286.0 20.0 C 304.8 20.0 320.0 35.2 320.0 54.0 C 320.0 72.8 304.8 88.0 286.0 88.0 C 267.2 88.0 252.0 72.8 252.0 54.0 C 252.0 35.2 267.2 20.0 286.0 20.0 Z"),
            ColorPart(number: 3, label: CGPoint(x: 66, y: 338),
                      outline: "M -6 330 C 70 286 150 300 190 322 C 250 350 300 330 346 300 L 346 430 L -6 430 Z M 158 220 L 180 220 L 180 372 L 158 372 Z"),
            ColorPart(number: 3, label: CGPoint(x: 60, y: 398),
                      outline: "M -6 384 C 90 350 230 366 346 372 L 346 430 L -6 430 Z"),
            ColorPart(number: 1, label: CGPoint(x: 169, y: 112),
                      outline: "M 169.0 176.0 C 116.0 146.0 122.0 74.0 169.0 62.0 C 216.0 74.0 222.0 146.0 169.0 176.0 Z"),
            ColorPart(number: 2, label: CGPoint(x: 240, y: 166),
                      outline: "M 182.3 185.7 C 194.5 126.0 264.8 109.5 290.7 150.4 C 293.8 198.9 227.2 226.8 182.3 185.7 Z"),
            ColorPart(number: 1, label: CGPoint(x: 214, y: 252),
                      outline: "M 177.2 201.3 C 237.7 194.4 275.2 256.2 244.2 293.6 C 199.2 311.5 152.0 256.7 177.2 201.3 Z"),
            ColorPart(number: 1, label: CGPoint(x: 124, y: 252),
                      outline: "M 160.8 201.3 C 186.0 256.7 138.8 311.5 93.8 293.6 C 62.8 256.2 100.3 194.4 160.8 201.3 Z"),
            ColorPart(number: 2, label: CGPoint(x: 98, y: 166),
                      outline: "M 155.7 185.7 C 110.8 226.8 44.2 198.9 47.3 150.4 C 73.2 109.5 143.5 126.0 155.7 185.7 Z"),
            ColorPart(number: 4, label: CGPoint(x: 169, y: 190),
                      outline: "M 169.0 158.0 C 186.7 158.0 201.0 172.3 201.0 190.0 C 201.0 207.7 186.7 222.0 169.0 222.0 C 151.3 222.0 137.0 207.7 137.0 190.0 C 137.0 172.3 151.3 158.0 169.0 158.0 Z")
        ]),
        ColorLevel(name: "Heart", palette: [(1, Color(hex: 0xD9CCFF)), (2, Color(hex: 0xF0647F)), (3, Color(hex: 0xFFB3C1))], parts: [
            ColorPart(number: 1, label: CGPoint(x: 169, y: 36),
                      outline: "M 0 0 L 338 0 L 338 420 L 0 420 Z"),
            ColorPart(number: 2, label: CGPoint(x: 52, y: 74),
                      outline: "M 52.0 60.5 C 43.9 45.9 19.6 49.2 19.6 69.1 C 19.6 85.9 40.1 96.7 52.0 106.9 C 63.9 96.7 84.4 85.9 84.4 69.1 C 84.4 49.2 60.1 45.9 52.0 60.5 Z"),
            ColorPart(number: 3, label: CGPoint(x: 286, y: 82),
                      outline: "M 286.0 67.0 C 277.0 50.8 250.0 54.4 250.0 76.6 C 250.0 95.2 272.8 107.2 286.0 118.6 C 299.2 107.2 322.0 95.2 322.0 76.6 C 322.0 54.4 295.0 50.8 286.0 67.0 Z"),
            ColorPart(number: 3, label: CGPoint(x: 60, y: 358),
                      outline: "M -6 330 C 70 286 150 300 190 322 C 250 350 300 330 346 300 L 346 430 L -6 430 Z"),
            ColorPart(number: 1, label: CGPoint(x: 60, y: 400),
                      outline: "M -6 384 C 90 350 230 366 346 372 L 346 430 L -6 430 Z"),
            ColorPart(number: 2, label: CGPoint(x: 82, y: 178),
                      outline: "M 169.0 146.0 C 139.0 92.0 49.0 104.0 49.0 178.0 C 49.0 240.0 125.0 280.0 169.0 318.0 C 213.0 280.0 289.0 240.0 289.0 178.0 C 289.0 104.0 199.0 92.0 169.0 146.0 Z"),
            ColorPart(number: 3, label: CGPoint(x: 169, y: 200),
                      outline: "M 169.0 170.5 C 152.5 140.8 103.0 147.4 103.0 188.1 C 103.0 222.2 144.8 244.2 169.0 265.1 C 193.2 244.2 235.0 222.2 235.0 188.1 C 235.0 147.4 185.5 140.8 169.0 170.5 Z")
        ]),
        ColorLevel(name: "Moon", palette: [(1, Color(hex: 0xCDD5FF)), (2, Color(hex: 0xFFD45E)), (3, Color(hex: 0x8F7CF0))], parts: [
            ColorPart(number: 1, label: CGPoint(x: 40, y: 180),
                      outline: "M 0 0 L 338 0 L 338 420 L 0 420 Z"),
            ColorPart(number: 2, label: CGPoint(x: 100, y: 196),
                      outline: "M 196 70 C 104 78 62 164 86 238 C 110 304 188 320 242 274 C 176 266 140 226 144 166 C 146 124 164 92 196 70 Z"),
            ColorPart(number: 3, label: CGPoint(x: 262, y: 74),
                      outline: "M 262.0 40.0 L 273.6 62.0 L 298.1 66.3 L 280.8 84.1 L 284.3 108.7 L 262.0 97.8 L 239.7 108.7 L 243.2 84.1 L 225.9 66.3 L 250.4 62.0 Z"),
            ColorPart(number: 2, label: CGPoint(x: 276, y: 182),
                      outline: "M 276.0 154.0 L 285.8 172.5 L 306.4 176.1 L 291.8 191.1 L 294.8 211.9 L 276.0 202.6 L 257.2 211.9 L 260.2 191.1 L 245.6 176.1 L 266.2 172.5 Z"),
            ColorPart(number: 3, label: CGPoint(x: 62, y: 56),
                      outline: "M 62.0 28.0 L 71.8 46.5 L 92.4 50.1 L 77.8 65.1 L 80.8 85.9 L 62.0 76.6 L 43.2 85.9 L 46.2 65.1 L 31.6 50.1 L 52.2 46.5 Z"),
            ColorPart(number: 3, label: CGPoint(x: 60, y: 344),
                      outline: "M -6 330 C 70 286 150 300 190 322 C 250 350 300 330 346 300 L 346 430 L -6 430 Z"),
            ColorPart(number: 1, label: CGPoint(x: 60, y: 400),
                      outline: "M -6 384 C 90 350 230 366 346 372 L 346 430 L -6 430 Z")
        ])
    ]
}

// Turns the outline text of a part into a shape
struct PartShape: Shape {
    let outline: String

    func path(in rect: CGRect) -> Path {
        let scaleX = rect.width / ColorLevel.canvas.width
        let scaleY = rect.height / ColorLevel.canvas.height
        let items = outline.split(separator: " ").map(String.init)
        var path = Path()
        var index = 0

        func nextPoint() -> CGPoint {
            guard index + 1 < items.count else { return .zero }
            let x = CGFloat(Double(items[index]) ?? 0)
            let y = CGFloat(Double(items[index + 1]) ?? 0)
            index += 2
            return CGPoint(x: rect.minX + x * scaleX, y: rect.minY + y * scaleY)
        }

        while index < items.count {
            let command = items[index]
            index += 1
            switch command {
            case "M":
                path.move(to: nextPoint())
            case "L":
                path.addLine(to: nextPoint())
            case "C":
                let control1 = nextPoint()
                let control2 = nextPoint()
                let end = nextPoint()
                path.addCurve(to: end, control1: control1, control2: control2)
            default:
                path.closeSubpath()
            }
        }
        return path
    }
}

struct ColorByNumberView: View {
    let onFinish: (SessionResult) -> Void
    @State private var levelIndex = 0
    @State private var isFinished = false
    @State private var startTime = Date()

    var body: some View {
        let level = ColorLevel.all[levelIndex]

        VStack(spacing: 12) {
            ColorBoard(level: level) { finish() }
                .id(levelIndex)   // a new picture starts a fresh board

            Picker("Picture", selection: $levelIndex) {
                ForEach(ColorLevel.all.indices, id: \.self) { Text(ColorLevel.all[$0].name).tag($0) }
            }
            .pickerStyle(.menu)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.appBackground.ignoresSafeArea())
        .gameScreen("Color by number") { finish() }
    }

    private func finish() {
        guard !isFinished else { return }   // Done and the last part can come together
        isFinished = true
        onFinish(SessionResult(activity: "Color by number", detailTitle: "Picture",
                               detailValue: ColorLevel.all[levelIndex].name,
                               minutes: minutesSince(startTime), hub: .games, next: .breathe))
    }
}

struct ColorBoard: View {
    let level: ColorLevel
    let onComplete: () -> Void
    @State private var filled: Set<Int> = []
    @State private var selected = 1
    @State private var wrongTaps = 0
    @AppStorage("stressHaptics") private var haptics = true

    private var isComplete: Bool { filled.count == level.parts.count }

    private func remaining(_ number: Int) -> Int {
        level.parts.indices.filter { level.parts[$0].number == number && !filled.contains($0) }.count
    }

    var body: some View {
        VStack(spacing: 18) {
            GameHint(text: isComplete ? "All done" : "Tap the parts marked \(selected)")
            picture
            palette
        }
        .sensoryFeedback(trigger: wrongTaps) { _, _ in haptics ? .error : nil }
        .task(id: isComplete) {
            // A short moment to enjoy the finished picture
            guard isComplete else { return }
            try? await Task.sleep(for: .seconds(1.2))
            if !Task.isCancelled { onComplete() }
        }
    }

    private var picture: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(level.parts.indices, id: \.self) { index in
                    part(index, in: geo.size)
                }
            }
        }
        .aspectRatio(ColorLevel.canvas.width / ColorLevel.canvas.height, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .padding(12)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
    }

    private func part(_ index: Int, in size: CGSize) -> some View {
        let item = level.parts[index]
        let shape = PartShape(outline: item.outline)
        let isFilled = filled.contains(index)
        let isSelected = item.number == selected

        return ZStack {
            shape.fill(isFilled ? level.color(for: item.number) : Color.lavenderTint)
            shape.stroke(Color.white, style: StrokeStyle(lineWidth: 5, lineJoin: .round))
            if !isFilled {
                Text("\(item.number)")
                    .font(.system(size: 19, weight: isSelected ? .bold : .medium))
                    .foregroundColor(isSelected ? .primaryPurple : .secondaryText)
                    .position(x: item.label.x * size.width / ColorLevel.canvas.width,
                              y: item.label.y * size.height / ColorLevel.canvas.height)
            }
        }
        .contentShape(shape)
        .onTapGesture { tap(index) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Part \(item.number)")
        .accessibilityValue(isFilled ? "Colored" : "Not colored")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { tap(index) }
    }

    // Pick which number to color
    private var palette: some View {
        HStack(spacing: 12) {
            ForEach(level.palette, id: \.number) { item in
                let isDone = remaining(item.number) == 0
                Button { selected = item.number } label: {
                    ZStack {
                        Circle().fill(item.color)
                        if isDone {
                            Image(systemName: "checkmark")
                        } else {
                            Text("\(item.number)")
                        }
                    }
                    .font(.headline)
                    .foregroundColor(.primaryText)
                    .frame(width: 46, height: 46)
                    .padding(4)
                    .overlay {
                        if selected == item.number && !isDone {
                            Circle().strokeBorder(Color.primaryPurple, lineWidth: 2.5)
                        }
                    }
                }
                .buttonStyle(.plain)
                .disabled(isDone)
                .accessibilityLabel("Color \(item.number)")
                .accessibilityValue(isDone ? "Finished" : "\(remaining(item.number)) left")
            }
        }
    }

    private func tap(_ index: Int) {
        guard !filled.contains(index) else { return }
        guard level.parts[index].number == selected else { wrongTaps += 1; return }

        withAnimation(.easeOut(duration: 0.3)) { _ = filled.insert(index) }
        if remaining(selected) == 0,
           let next = level.palette.map(\.number).first(where: { remaining($0) > 0 }) {
            selected = next
        }
    }
}
