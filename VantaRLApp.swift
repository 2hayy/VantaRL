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

struct Loadout: Codable, Identifiable {
    var id = UUID()
    var name: String
    var car: String
    var decal: String
    var wheels: String
    var boost: String
    var title: String
}

struct DashboardView: View {
    @State private var tab = "Home"
    @AppStorage("vantarL.loadouts") private var loadoutData = "[]"
    @AppStorage("vantarL.trainingNotes") private var notes = ""
    @AppStorage("vantarL.cameraFov") private var cameraFov = 110.0
    @AppStorage("vantarL.cameraDistance") private var cameraDistance = 270.0
    @AppStorage("vantarL.cameraHeight") private var cameraHeight = 100.0
    @AppStorage("vantarL.cameraAngle") private var cameraAngle = -3.0
    @State private var presetName = ""
    @State private var car = "Octane"
    @State private var decal = ""
    @State private var wheels = ""
    @State private var boost = ""
    @State private var playerTitle = ""

    private let tabs = ["Home", "Garage", "Cosmetics", "Camera", "Training", "Settings"]
    private var loadouts: [Loadout] {
        (try? JSONDecoder().decode([Loadout].self, from: Data(loadoutData.utf8))) ?? []
    }

    private let bg = Color(red: 0.055, green: 0.065, blue: 0.085)
    private let panel = Color(red: 0.095, green: 0.11, blue: 0.14)
    private let accent = Color(red: 0.38, green: 0.72, blue: 1.0)

    private func saveLoadout() {
        guard !presetName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        var values = loadouts
        values.insert(Loadout(name: presetName, car: car, decal: decal, wheels: wheels, boost: boost, title: playerTitle), at: 0)
        if let encoded = try? JSONEncoder().encode(values) {
            loadoutData = String(decoding: encoded, as: UTF8.self)
        }
        presetName = ""
    }

