import SwiftUI
import Combine

// The building blocks of an article page
enum ArticleBlock {
    case paragraph(heading: String, text: String)
    case research(stat: String, text: String)               // "What research says" box
    case numbered(heading: String, items: [String])
    case checklist(heading: String, items: [String])
    case dont(heading: String, items: [String])              // things not to do
    case warning(heading: String, items: [String])           // red box
    case quote(heading: String, text: String)
}

struct Article: Identifiable {
    let id: String
    let category: String
    let title: String
    let minutes: Int
    let imageName: String          // from Articles.xcassets
    let intro: String
    let blocks: [ArticleBlock]
    let readNextID: String?
    let sources: [String]
}

// Articles shown in Insights on the Today screen (text from the design)
enum ArticleData {
    static let all = [friend, friendsSeizure, exam, travel, flashing, doctor, bedtime, medicine, calm]

    static func article(_ id: String) -> Article? {
        all.first { $0.id == id }
    }

    static let friend = Article(
        id: "friend", category: "Friends", title: "How to tell a friend about epilepsy", minutes: 3,
        imageName: "article-friend",
        intro: "You decide who to tell, when, and how much. There is no right time and no rule that you must.",
        blocks: [
            .research(stat: "86%", text: "In a study of 101 children and teenagers with epilepsy, 86% had told at least some friends. Trust was the main reason."),
            .numbered(heading: "Before you talk", items: [
                "Start with one person you trust.",
                "Pick a quiet moment, not a party or a busy corridor.",
                "Decide the one thing you want them to know."]),
            .quote(heading: "You could say", text: "“I have epilepsy. Sometimes my brain sends mixed signals and I have a seizure. It usually stops by itself. If it happens, stay with me and time it.”"),
            .paragraph(heading: "They may have questions", text: "Many friends react with kindness or want to know more. It’s fine to say “I don’t know” or “I’d rather not talk about that.”"),
            .paragraph(heading: "If it goes badly", text: "Some people don’t understand epilepsy yet. That is not your fault. Talk to someone you trust about how it felt.")
        ],
        readNextID: "friendsSeizure",
        sources: ["Jeschke and others, European Journal of Pediatrics, 2020"])

    static let friendsSeizure = Article(
        id: "friendsSeizure", category: "First aid", title: "What friends can do during a seizure", minutes: 2,
        imageName: "article-friends-seizure",
        intro: "These steps are for a seizure with shaking. Most stop by themselves. Your job is to keep the person safe.",
        blocks: [
            .numbered(heading: "Do this", items: [
                "Stay calm and look at the time.",
                "Move hard or sharp things away.",
                "Put something soft under their head. Loosen anything tight at the neck.",
                "When the shaking stops, gently roll them onto their side.",
                "Stay and talk calmly until they are fully awake."]),
            .dont(heading: "Never do this", items: [
                "Don’t hold them down.",
                "Don’t put anything in their mouth. No spoon, water or food.",
                "Don’t leave them alone."]),
            .warning(heading: "Call an ambulance (112 in India) if", items: [
                "It lasts more than 5 minutes.",
                "Another seizure starts before they wake up.",
                "They are hurt or have trouble breathing.",
                "It happened in water.",
                "It is their first seizure, or they are pregnant."]),
            .paragraph(heading: "If they have their own plan", text: "Follow it. Only give rescue medicine if you have been shown how."),
            .research(stat: "60 to 90%", text: "In surveys from several countries, this many people would put something in the person’s mouth. It can hurt them, so tell your friends.")
        ],
        readNextID: "exam",
        sources: ["Sun and others, Acta Epileptologica, 2025"])

