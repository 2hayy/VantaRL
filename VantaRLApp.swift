import SwiftUI

@main
struct VantaRLApp: App {
    var body: some Scene {
        WindowGroup {
            DashboardView()
                .preferredColorScheme(.dark)
        }
        .windowStyle(.hiddenTitleBar)
    }
}

struct DashboardView: View {
    @State private var selectedTab = "Garage"
    private let tabs = ["Garage", "Overlay", "Training", "Settings"]

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Text("VR").font(.system(size: 28, weight: .black, design: .rounded))
                Text("VantaRL").font(.headline)
                Divider().padding(.vertical, 8)
                ForEach(tabs, id: \.self) { tab in
                    Button { selectedTab = tab } label: {
                        HStack {
                            Text(tab)
                            Spacer()
                            if selectedTab == tab { Image(systemName: "chevron.right") }
                        }
                        .padding(10)
                        .background(selectedTab == tab ? Color.white.opacity(0.12) : .clear)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
                Text("GFN companion • Preview build")
                    .font(.caption2).foregroundStyle(.secondary)
            }
            .padding(18)
            .frame(width: 190)
            .background(Color.black.opacity(0.25))

            VStack(alignment: .leading, spacing: 18) {
                Text(selectedTab).font(.largeTitle.bold())
                if selectedTab == "Garage" {
                    Text("Cosmetic concept preview")
                        .font(.title3.weight(.semibold))
                    Text("Organise ideas for car bodies, decals, wheels, boosts and titles. These are previews only; this app cannot apply cosmetics inside Rocket League on GeForce NOW.")
                        .foregroundStyle(.secondary)
                    HStack(spacing: 12) {
                        garageCard("Car bodies", "Octane • Fennec • Dominus")
                        garageCard("Decals & finishes", "Save visual combinations")
                        garageCard("Boosts & wheels", "Build a look")
                    }
                } else if selectedTab == "Overlay" {
                    Text("Overlay prototype")
                        .font(.title3.weight(.semibold))
                    Text("GFN does not provide live Rocket League telemetry to this app. Boost and speed readings are not available yet; no values will be faked.")
                        .foregroundStyle(.secondary)
                    Label("Telemetry: not connected", systemImage: "info.circle")
                        .padding().background(.white.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 10))
                } else if selectedTab == "Training" {
                    Text("Training tools")
                        .font(.title3.weight(.semibold))
                    Text("A place for practice notes and links to your own training routines. Direct game control is not available through GFN.")
                        .foregroundStyle(.secondary)
                } else {
                    Text("Appearance and behaviour")
                        .font(.title3.weight(.semibold))
                    Text("Initial prototype. Theme and overlay controls will be added after the basic app builds.")
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(28)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(minWidth: 850, minHeight: 520)
        .background(Color(red: 0.07, green: 0.08, blue: 0.10))
        .foregroundStyle(.white)
    }

    private func garageCard(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            RoundedRectangle(cornerRadius: 10)
                .fill(.white.opacity(0.06))
                .frame(height: 100)
                .overlay(Image(systemName: "car.side").font(.system(size: 34)).foregroundStyle(.secondary))
            Text(title).font(.headline)
            Text(detail).font(.caption).foregroundStyle(.secondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
