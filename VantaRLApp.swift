import SwiftUI

@main struct VantaRLApp: App {
 var body: some Scene { WindowGroup { DashboardView().preferredColorScheme(.dark) }.windowStyle(.hiddenTitleBar) }
}
struct Preset: Codable, Identifiable {
 var id = UUID(); var name: String; var car: String; var decal: String; var wheels: String; var boost: String; var title: String
}
struct DashboardView: View {
 @State private var tab = "Garage"
 @AppStorage("vantarL.presets") private var data = "[]"
 @AppStorage("vantarL.notes") private var notes = ""
 @State private var name = ""; @State private var car = "Octane"; @State private var decal = ""; @State private var wheels = ""; @State private var boost = ""; @State private var title = ""
 let tabs = ["Garage","Overlay","Training","Settings"]
 var presets: [Preset] { (try? JSONDecoder().decode([Preset].self, from: Data(data.utf8))) ?? [] }
 func save() {
  guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
  var p = presets; p.append(Preset(name:name,car:car,decal:decal,wheels:wheels,boost:boost,title:title))
  if let d = try? JSONEncoder().encode(p) { data = String(decoding:d,as:UTF8.self) }; name = ""
 }
 func remove(_ item: Preset) {
  if let d = try? JSONEncoder().encode(presets.filter{$0.id != item.id}) { data = String(decoding:d,as:UTF8.self) }
 }
 var body: some View {
  HStack(spacing:0) {
   VStack(alignment:.leading,spacing:8) {
    Text("VR").font(.system(size:28,weight:.black,design:.rounded)); Text("VantaRL").font(.headline); Divider()
    ForEach(tabs,id:\.self) { t in Button(t){tab=t}.buttonStyle(.plain).padding(10).frame(maxWidth:.infinity,alignment:.leading).background(tab == t ? .white.opacity(0.12):.clear).clipShape(RoundedRectangle(cornerRadius:8)) }
    Spacer(); Text("GFN companion • Preview").font(.caption2).foregroundStyle(.secondary)
   }.padding(18).frame(width:190).background(.black.opacity(0.25))
   VStack(alignment:.leading,spacing:14) {
    Text(tab).font(.largeTitle.bold())
    if tab == "Garage" {
     Text("Saved cosmetic loadouts").font(.title3.bold())
     Text("These are personal planning presets; they do not apply items inside Rocket League.")
     Form {
      Section("Create preset") {
       TextField("Preset name",text:$name)
       Picker("Car body",selection:$car){ForEach(["Octane","Fennec","Dominus","Breakout","Other"],id:\.self){Text($0)}}
       TextField("Decal / finish",text:$decal); TextField("Wheels",text:$wheels); TextField("Boost",text:$boost); TextField("Player title",text:$title)
       Button("Save preset",action:save).disabled(name.trimmingCharacters(in:.whitespaces).isEmpty)
      }
      Section("Saved (\(presets.count))") {
       ForEach(presets) { p in VStack(alignment:.leading) {
        HStack { Text(p.name).bold(); Spacer(); Button(role:.destructive){remove(p)} label:{Image(systemName:"trash")} }
        Text("\(p.car) • \(p.decal.isEmpty ? "No decal":p.decal) • \(p.wheels.isEmpty ? "No wheels":p.wheels)")
        Text("Boost: \(p.boost.isEmpty ? "—":p.boost) | Title: \(p.title.isEmpty ? "—":p.title)").font(.caption)
       }.padding(.vertical,4) }
      }
     }.formStyle(.grouped)
    } else if tab == "Training" {
     Text("Practice notes — saved on this Mac")
     TextEditor(text:$notes).padding(8).background(.white.opacity(0.06)).clipShape(RoundedRectangle(cornerRadius:10))
    } else if tab == "Overlay" {
     Text("GeForce NOW does not expose live Rocket League telemetry or allow this app to change in-game cosmetics. No fake stats are shown.")
    } else {
     Text("Your presets and notes are stored locally. In-game changes and live telemetry are unavailable through GeForce NOW.")
    }
    Spacer()
   }.padding(24).frame(maxWidth:.infinity,maxHeight:.infinity,alignment:.topLeading)
  }.frame(minWidth:850,minHeight:600).background(Color(red:0.07,green:0.08,blue:0.10)).foregroundStyle(.white)
 }
}