    private func deleteLoadout(_ item: Loadout) {
        let values = loadouts.filter { $0.id != item.id }
        if let encoded = try? JSONEncoder().encode(values) {
            loadoutData = String(decoding: encoded, as: UTF8.self)
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(tab).font(.system(size: 28, weight: .bold, design: .rounded))
                        Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("GFN COMPANION")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(1.2)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(accent.opacity(0.13))
                        .foregroundStyle(accent)
                        .clipShape(Capsule())
                }
                ScrollView {
                    Group {
                        switch tab {
                        case "Home": home
                        case "Garage": garage
                        case "Cosmetics": cosmetics
                        case "Camera": camera
                        case "Training": training
                        default: settings
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(28)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(minWidth: 900, minHeight: 620)
        .background(bg)
        .foregroundStyle(.white)
    }

    private var subtitle: String {
        switch tab {
        case "Home": "Your Rocket League companion workspace"
        case "Garage": "Build and save your favourite loadouts"
        case "Cosmetics": "Browse cosmetic ideas and build a visual reference"
        case "Camera": "Keep your preferred camera values handy"
        case "Training": "Plan sessions and keep practice notes"
        default: "App preferences and compatibility"
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 11) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(accent)
                    Text("VR").font(.system(size: 18, weight: .black, design: .rounded)).foregroundStyle(bg)
                }.frame(width: 42, height: 42)
                VStack(alignment: .leading, spacing: 2) {
                    Text("VantaRL").font(.system(size: 17, weight: .bold))
                    Text("COMPANION").font(.system(size: 9, weight: .bold)).tracking(1.5).foregroundStyle(.secondary)
                }
            }
            .padding(.bottom, 22)
            ForEach(tabs, id: \.self) { item in
                Button {
                    tab = item
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: icon(for: item)).frame(width: 18)
                        Text(item).font(.system(size: 13, weight: .medium))
                        Spacer()
                    }
                    .padding(.horizontal, 13).padding(.vertical, 12)
                    .foregroundStyle(tab == item ? .white : .secondary)
                    .background(tab == item ? accent.opacity(0.17) : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }.buttonStyle(.plain)
            }
            Spacer()
            VStack(alignment: .leading, spacing: 7) {
                Text("GEFORCE NOW").font(.system(size: 9, weight: .bold)).tracking(1.2).foregroundStyle(.secondary)
                Text("Companion mode").font(.system(size: 12, weight: .semibold))
                Text("No game files or live telemetry access.")
                    .font(.system(size: 10)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            .padding(13).frame(maxWidth: .infinity, alignment: .leading)
            .background(panel).clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(18)
        .frame(width: 205)
        .background(Color.black.opacity(0.18))
    }

    private func icon(for item: String) -> String {
        switch item {
        case "Home": "square.grid.2x2"
        case "Garage": "car.side"
        case "Cosmetics": "sparkles"
        case "Camera": "camera"
        case "Training": "target"
        default: "gearshape"
        }
    }

    private var home: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                statCard("Saved loadouts", value: "\(loadouts.count)", symbol: "car.side")
                statCard("Camera profile", value: "Saved locally", symbol: "camera")
                statCard("Practice notes", value: notes.isEmpty ? "Not started" : "In progress", symbol: "target")
            }
            HStack(spacing: 14) {
                actionCard("Garage", detail: "Create and organize cosmetic loadout ideas.", symbol: "car.side") { tab = "Garage" }
                actionCard("Camera settings", detail: "Keep a reference for your preferred camera values.", symbol: "camera") { tab = "Camera" }
            }
            infoCard(title: "Companion-only features", text: "VantaRL can save your plans and preferences on this Mac. It cannot apply cosmetics, swap maps, or read live Rocket League stats through GeForce NOW.")
        }
    }

    private func statCard(_ title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: symbol).foregroundStyle(accent).font(.title3)
            Text(value).font(.system(size: 19, weight: .bold))
            Text(title).font(.system(size: 11)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
        .padding(16).background(panel).clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func actionCard(_ title: String, detail: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: symbol).font(.title2).foregroundStyle(accent)
                Text(title).font(.system(size: 15, weight: .bold))
                Text(detail).font(.system(size: 11)).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                HStack { Text("Open").font(.system(size: 11, weight: .semibold)); Image(systemName: "arrow.right").font(.system(size: 10)) }.foregroundStyle(accent)
            }
            .frame(maxWidth: .infinity, minHeight: 145, alignment: .leading)
            .padding(17).background(panel).clipShape(RoundedRectangle(cornerRadius: 14))
        }.buttonStyle(.plain)
    }

    private var garage: some View {
        VStack(alignment: .leading, spacing: 16) {
            infoCard(title: "Loadout planner", text: "Save a reference for your preferred car and items. This does not change your Rocket League inventory or appearance.")
            VStack(alignment: .leading, spacing: 12) {
                Text("NEW LOADOUT").font(.system(size: 10, weight: .bold)).tracking(1.2).foregroundStyle(.secondary)
                TextField("Name this loadout", text: $presetName).textFieldStyle(.roundedBorder)
                VStack(alignment: .leading, spacing: 10) {
                    Text("CHOOSE A CAR").font(.system(size: 10, weight: .bold)).tracking(1.1).foregroundStyle(.secondary)
                    HStack(spacing: 14) {
                        CarBodyPreview(name: car)
                            .frame(width: 190, height: 112)
                        VStack(alignment: .leading, spacing: 8) {
                            Text(car).font(.system(size: 20, weight: .bold))
                            Text("Visual preview").font(.system(size: 11)).foregroundStyle(.secondary)
                            Picker("Car body", selection: $car) {
                                ForEach(["Octane", "Fennec", "Dominus", "Breakout", "Merc", "Batmobile", "Other"], id: \.self) { Text($0) }
                            }.pickerStyle(.menu)
                        }
                        Spacer()
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(["Octane", "Fennec", "Dominus", "Breakout", "Merc", "Batmobile"], id: \.self) { body in
                                Button { car = body } label: {
                                    VStack(spacing: 5) {
                                        CarBodyPreview(name: body).frame(width: 92, height: 54)
                                        Text(body).font(.system(size: 10, weight: .medium))
                                    }
                                    .padding(8)
                                    .background(car == body ? accent.opacity(0.18) : Color.black.opacity(0.18))
                                    .clipShape(RoundedRectangle(cornerRadius: 9))
                                    .overlay(RoundedRectangle(cornerRadius: 9).stroke(car == body ? accent : .clear, lineWidth: 1))
                                }.buttonStyle(.plain)
                            }
                        }
                    }
                }
                HStack {
                    TextField("Decal / finish", text: $decal)
                    TextField("Wheels", text: $wheels)
                }
                HStack {
                    TextField("Boost", text: $boost)
                    TextField("Player title", text: $playerTitle)
                }
                Button(action: saveLoadout) {
                    Label("Save loadout", systemImage: "plus").font(.system(size: 12, weight: .semibold))
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .background(accent).foregroundStyle(bg).clipShape(RoundedRectangle(cornerRadius: 9))
                }.buttonStyle(.plain).disabled(presetName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(18).background(panel).clipShape(RoundedRectangle(cornerRadius: 14))
            Text("SAVED LOADOUTS · \(loadouts.count)").font(.system(size: 10, weight: .bold)).tracking(1.2).foregroundStyle(.secondary)
            if loadouts.isEmpty {
                infoCard(title: "No saved loadouts yet", text: "Create one above. Your saved entries stay on this Mac.")
            } else {
                ForEach(loadouts) { item in
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(item.name).font(.system(size: 14, weight: .bold))
                            Text("\(item.car)  •  \(item.decal.isEmpty ? "No decal" : item.decal)  •  \(item.wheels.isEmpty ? "No wheels" : item.wheels)")
                                .font(.system(size: 11)).foregroundStyle(.secondary)
                            Text("Boost: \(item.boost.isEmpty ? "—" : item.boost)   /   Title: \(item.title.isEmpty ? "—" : item.title)")
                                .font(.system(size: 10)).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(role: .destructive) { deleteLoadout(item) } label: { Image(systemName: "trash") }.buttonStyle(.plain)
                    }
                    .padding(15).background(panel).clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var cosmetics: some View { CosmeticsCatalogView(accent: accent, panel: panel) }

    private var camera: some View {
        VStack(alignment: .leading, spacing: 16) {
            infoCard(title: "Camera reference", text: "Adjust these saved values to plan your setup. VantaRL cannot apply them to Rocket League through GeForce NOW.")
            VStack(spacing: 20) {
                valueSlider("Field of view", value: $cameraFov, range: 60...120, unit: "°")
                valueSlider("Distance", value: $cameraDistance, range: 100...400, unit: "")
                valueSlider("Height", value: $cameraHeight, range: 40...200, unit: "")
                valueSlider("Angle", value: $cameraAngle, range: -15...0, unit: "°")
                Button("Reset reference") {
                    cameraFov = 110; cameraDistance = 270; cameraHeight = 100; cameraAngle = -3
                }.buttonStyle(.plain).foregroundStyle(accent)
            }
            .padding(20).background(panel).clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private func valueSlider(_ label: String, value: Binding<Double>, range: ClosedRange<Double>, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label).font(.system(size: 12, weight: .medium))
                Spacer()
                Text("\(Int(value.wrappedValue))\(unit)").font(.system(size: 12, weight: .bold, design: .rounded)).foregroundStyle(accent)
            }
            Slider(value: value, in: range, step: 1).tint(accent)
        }
    }

    private var training: some View {
        VStack(alignment: .leading, spacing: 14) {
            infoCard(title: "Practice desk", text: "Use this space to plan a session and record what you want to work on.")
            TextEditor(text: $notes)
                .font(.system(size: 13))
                .scrollContentBackground(.hidden)
                .padding(12).frame(minHeight: 300)
                .background(panel).clipShape(RoundedRectangle(cornerRadius: 14))
            Text("Notes save automatically on this Mac.").font(.system(size: 11)).foregroundStyle(.secondary)
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 14) {
            infoCard(title: "Storage", text: "Loadouts, camera references, and training notes are stored locally using this app's preferences.")
            infoCard(title: "Compatibility", text: "VantaRL is a companion for Rocket League played through GeForce NOW on Mac. It does not inject into the game, alter game files, apply cosmetics, swap maps, or provide live match telemetry.")
            infoCard(title: "About", text: "VantaRL • Companion preview")
        }
    }

    private func infoCard(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title).font(.system(size: 14, weight: .bold))
            Text(text).font(.system(size: 11)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16).background(panel).clipShape(RoundedRectangle(cornerRadius: 13))
    }
}


struct CarBodyPreview: View {
    let name: String
    private var bodyColor: Color {
        switch name {
        case "Fennec": Color(red: 0.35, green: 0.75, blue: 0.95)
        case "Dominus": Color(red: 0.95, green: 0.55, blue: 0.25)
        case "Breakout": Color(red: 0.55, green: 0.85, blue: 0.45)
        case "Merc": Color(red: 0.75, green: 0.65, blue: 0.95)
        case "Batmobile": Color(white: 0.55)
        default: Color(red: 0.95, green: 0.75, blue: 0.25)
        }
    }
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10).fill(Color.black.opacity(0.22))
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                ZStack {
                    Capsule().fill(.black.opacity(0.8)).frame(width: w * 0.23, height: h * 0.22).offset(x: -w * 0.28, y: h * 0.25)
                    Capsule().fill(.black.opacity(0.8)).frame(width: w * 0.23, height: h * 0.22).offset(x: w * 0.28, y: h * 0.25)
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.08, y: h * 0.68))
                        p.addLine(to: CGPoint(x: w * 0.18, y: h * 0.48))
                        p.addLine(to: CGPoint(x: w * 0.37, y: h * 0.42))
                        p.addLine(to: CGPoint(x: w * 0.48, y: h * 0.22))
                        p.addLine(to: CGPoint(x: w * 0.69, y: h * 0.25))
                        p.addLine(to: CGPoint(x: w * 0.83, y: h * 0.51))
                        p.addLine(to: CGPoint(x: w * 0.94, y: h * 0.58))
                        p.addLine(to: CGPoint(x: w * 0.92, y: h * 0.72))
                        p.closeSubpath()
                    }.fill(bodyColor)
                    Path { p in
                        p.move(to: CGPoint(x: w * 0.42, y: h * 0.42))
                        p.addLine(to: CGPoint(x: w * 0.5, y: h * 0.28))
                        p.addLine(to: CGPoint(x: w * 0.66, y: h * 0.3))
                        p.addLine(to: CGPoint(x: w * 0.75, y: h * 0.49))
                        p.closeSubpath()
                    }.fill(Color(red: 0.12, green: 0.2, blue: 0.29))
                    Capsule().fill(.white.opacity(0.8)).frame(width: w * 0.12, height: h * 0.05).offset(x: w * 0.37, y: h * 0.02)
                }
            }.padding(8)
        }
    }
}


