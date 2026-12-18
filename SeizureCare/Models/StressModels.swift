import SwiftUI
import Combine

// The three activity screens of the Stress tab
enum StressHub: String, Hashable {
    case breathe, yoga, games

    var title: String {
        switch self {
        case .breathe: return "Breathe"
        case .yoga: return "Yoga"
        case .games: return "Games"
        }
    }
}

enum CalmGame: String, CaseIterable, Identifiable, Hashable {
    case bubbles = "Pop bubbles"
    case colorByNumber = "Color by number"
    case ripplePond = "Ripple pond"
    case zenSand = "Zen sand"
    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .bubbles: return "Let worries float away"
        case .colorByNumber: return "Easy pictures, one tap at a time"
        case .ripplePond: return "Tap the water and watch it spread"
        case .zenSand: return "Draw patterns, then smooth them away"
        }
    }

    // Picture in the asset catalog
    var image: String {
        switch self {
        case .bubbles: return "game-bubbles"
        case .colorByNumber: return "game-color"
        case .ripplePond: return "game-pond"
        case .zenSand: return "game-sand"
        }
    }
}

// What the "Session Complete" screen shows
struct SessionResult: Hashable {
    let activity: String
    let detailTitle: String
    let detailValue: String
    let minutes: Int
    let hub: StressHub     // "Back to ..."
    let next: StressHub    // "Continue with next"
}

enum StressRoute: Hashable {
    case hub(StressHub)
    case breathe(String, Int) // name of the breath, and minutes
    case yogaFlow([Int])      // indices into YogaData.poses, in the order to play
    case game(CalmGame)
    case complete(SessionResult)
}

enum PoseEffect {
    case calming, restorative, energizing
}

struct YogaPose: Identifiable {
    let name: String
    let sanskrit: String
    let instruction: String
    let seconds: Int
    let symbol: String
    let image: String     // picture in the asset catalog, and the name of the video (yoga-cobra -> yoga-cobra.mp4)
    let effects: [PoseEffect]
    var id: String { name }
}

enum YogaData {
    static let poses = [
        YogaPose(name: "Child\u{2019}s pose", sanskrit: "Balasana", instruction: "Sink your hips back. Breathe into your lower back.", seconds: 30, symbol: "figure.mind.and.body", image: "yoga-child", effects: [.calming, .restorative]),
        YogaPose(name: "Cat-cow", sanskrit: "Marjaryasana", instruction: "Breathe in and let your back dip. Breathe out and round it.", seconds: 30, symbol: "figure.flexibility", image: "yoga-cat-cow", effects: [.energizing]),
        YogaPose(name: "Cobra pose", sanskrit: "Bhujangasana", instruction: "Press your hands down and lift your chest. Keep your hips on the mat.", seconds: 30, symbol: "figure.yoga", image: "yoga-cobra", effects: [.energizing]),
        YogaPose(name: "Seated twist", sanskrit: "Ardha Matsyendrasana", instruction: "Sit tall and turn gently to one side. Then swap sides.", seconds: 30, symbol: "figure.cooldown", image: "yoga-twist", effects: [.calming, .energizing]),
        YogaPose(name: "Forward fold", sanskrit: "Uttanasana", instruction: "Exhale, fold forward. Let your head hang heavy.", seconds: 30, symbol: "figure.core.training", image: "yoga-forward-fold", effects: [.calming, .restorative]),
        YogaPose(name: "Legs up the wall", sanskrit: "Viparita Karani", instruction: "Rest your legs on the wall. Let your breath slow down.", seconds: 40, symbol: "figure.pilates", image: "yoga-legs-up", effects: [.calming, .restorative])
    ]
}

let relaxationDisclaimer = "These activities support relaxation and are not a substitute for medical advice."

// Whole minutes since `start`, at least 1
func minutesSince(_ start: Date) -> Int {
    max(1, Int((Date().timeIntervalSince(start) / 60).rounded()))
}

// Calm time and sessions done today
class StressStore: ObservableObject {
    @Published var calmMinutes = 0
    @Published var sessions = 0

    func record(minutes: Int) {
        calmMinutes += minutes
        sessions += 1
    }
}
