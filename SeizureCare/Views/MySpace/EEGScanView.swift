import SwiftUI
import PhotosUI
import Combine
import Charts

// Premium: pick a photo of an EEG graph and see insights and infographics.
// PROTOTYPE: the results are sample data, not a real reading of the image.
struct EEGScanView: View {
    @State private var pickedItem: PhotosPickerItem?
    @State private var image: Image?
    @State private var analysis: EEGAnalysis?
    @State private var isAnalyzing = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if isAnalyzing {
                    ProgressView("Analyzing your EEG…")
                        .frame(maxWidth: .infinity, minHeight: 200)
                } else if let analysis, let image {
                    EEGResultView(image: image, analysis: analysis)
                } else {
                    VStack(spacing: 12) {
                        Image(systemName: "doc.viewfinder")
                            .font(.system(size: 44))
                            .foregroundColor(.primaryPurple)
                            .frame(width: 100, height: 100)
                            .background(Color.lavenderTint)
                            .clipShape(Circle())
                        Text("Scan an EEG graph").font(.title3.bold()).foregroundColor(.primaryText)
                        Text("Choose a photo of your EEG graph to see insights and infographics.")
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondaryText)
                    }
                    .padding(.top, 24)
                }

                PhotosPicker(selection: $pickedItem, matching: .images) {
                    Label(analysis == nil ? "Scan EEG graph" : "Scan another",
                          systemImage: "doc.viewfinder")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(isAnalyzing)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationTitle("EEG Insights")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: pickedItem) { _, item in
            Task { await analyze(item) }
        }
    }

    private func analyze(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        isAnalyzing = true
        analysis = nil
        let data = try? await item.loadTransferable(type: Data.self)
        image = try? await item.loadTransferable(type: Image.self)
        try? await Task.sleep(for: .seconds(1.5))
        if image != nil { analysis = EEGAnalysis.sample(seed: data?.count ?? 1) }
        isAnalyzing = false
        pickedItem = nil
    }
}

struct EEGResultView: View {
    let image: Image
    let analysis: EEGAnalysis

    private let bandColors: [Color] = [.lightPurple, .gradientPurple, .primaryPurple, .indigo, .pink]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            image
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: 200)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .cardStyle()

            Text("Brain-wave bands").font(.headline).foregroundColor(.primaryText)
            Chart(analysis.bands) { band in
                BarMark(x: .value("Share", band.percent), y: .value("Band", "\(band.name) · \(band.range)"))
                    .foregroundStyle(by: .value("Name", band.name))
                    .cornerRadius(4)
                    .annotation(position: .trailing) {
                        Text("\(band.percent)%").font(.caption).foregroundStyle(Color.secondaryText)
                    }
            }
            .chartForegroundStyleScale(domain: analysis.bands.map(\.name), range: bandColors)
            .chartLegend(.hidden)
            .chartXAxis(.hidden)
            .chartXScale(domain: 0...50)
            .frame(height: 220)
            .cardStyle()

            Text("Signal, 10 seconds").font(.headline).foregroundColor(.primaryText)
            Chart(analysis.signal) { point in
                LineMark(x: .value("Seconds", point.seconds), y: .value("µV", point.microvolts))
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(Color.primaryPurple)
            }
            .chartXAxisLabel("seconds")
            .chartYAxisLabel("µV")
            .frame(height: 180)
            .cardStyle()

            Text("Insights").font(.headline).foregroundColor(.primaryText)
            VStack(alignment: .leading, spacing: 12) {
                Label("Strongest band: \(analysis.dominant.name) (\(analysis.dominant.percent)%)",
                      systemImage: "chart.bar.fill")
                Label("Slow waves (Delta + Theta): \(analysis.slowPercent)%. Fast waves (Beta + Gamma): \(analysis.fastPercent)%.",
                      systemImage: "waveform")
                Label("Signal range: about ±\(analysis.amplitude) µV in this window.",
                      systemImage: "arrow.up.and.down")
            }
            .font(.subheadline)
            .foregroundColor(.primaryText)
            .cardStyle()

            Text("Prototype analysis using sample data. This is not a medical reading or a diagnosis. Please talk to your neurologist about your EEG results.")
                .font(.caption)
                .foregroundColor(.secondaryText)
        }
    }
}