struct CosmeticsCatalogView: View {
 let accent: Color
 let panel: Color
 @State private var category = "Decals"
 @State private var search = ""
 @State private var selected = ""
 private let catalog: [String:[String]] = [
 "Cars":["Octane","Fennec","Dominus","Breakout","Merc","Batmobile","Dingo","Komodo"],
 "Decals":["Dune Racer","Interstellar","Mainframe","Heatwave","Dissolver","20XX","Octane: RLCS","Fennec: Ombre"],
 "Wheels":["Alpha Wheels","Cristiano","Black Dieci","Draco","Zomba","Apex","Tunica","OEM"],
 "Boosts":["Alpha Boost","Standard","Sparkles","Flamethrower","Hot Rod"],
 "Trails":["Lightspeed","Laser Wave III","Classic","Tachyon III"],
 "Goal Explosions":["Dueling Dragons","Hellfire","Reaper","Sub-Zero","Phoenix Cannon","Electroshock"],
 "Antennas":["Mage Glass III","Cuckoo Clock","Hula Girl"],
 "Player Titles":["RLCS Title","Legendary","Supersonic Legend","Season Reward"]]
 private var items:[String] { (catalog[category] ?? []).filter{$0.localizedCaseInsensitiveContains(search)} }
 var body: some View {
  VStack(alignment:.leading,spacing:16) {
   Text("Cosmetics catalogue").font(.system(size:18,weight:.bold))
   Text("Browse and save ideas. This is a visual reference only; it cannot unlock items or apply them to a GFN match.").font(.system(size:11)).foregroundStyle(.secondary)
   HStack {
    Picker("Category",selection:$category){ForEach(Array(catalog.keys).sorted(),id:\.self){Text($0).tag($0)}}
    TextField("Search cosmetics",text:$search).textFieldStyle(.roundedBorder)
   }.padding(14).background(panel).clipShape(RoundedRectangle(cornerRadius:12))
   HStack(alignment:.top,spacing:16) {
    VStack(alignment:.leading,spacing:6) {
     ForEach(items,id:\.self){item in
      Button{selected=item}{HStack{Text(item);Spacer();if selected==item{Image(systemName:"checkmark").foregroundStyle(accent)}}.padding(9).background(selected==item ? accent.opacity(0.14):Color.clear).clipShape(RoundedRectangle(cornerRadius:8))}.buttonStyle(.plain)
     }
    }.frame(maxWidth:.infinity,alignment:.leading)
    VStack(spacing:12){
     ZStack{RoundedRectangle(cornerRadius:14).fill(Color.black.opacity(0.22));Image(systemName:category=="Cars" ? "car.side.fill":category=="Goal Explosions" ? "sparkles":category=="Wheels" ? "circle.hexagongrid.fill":"paintpalette.fill").font(.system(size:52)).foregroundStyle(accent)}.frame(height:170)
     Text(selected.isEmpty ? "Select an item":selected).font(.system(size:16,weight:.bold))
     Text("Icon preview").font(.system(size:11)).foregroundStyle(.secondary)
     Button("Copy item name"){NSPasteboard.general.clearContents();NSPasteboard.general.setString(selected,forType:.string)}.buttonStyle(.plain).foregroundStyle(accent).disabled(selected.isEmpty)
    }.frame(maxWidth:.infinity).padding(16).background(panel).clipShape(RoundedRectangle(cornerRadius:14))
   }
  }
 }
}