    static let exam = Article(
        id: "exam", category: "Study", title: "Exam week without late nights", minutes: 4,
        imageName: "article-exam",
        intro: "Tiredness and stress are common seizure triggers, and exam week brings both. A little planning helps.",
        blocks: [
            .numbered(heading: "Plan your week", items: [
                "Start early and study in short blocks.",
                "Put the hardest subject where you feel most awake.",
                "Stop at the same time each night and keep your bedtime.",
                "Keep your medicine times the same, even on exam days."]),
            .checklist(heading: "On exam day", items: [
                "Take your medicine on time.",
                "Eat something before you go.",
                "Carry water and any medicine you may need."]),
            .paragraph(heading: "Ask for help early", text: "Tell a teacher or your college before exams begin. You can ask about extra time, rest breaks or a quieter room. A letter from your doctor may help."),
            .paragraph(heading: "If you have a seizure", text: "Your health comes first. Rest, tell someone, and ask the college about another date."),
            .paragraph(heading: "What we don’t know", text: "We didn’t find a study on exam weeks and epilepsy. This advice comes from epilepsy charities.")
        ],
        readNextID: "travel",
        sources: ["Epilepsy Society, For colleges and universities", "Young Epilepsy, Guide to higher education"])

    static let travel = Article(
        id: "travel", category: "Travel", title: "Travelling with your medicine", minutes: 3,
        imageName: "article-travel",
        intro: "Epilepsy doesn’t usually stop people from travelling. Good planning keeps your medicine, and you, on track.",
        blocks: [
            .checklist(heading: "Pack this", items: [
                "More medicine than you need, in case you are delayed.",
                "Medicine in its own box, in your hand luggage.",
                "A copy of your prescription, and a doctor’s letter if you have one.",
                "The name and phone number of someone to call."]),
            .numbered(heading: "Before you go", items: [
                "See your doctor some weeks before a long trip.",
                "Ask when to take your medicine if the time zone changes.",
                "Ask before taking malaria tablets. Some can trigger seizures.",
                "Check the rules for your medicine in the country you visit."]),
            .paragraph(heading: "On the way", text: "Set alarms for your doses. Plan time to rest, because tiredness is a trigger for some people. Tell the person with you what to do if you have a seizure."),
            .research(stat: "After the flight", text: "In one small, older study, seizures were more common in the week after flying than in the week before. Nobody had one in the air. So rest well when you arrive.")
        ],
        readNextID: "flashing",
        sources: ["Epilepsy Society, Travel and holidays", "Trevorrow, Seizure, 2006"])

    static let flashing = Article(
        id: "flashing", category: "Screens", title: "Do flashing lights affect you?", minutes: 3,
        imageName: "article-flashing",
        intro: "Many people think all epilepsy is caused by flashing lights. For most people with epilepsy, it isn’t.",
        blocks: [
            .research(stat: "2 to 3%", text: "About 2 to 3% of people with epilepsy react to flashing lights or patterns. It is more common in teenagers, at about 10%."),
            .paragraph(heading: "How to find out", text: "Ask your doctor. An EEG test can show if flashing light affects your brain. Don’t test yourself at home."),
            .checklist(heading: "If lights do affect you", items: [
                "Keep the room lights on when you use a screen.",
                "Turn the brightness down.",
                "Sit at least 2 metres from a TV.",
                "Take a break about every 30 minutes.",
                "Turn off autoplay for videos."]),
            .warning(heading: "If you meet a flashing light", items: [
                "Cover one eye with your whole hand straight away.",
                "Turn away from the light.",
                "Don’t just close your eyes. Light still gets through your eyelids."])
        ],
        readNextID: "doctor",
        sources: ["Kasteleijn-Nolst Trenité and others, Epilepsy & Behavior Reports, 2025"])

    static let doctor = Article(
        id: "doctor", category: "Doctor", title: "Get ready for your doctor visit", minutes: 2,
        imageName: "article-doctor",
        intro: "Doctor visits are often short. A few notes help you use the time well.",
        blocks: [
            .checklist(heading: "Bring this", items: [
                "Dates of your seizures, how long they lasted, and what happened before.",
                "Any doses you missed.",
                "How you have been sleeping and feeling.",
                "A video of a seizure, if someone has one and you agree."]),
            .research(stat: "About 6 in 10", text: "In a hospital study, people wrote down only about 6 in 10 of their seizures, in an app or on paper. Ask family or friends what they have seen too."),
            .numbered(heading: "Questions you can ask", items: [
                "Is my medicine working as you expected?",
                "What should I do if I miss a dose?",
                "Is it safe for me to swim, cycle or drive?",
                "What should my friends do if I have a seizure?"]),
            .paragraph(heading: "Before you leave", text: "Say the plan back in your own words. Write down the next date. Keep going to your visits, even when you feel well."),
            .warning(heading: "Don’t wait for the visit if", items: [
                "You have more seizures than usual, or a new kind.",
                "Your medicine makes you feel very unwell or gives you a rash."])
        ],
        readNextID: "bedtime",
        sources: ["Zabler and others, Scientific Reports, 2024"])

