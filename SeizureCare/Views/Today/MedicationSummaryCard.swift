import SwiftUI
import Combine

// All doses due at the same time
struct DoseSlot: Identifiable {
    enum State { case taken, skipped, dueNow, missed, upcoming }

    let time: Date
    let doses: [Dose]
    var id: Date { time }

    // A dose counts as missed one hour after its time
    static let missedAfter: TimeInterval = 60 * 60

    // Doses that are not logged yet
    var pending: [Dose] { doses.filter { $0.status == .upcoming || $0.status == .missed } }

    func state(at now: Date) -> State {
        if pending.isEmpty { return doses.contains { $0.status == .taken } ? .taken : .skipped }
        if time > now { return .upcoming }
        return now.timeIntervalSince(time) < DoseSlot.missedAfter ? .dueNow : .missed
    }
}

// Today's medication, kept short: progress, a nudge for missed doses, and one dose time.
// It shows the time that matters now. The arrows go to the other times.
// The header opens the medication details and graphs.
struct MedicationSummaryCard: View {
    @EnvironmentObject var store: MedicationStore
    let onOpen: () -> Void

    @State private var chosenTime: Date?   // nil = the card picks the time that matters now
    @State private var justLogged: Date?   // time that was just logged, for a short moment
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // Updates every minute, so a dose becomes due or missed while the screen is open
        TimelineView(.everyMinute) { timeline in
            content(now: max(timeline.date, Date()))
        }
        .task(id: justLogged) {
            guard let logged = justLogged else { return }
            try? await Task.sleep(for: .seconds(2.5))
            guard !Task.isCancelled else { return }
            if chosenTime == logged { show(nil) }   // still on that dose: go to the next one
            justLogged = nil
        }
    }

    private func content(now: Date) -> some View {
        let doses = store.dosesToday()
        let slots = Dictionary(grouping: doses, by: \.scheduled)
            .map { DoseSlot(time: $0.key, doses: $0.value) }
            .sorted { $0.time < $1.time }
        let taken = doses.filter { $0.status == .taken }.count
        let missed = slots.filter { $0.state(at: now) == .missed }
        let current = slots.firstIndex { $0.time == chosenTime } ?? suggestedIndex(slots, now: now)
        let showsMissed = current.map { slots[$0].state(at: now) == .missed } ?? false

        return VStack(alignment: .leading, spacing: 16) {
            header(taken: taken, total: doses.count)

            if doses.isEmpty {
                Label("No doses scheduled today", systemImage: "calendar")
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
                    .frame(minHeight: 44, alignment: .leading)
            } else {
                progress(doses, taken: taken)
                if let first = missed.first, !showsMissed {
                    nudge(missed) { show(first.time) }
                }
                if let current {
                    slotView(slots[current], state: slots[current].state(at: now),
                             previous: current > 0 ? slots[current - 1].time : nil,
                             next: current < slots.count - 1 ? slots[current + 1].time : nil)
                } else {
                    allDone(lastTime: slots.last?.time)
                }
            }
        }
        .cardStyle()
        .sensoryFeedback(.success, trigger: taken) { old, new in new > old }
        .onAppear { chosenTime = nil }   // coming back shows the time that matters now
    }

    // Due now first, then a missed time, then the next one
    private func suggestedIndex(_ slots: [DoseSlot], now: Date) -> Int? {
        let wanted: [DoseSlot.State] = [.dueNow, .missed, .upcoming]
        for state in wanted {
            if let index = slots.firstIndex(where: { $0.state(at: now) == state }) { return index }
        }
        return nil
    }

    private func show(_ time: Date?) {
        withAnimation(reduceMotion ? nil : .snappy) { chosenTime = time }
    }

    // MARK: Header and progress

    private func header(taken: Int, total: Int) -> some View {
        Button(action: onOpen) {
            HStack(spacing: 8) {
                Label {
                    Text("Medication").font(.headline).foregroundColor(.primaryText)
                } icon: {
                    Image(systemName: "pills")
                        .foregroundColor(.primaryPurple)
                        .frame(width: 36, height: 36)
                        .background(Color.lavenderTint)
                        .clipShape(Circle())
                }
                Spacer(minLength: 0)
                if total > 0 {
                    Text("\(taken) of \(total) taken")
                        .font(.subheadline)
                        .foregroundColor(.secondaryText)
                }
                GlassChevron(size: 28)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens medication details")
    }

    // One bar for each dose today
    private func progress(_ doses: [Dose], taken: Int) -> some View {
        HStack(spacing: 6) {
            ForEach(doses) { dose in
                ProgressView(value: dose.status == .taken ? 1.0 : 0.0)
                    .tint(.primaryPurple)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Doses taken today")
        .accessibilityValue("\(taken) of \(doses.count)")
    }

    // MARK: Nudge for missed doses

    // One line. Hidden while the missed time itself is shown.
    private func nudge(_ slots: [DoseSlot], onReview: @escaping () -> Void) -> some View {
        let count = slots.reduce(0) { $0 + $1.pending.count }

        return Button(action: onReview) {
            HStack(spacing: 10) {
                Image(systemName: "bell.badge").foregroundColor(.warningRed)
                Text(count == 1 ? "1 missed dose" : "\(count) missed doses").foregroundColor(.primaryText)
                Spacer(minLength: 0)
                Text("Review").foregroundColor(.primaryPurple)
            }
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(Color.warningBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: One dose time

    private func slotView(_ slot: DoseSlot, state: DoseSlot.State, previous: Date?, next: Date?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Text(title(for: state))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(color(for: state))
                Spacer(minLength: 0)
                arrow("chevron.left", label: "Earlier dose", to: previous)
                arrow("chevron.right", label: "Later dose", to: next)
            }

            // The medicine comes first, the time is smaller below it
            ForEach(slot.doses) { doseName($0) }
            Label(slot.time.text("h:mm a"), systemImage: "clock")
                .font(.subheadline)
                .foregroundColor(.secondaryText)

            if state == .missed {
                Text("Took it? Mark it as taken. If not, follow your doctor\u{2019}s advice.")
                    .font(.footnote)
                    .foregroundColor(.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }

            if slot.pending.isEmpty {
                Button("Undo") { undo(slot) }
                    .font(.subheadline.weight(.semibold))
                    .buttonStyle(.borderless)
                    .tint(.primaryPurple)
                    .frame(minHeight: 44)
            }

            // A later dose has no big buttons, so it stays small and is not logged by mistake
            if state == .dueNow || state == .missed {
                HStack(spacing: 10) {
                    Button { log(slot, as: .taken) } label: {
                        Text(slot.pending.count == 1 ? "Mark as Taken" : "Mark All as Taken")
                            .font(.headline)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.primaryPurple)

                    Button { log(slot, as: .skipped) } label: {
                        Text("Skip").font(.headline)
                    }
                    .buttonStyle(.bordered)
                    .tint(.secondaryText)
                }
                .controlSize(.large)
                .padding(.top, 8)
            }
        }
    }

    // Goes to another dose time of today
    private func arrow(_ symbol: String, label: String, to time: Date?) -> some View {
        Button { show(time) } label: {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundColor(time == nil ? .softLavender : .primaryPurple)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(time == nil)
        .accessibilityLabel(label)
    }

    private func allDone(lastTime: Date?) -> some View {
        HStack(spacing: 8) {
            Label("All doses logged for today", systemImage: "checkmark.circle.fill")
                .font(.subheadline)
                .foregroundColor(.secondaryText)
            Spacer(minLength: 0)
            arrow("chevron.left", label: "Earlier dose", to: lastTime)
        }
        .frame(minHeight: 44)
    }

    // Name of a medicine. The checkmark is not a button: it only shows that the dose was taken.
    private func doseName(_ dose: Dose) -> some View {
        HStack(spacing: 8) {
            Text(dose.medicationName)
                .font(.title2.bold())
                .foregroundColor(.primaryText)
                .fixedSize(horizontal: false, vertical: true)
            if dose.status == .taken {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.primaryPurple)
                    .transition(.scale.combined(with: .opacity))
            }
            if dose.status == .skipped {
                Text("Skipped").font(.subheadline).foregroundColor(.secondaryText)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(dose.medicationName)
        .accessibilityValue(dose.status == .taken || dose.status == .skipped ? dose.status.rawValue : "Not logged")
    }

    // Logs what is left at this time. The checkmark shows for a moment, then the card goes to the next dose.
    private func log(_ slot: DoseSlot, as status: DoseStatus) {
        withAnimation(reduceMotion ? nil : .snappy) {
            for dose in slot.pending { store.log(dose, as: status) }
            chosenTime = slot.time
        }
        justLogged = slot.time
    }

    private func undo(_ slot: DoseSlot) {
        justLogged = nil
        withAnimation(reduceMotion ? nil : .snappy) {
            for dose in slot.doses { store.log(dose, as: nil) }
            chosenTime = slot.time
        }
    }

    // MARK: Look of each state

    private func color(for state: DoseSlot.State) -> Color {
        switch state {
        case .dueNow, .taken: return .primaryPurple
        case .missed: return Color(hex: 0xC9283A)   // darker than warningRed, so small text is easy to read
        case .skipped, .upcoming: return .secondaryText
        }
    }

    private func title(for state: DoseSlot.State) -> String {
        switch state {
        case .taken: return "Taken"
        case .skipped: return "Skipped"
        case .dueNow: return "Due now"
        case .missed: return "Missed"
        case .upcoming: return "Upcoming"
        }
    }
}

#Preview {
    ScrollView {
        MedicationSummaryCard {}.padding(20)
    }
    .background(Color.appBackground)
    .environmentObject(MedicationStore())
}
