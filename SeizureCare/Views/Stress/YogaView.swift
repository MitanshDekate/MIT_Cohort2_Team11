import SwiftUI
import Combine

// Yoga: big picture on top, then the poses picked for today and all poses (collapsed until opened)
struct YogaView: View {
    @EnvironmentObject var feelings: FeelingStore

    @State private var showAllPoses = false

    private let allPoses = YogaData.poses

    // Recommended from today's stress and fatigue
    private var recommendation: (indices: [Int], reason: String) {
        let stress = feelings.today[.stress]
        let fatigue = feelings.today[.fatigue]

        let effect: PoseEffect
        let reason: String
        if stress == nil && fatigue == nil {
            effect = .calming
            reason = "Gentle poses to help you relax"
        } else {
            let stressed = ["Tense", "Anxious", "Overwhelmed"].contains(stress ?? "")
            let tired = ["Tired", "Drained", "Exhausted"].contains(fatigue ?? "")
            effect = tired ? .restorative : (stressed ? .calming : .energizing)
            let feeling = tired ? fatigue : (stress ?? fatigue)
            reason = "Because you feel \((feeling ?? "").lowercased())"
        }
        return (allPoses.indices.filter { allPoses[$0].effects.contains(effect) }, reason)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                StressPicture(name: "yoga-twist", height: 340)

                // White area over the picture
                VStack(alignment: .leading, spacing: 14) {
                    Text("Yoga")
                        .font(.largeTitle.bold())
                        .foregroundColor(.primaryText)
                        .padding(.leading, 4)
                        .accessibilityAddTraits(.isHeader)
                    pickedCard
                    allPosesCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 24)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.appBackground)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 36, topTrailingRadius: 36, style: .continuous))
                .padding(.top, -36)
            }
        }
        .ignoresSafeArea(edges: .top)
        .scrollEdgeEffectHidden(true, for: .top)
        .background {
            // Same green as the picture, seen when the page is pulled down
            VStack(spacing: 0) {
                Color(hex: 0xD8F5EC)
                Color.appBackground
            }
            .ignoresSafeArea()
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var pickedCard: some View {
        let recommended = recommendation

        return VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Picked for today").font(.title3.weight(.semibold)).foregroundColor(.primaryText)
                Text(recommended.reason).font(.subheadline).foregroundColor(.secondaryText)
            }

            VStack(spacing: 12) {
                ForEach(recommended.indices.indices, id: \.self) { position in
                    // Starts here and continues with the rest of the recommended poses
                    NavigationLink(value: StressRoute.yogaFlow(Array(recommended.indices[position...]))) {
                        PoseRow(pose: allPoses[recommended.indices[position]])
                    }
                    .buttonStyle(.plain)
                }
            }

            NavigationLink(value: StressRoute.yogaFlow(recommended.indices)) {
                Text("Start").font(.headline).frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
        }
        .padding(18)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
    }

    private var allPosesCard: some View {
        VStack(spacing: 12) {
            Button {
                withAnimation { showAllPoses.toggle() }
            } label: {
                HStack {
                    Text("All poses").font(.headline).foregroundColor(.primaryText)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(.secondaryText)
                        .rotationEffect(.degrees(showAllPoses ? 90 : 0))
                }
                .frame(minHeight: 60)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(showAllPoses ? "Open" : "Closed")

            if showAllPoses {
                ForEach(allPoses.indices, id: \.self) { index in
                    NavigationLink(value: StressRoute.yogaFlow(Array(allPoses.indices[index...]))) {
                        PoseRow(pose: allPoses[index])
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.bottom, showAllPoses ? 18 : 0)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
    }
}

struct PoseRow: View {
    let pose: YogaPose

    var body: some View {
        HStack(spacing: 14) {
            StressPicture(name: pose.image, height: 70)
                .frame(width: 96)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            VStack(alignment: .leading, spacing: 1) {
                Text(pose.name).font(.headline).foregroundColor(.primaryText)
                Text(pose.sanskrit).font(.footnote).foregroundColor(.secondaryText)
                Text("\(pose.seconds) sec").font(.footnote).foregroundColor(.secondaryText)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundColor(.secondaryText)
        }
        .contentShape(Rectangle())
    }
}
