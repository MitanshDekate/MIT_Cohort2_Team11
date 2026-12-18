import SwiftUI
import Combine

struct UserProfile: Codable {
    var name = "Mitansh"
    var dateOfBirth: Date?
    var sex: String?
    var bloodGroup: String?
    var heightCm: Double?
    var weightKg: Double?

    var firstName: String {
        name.split(separator: " ").first.map(String.init) ?? ""
    }
    var initial: String {
        let first = name.trimmingCharacters(in: .whitespaces).prefix(1).uppercased()
        return first.isEmpty ? "?" : first
    }
    var age: Int? {
        guard let dateOfBirth else { return nil }
        return Calendar.current.dateComponents([.year], from: dateOfBirth, to: Date()).year
    }
}

// The user's basic data, kept on this device
class ProfileStore: ObservableObject {
    @Published var profile: UserProfile { didSet { save() } }
    private let key = "userProfile"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode(UserProfile.self, from: data) {
            profile = saved
        } else {
            profile = UserProfile()
        }
    }

    private func save() {
        UserDefaults.standard.set(try? JSONEncoder().encode(profile), forKey: key)
    }
}