    static let bedtime = Article(
        id: "bedtime", category: "Sleep", title: "Why a regular bedtime matters", minutes: 3,
        imageName: "article-bedtime",
        intro: "Sleep and epilepsy are closely linked. You don’t need perfect nights. A steady sleep time is a good place to start.",
        blocks: [
            .research(stat: "14 of 34", text: "In one small study, 14 of 34 people had a change in their usual bed or wake time before seizures. Only 5 had a change in how long they slept."),
            .paragraph(heading: "What this means", text: "A small study can’t say what will happen to you. But it suggests that regular times may matter, not only long nights."),
            .numbered(heading: "Try this tonight", items: [
                "Pick a bedtime you can keep on most days, weekends too.",
                "Set an alarm for going to bed, not only for waking up.",
                "Put your phone away half an hour before.",
                "If you take medicine at night, take it when you brush your teeth."]),
            .paragraph(heading: "If you had a bad night", text: "One short night doesn’t mean you will have a seizure. Take your medicine on time, rest when you can, and note it in the app."),
            .paragraph(heading: "When to ask your doctor", text: "Tell your doctor if you often can’t sleep, feel sleepy all day, or have seizures at night. Don’t take sleeping tablets without asking first.")
        ],
        readNextID: "medicine",
        sources: ["Stirling and others, Brain, 2022", "Dell and others, eClinicalMedicine, 2021"])

    static let medicine = Article(
        id: "medicine", category: "Medicine", title: "Make medicine part of your day", minutes: 4,
        imageName: "article-medicine",
        intro: "Remembering medicine every day is hard for everyone. A simple plan works better than trying harder.",
        blocks: [
            .research(stat: "93%", text: "In one study, people who planned when and where to take their medicine took 93% of their doses. People without a plan took 79%."),
            .numbered(heading: "Make your plan", items: [
                "Choose a time you are always awake, like breakfast.",
                "Choose a place, like the kitchen table.",
                "Join it to something you already do, like brushing your teeth.",
                "Say it in one line: “After breakfast, at the table, I take my medicine.”"]),
            .numbered(heading: "Make it easier", items: [
                "Use a pill box, so you can see if today’s dose is gone.",
                "Turn on reminders in the app.",
                "Order more before you run out."]),
            .warning(heading: "If you miss a dose", items: [
                "Don’t take extra to make up for it.",
                "Follow the plan you made with your doctor. If you don’t have one, call your doctor or pharmacist.",
                "Never stop your medicine on your own, even if you feel well."])
        ],
        readNextID: "calm",
        sources: ["Al-aqeel and others, Cochrane Review, 2020"])

    static let calm = Article(
        id: "calm", category: "Stress", title: "Five calm minutes before class", minutes: 2,
        imageName: "article-calm",
        intro: "Many people with epilepsy say stress is one of their triggers. This short exercise can help you feel calmer.",
        blocks: [
            .numbered(heading: "Try it now", items: [
                "Sit down with both feet on the floor.",
                "Breathe in gently through your nose, then out slowly. Keep it soft, never fast or deep.",
                "Squeeze your hands for five seconds, then let go.",
                "Do the same with your shoulders, then your legs.",
                "Finish with five slow, quiet breaths."]),
            .paragraph(heading: "If you feel dizzy", text: "Stop and breathe normally. Fast breathing can trigger seizures in some people, so keep every breath gentle."),
            .research(stat: "66 adults", text: "In one study, adults with epilepsy practised muscle relaxation every day and felt less stressed. Seizures went down, but they also went down in the group that did a different exercise."),
            .paragraph(heading: "What this means", text: "Relaxing can help with stress. It is not a treatment for seizures, so keep taking your medicine.")
        ],
        readNextID: "friend",
        sources: ["Haut and others, Neurology, 2018"])
}
