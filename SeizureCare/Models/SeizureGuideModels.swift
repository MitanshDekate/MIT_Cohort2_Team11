import Foundation

// One page of the Seizure Types Guide
struct SeizureGuide: Identifiable {
    let name: String
    let group: String          // "Focal" or "Generalized"
    let duration: String
    let looksLike: String
    let afterEffects: String
    let toDo: [String]
    let notToDo: [String]
    var id: String { name }

    func matches(_ search: String) -> Bool {
        let text = search.trimmingCharacters(in: .whitespaces)
        if text.isEmpty { return true }
        return [name, group, looksLike, afterEffects].contains { $0.localizedCaseInsensitiveContains(text) }
    }
}

// General first-aid information. Ask a neurologist to check it before the app is released.
enum SeizureGuideData {
    static let emergency = "Call 112 if a seizure lasts more than 5 minutes, another one starts soon after, the person is hurt or has trouble breathing, or it is their first seizure."

    static let all = [
        SeizureGuide(name: "Focal Onset Aware", group: "Focal", duration: "30 sec – 2 min",
                     looksLike: "Person stays fully awake and aware. May notice tingling, déjà vu, rising stomach sensation, sudden fear, or twitching in one hand or face.",
                     afterEffects: "Usually minimal confusion; may feel briefly tired or shaken.",
                     toDo: ["Stay with them and speak calmly", "Time the episode", "Note the sensations they describe"],
                     notToDo: ["Don’t restrain movement", "Don’t leave them alone until they feel steady"]),
        SeizureGuide(name: "Focal Onset Impaired Awareness", group: "Focal", duration: "1 – 2 min",
                     looksLike: "Person seems awake but does not respond normally. May stare, wander, smack their lips, or repeat small movements.",
                     afterEffects: "Often confused or tired, and may not remember it.",
                     toDo: ["Gently guide them away from danger", "Speak softly and calmly", "Time the episode", "Stay until they are fully alert"],
                     notToDo: ["Don’t grab or hold them down", "Don’t shout at them", "Don’t give food or drink until they are alert"]),
        SeizureGuide(name: "Generalized Tonic-Clonic", group: "Generalized", duration: "1 – 3 min",
                     looksLike: "Person loses consciousness, stiffens and falls, then the arms and legs jerk. Breathing may sound noisy.",
                     afterEffects: "Confusion, tiredness, headache or sore muscles. Recovery can take minutes to hours.",
                     toDo: ["Time the seizure", "Move hard or sharp things away", "Put something soft under their head", "Turn them gently on their side", "Stay until they are fully awake"],
                     notToDo: ["Don’t hold them down", "Don’t put anything in their mouth", "Don’t give food or drink until they are alert"]),
        SeizureGuide(name: "Absence (Typical)", group: "Generalized", duration: "5 – 20 sec",
                     looksLike: "Person suddenly goes blank and stares, as if daydreaming. Their eyelids may flutter.",
                     afterEffects: "Usually back to normal at once, and may not know it happened.",
                     toDo: ["Stay with them and keep them safe", "Repeat anything they missed", "Note how often it happens"],
                     notToDo: ["Don’t shake or shout at them", "Don’t blame them for not listening"]),
        SeizureGuide(name: "Myoclonic", group: "Generalized", duration: "1 – 2 sec",
                     looksLike: "Sudden, quick jerks, often in the arms or shoulders. Can come in clusters, often soon after waking.",
                     afterEffects: "Usually none. The person may drop or spill something.",
                     toDo: ["Reassure them", "Move hot drinks and sharp things away", "Note when the jerks happen"],
                     notToDo: ["Don’t hold the jerking arm or leg", "Don’t ignore many jerks in a row"]),
        SeizureGuide(name: "Atonic (Drop Attack)", group: "Generalized", duration: "< 15 sec",
                     looksLike: "Muscles suddenly go limp. The head may drop, or the person may fall without warning.",
                     afterEffects: "Usually recovers quickly, but may be hurt from the fall.",
                     toDo: ["Check for injuries, mainly the head and face", "Comfort them and help them sit", "Note how they fell"],
                     notToDo: ["Don’t rush them to stand up", "Don’t ignore a hit to the head"])
    ]
}
