import SwiftUI
import Combine

// Yoga: list of poses and a button to start the whole flow
struct YogaView: View {
    var body: some View {
        List {
            Section {
                NavigationLink(value: StressRoute.yogaSession(0)) {
                    Label("Start yoga flow", systemImage: "play.fill")
                        .font(.headline)
                        .foregroundColor(.primaryPurple)
                }
            } header: {
                Text("Six gentle poses. About 3 minutes.")
            }

            Section("Poses") {
                ForEach(Array(YogaData.poses.enumerated()), id: \.element.id) { index, pose in
                    NavigationLink(value: StressRoute.yogaSession(index)) {
                        HStack(spacing: 12) {
                            Image(systemName: pose.symbol)
                                .foregroundColor(.primaryPurple)
                                .frame(width: 48, height: 48)
                                .background(Color.lavenderTint)
                                .clipShape(Circle())
                            VStack(alignment: .leading, spacing: 2) {
                                Text(pose.name).font(.headline).foregroundColor(.primaryText)
                                Text("\(pose.sanskrit) · \(pose.seconds) sec")
                                    .font(.caption).foregroundColor(.secondaryText)
                            }
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("Yoga")
    }
}
