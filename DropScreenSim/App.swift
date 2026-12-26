import SwiftUI
import CoreMotion

@main
struct DropScreenSimApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

struct ContentView: View {
    @State private var page = 0
    @State private var inkLength: CGFloat = 0
    @State private var inkActive = false
    @State private var inkStartY: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            ZStack {
                WallpaperView().ignoresSafeArea()

                VStack(spacing: 8) {
                    TabView(selection: $page) {
                        HomePageOne().tag(0)
                        HomePageTwo().tag(1)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        DockView().padding(.horizontal, 25).padding(.bottom, 8)
                    }

                    HStack(spacing: 6) {
                        Capsule().fill(page == 0 ? .white : .white.opacity(0.35)).frame(width: 18, height: 6)
                        Circle().fill(page == 1 ? .white : .white.opacity(0.35)).frame(width: 6, height: 6)
                    }
                    .padding(.bottom, 4)
                }

                InkOverlay(length: inkLength).allowsHitTesting(false)

                Color.clear
                    .contentShape(Rectangle())
                    .simultaneousGesture(
                        DragGesture(minimumDistance: 0, coordinateSpace: .local)
                            .onChanged { value in
                                guard value.startLocation.x < 105, value.startLocation.y < 155 else { return }
                                inkActive = true
                                let travel = max(0, value.location.y - value.startLocation.y)
                                inkLength = max(85, min(geo.size.height * 0.88, travel + 85))
                            }
                            .onEnded { value in
                                if value.startLocation.x < 105 && value.startLocation.y < 155 {
                                    inkActive = false
                                }
                            }
                    )
            }
            // Keep the real iOS status bar visible: iOS aligns time and system icons.
            .statusBarHidden(false)
            .preferredColorScheme(.light)
        }
    }
}

struct WallpaperView: View {
    var body: some View {
        GeometryReader { g in
            ZStack {
                LinearGradient(colors: [
                    Color(red: 0.20, green: 0.43, blue: 0.83),
                    Color(red: 0.43, green: 0.72, blue: 0.91),
                    Color(red: 0.54, green: 0.88, blue: 0.81),
                    Color(red: 0.10, green: 0.28, blue: 0.62)
                ], startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle().fill(.white.opacity(0.22)).frame(width: g.size.width * 1.1)
                    .blur(radius: 55).offset(x: g.size.width * 0.45, y: -g.size.height * 0.25)
                Circle().fill(.blue.opacity(0.24)).frame(width: g.size.width * 0.9)
                    .blur(radius: 65).offset(x: -g.size.width * 0.5, y: g.size.height * 0.35)
            }
        }
    }
}

struct HomePageOne: View {
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 13), count: 4)
    var body: some View {
        VStack(spacing: 15) {
            HStack(spacing: 12) { WeatherWidget(); CalendarWidget() }.frame(height: 178)
            LazyVGrid(columns: columns, spacing: 17) {
                AppIcon("video.fill", "FaceTime", .green)
                AppIcon("calendar", "Calendar", .white, .red)
                AppIcon("photo.on.rectangle.angled", "Photos", .white, .pink)
                AppIcon("camera", "Camera", Color(white: 0.86), .black)
                AppIcon("envelope.fill", "Mail", .white, .red)
                AppIcon("tv.fill", "TV", .black)
                AppIcon("note.text", "Notes", .yellow, .black)
                AppIcon("clock", "Clock", .white, .black)
                AppIcon("map.fill", "Maps", .white, .blue)
                AppIcon("appstore", "App Store", .blue)
                AppIcon("gearshape.fill", "Settings", .gray)
                AppIcon("wallet.pass.fill", "Wallet", .black)
                AppIcon("folder.fill", "Files", .white, .blue)
                AppIcon("location.circle.fill", "Find My", .green)
                AppIcon("waveform", "Freeform", .teal)
                AppIcon("square.grid.2x2.fill", "Utilities", .cyan)
            }
            Spacer(minLength: 0)
            Text("⌕  Search")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.white)
                .padding(.horizontal, 18).padding(.vertical, 9)
                .background(.ultraThinMaterial, in: Capsule())
        }
        .padding(.horizontal, 22).padding(.top, 22).padding(.bottom, 12)
    }
}

struct HomePageTwo: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                BatteryWidget().frame(height: 142)
                HStack(spacing: 12) { CalendarWidget(); WeatherWidget() }.frame(height: 178)
                MapWidget().frame(height: 170)
                BatteryWidget(compact: true).frame(height: 175)
                MarketWidget().frame(height: 105)
            }
            .padding(.horizontal, 22).padding(.top, 22).padding(.bottom, 16)
        }
    }
}

struct WeatherWidget: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("Ho Chi Minh City").font(.system(size: 14, weight: .semibold))
            Text("31°").font(.system(size: 43, weight: .light))
            Spacer()
            HStack(spacing: 5) {
                Image(systemName: "cloud.sun.fill").symbolRenderingMode(.palette).foregroundStyle(.yellow, .white)
                Text("Partly Cloudy").font(.system(size: 12))
            }
            Text("H:34° L:24°").font(.system(size: 11))
        }
        .foregroundStyle(.white).padding(15).frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [.blue.opacity(0.55), .white.opacity(0.35)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 25))
    }
}

struct CalendarWidget: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date.now.formatted(.dateTime.weekday(.wide)).uppercased())
                .font(.system(size: 11, weight: .bold)).foregroundStyle(.red)
            Text(Date.now.formatted(.dateTime.day())).font(.system(size: 42, weight: .light))
            Spacer()
            Text("No Events Today").font(.system(size: 13)).foregroundStyle(.white.opacity(0.6))
        }
        .foregroundStyle(.white).padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(.black.opacity(0.92), in: RoundedRectangle(cornerRadius: 25))
    }
}

struct BatteryWidget: View {
    var compact = false
    var body: some View {
        HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: compact ? 16 : 10) {
                ZStack {
                    Circle().stroke(.white.opacity(0.14), lineWidth: 7)
                    Circle().trim(from: 0, to: 0.8)
                        .stroke(.green, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Image(systemName: "iphone").font(.system(size: 21)).foregroundStyle(.white)
                }
                .frame(width: compact ? 72 : 78, height: compact ? 72 : 78)
                Text("80%").font(.system(size: compact ? 34 : 20, weight: .light)).foregroundStyle(.white)
            }
            if !compact {
                ForEach(0..<3, id: \.self) { _ in
                    Circle().stroke(.white.opacity(0.10), lineWidth: 7).frame(width: 68, height: 68)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(20).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 25))
        .overlay(RoundedRectangle(cornerRadius: 25).stroke(.white.opacity(0.12), lineWidth: 1))
    }
}

struct MapWidget: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [.teal.opacity(0.85), .blue.opacity(0.75)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            Path { p in
                p.move(to: CGPoint(x: 0, y: 35))
                p.addCurve(to: CGPoint(x: 330, y: 140), control1: CGPoint(x: 100, y: 5), control2: CGPoint(x: 210, y: 180))
                p.move(to: CGPoint(x: 30, y: 155))
                p.addCurve(to: CGPoint(x: 360, y: 15), control1: CGPoint(x: 120, y: 120), control2: CGPoint(x: 240, y: 5))
            }.stroke(.white.opacity(0.5), lineWidth: 2)
            VStack {
                HStack { Text("Baton Rouge"); Spacer(); Text("Jacksonville") }
                Spacer()
                HStack { Text("New Orleans"); Spacer(); Text("Tampa") }
            }
            .font(.system(size: 10, weight: .medium)).foregroundStyle(.white).padding(14)
            HStack {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                    Image(systemName: "fork.knife")
                }
                .font(.system(size: 18, weight: .semibold)).foregroundStyle(.white)
                .padding(13).background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 18))
            }.padding(12)
        }
        .clipShape(RoundedRectangle(cornerRadius: 25))
    }
}

struct MarketWidget: View {
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("▲ Dow Jones").font(.system(size: 15, weight: .bold))
                Text("Dow Jones Industrial Average").font(.system(size: 11)).foregroundStyle(.white.opacity(0.65))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 7) {
                Text("50,539").font(.system(size: 16, weight: .semibold))
                Text("+432.69").font(.system(size: 13, weight: .bold)).foregroundStyle(.green)
            }
        }
        .foregroundStyle(.white).padding(18)
        .background(.black.opacity(0.88), in: RoundedRectangle(cornerRadius: 25))
    }
}

struct AppIcon: View {
    let symbol: String
    let name: String
    let color: Color
    var foreground: Color = .white

    init(_ symbol: String, _ name: String, _ color: Color, _ foreground: Color = .white) {
        self.symbol = symbol; self.name = name; self.color = color; self.foreground = foreground
    }

    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: symbol).font(.system(size: 29, weight: .medium)).foregroundStyle(foreground)
                .frame(maxWidth: .infinity).frame(height: 62)
                .background(color.gradient, in: RoundedRectangle(cornerRadius: 17))
                .shadow(color: .black.opacity(0.12), radius: 5, y: 3)
            Text(name).font(.system(size: 10)).foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.8)
        }
    }
}

struct DockView: View {
    var body: some View {
        HStack(spacing: 0) {
DockIcon(symbol: "phone.fill", color: .green)
DockIcon(symbol: "safari.fill", color: .blue)
DockIcon(symbol: "message.fill", color: .green)
DockIcon(symbol: "music.note", color: .pink)
        }
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 32))
        .overlay(RoundedRectangle(cornerRadius: 32).stroke(.white.opacity(0.18), lineWidth: 1))
    }
}

struct DockIcon: View {
    let symbol: String
    let color: Color
    var body: some View {
        Image(systemName: symbol).font(.system(size: 29, weight: .semibold)).foregroundStyle(.white)
            .frame(maxWidth: .infinity).frame(height: 62)
            .background(color.gradient, in: RoundedRectangle(cornerRadius: 17))
            .padding(.horizontal, 7)
    }
}

struct InkOverlay: View {
    let length: CGFloat
    var body: some View {
        GeometryReader { proxy in
            if length > 0 {
                Canvas { context, size in
                    let w: CGFloat = 42
                    let endY = min(length, size.height * 0.9)
                    var ink = Path()
                    ink.move(to: CGPoint(x: 0, y: 0))
                    ink.addCurve(to: CGPoint(x: w * 0.72, y: endY),
                                 control1: CGPoint(x: w * 1.05, y: endY * 0.18),
                                 control2: CGPoint(x: -w * 0.25, y: endY * 0.72))
                    ink.addCurve(to: CGPoint(x: 0, y: 0),
                                 control1: CGPoint(x: w * 0.25, y: endY * 0.82),
                                 control2: CGPoint(x: -w * 0.35, y: endY * 0.22))
                    ink.closeSubpath()
                    context.fill(ink, with: .color(.black.opacity(0.97)))
                    for i in 0..<8 {
                        let x = CGFloat(i) * 7 + 4
                        let y = min(endY, CGFloat(i) * endY / 8 + 18)
                        let d = CGFloat(i % 3 + 2)
                        context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: d, height: d * 1.8)),
                                     with: .color(.black))
                    }
                    var glint = Path()
                    glint.move(to: CGPoint(x: 6, y: 10))
                    glint.addCurve(to: CGPoint(x: 9, y: endY * 0.65),
                                   control1: CGPoint(x: 13, y: endY * 0.2),
                                   control2: CGPoint(x: 2, y: endY * 0.45))
                    context.stroke(glint, with: .color(.white.opacity(0.08)), lineWidth: 1.5)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
        .ignoresSafeArea()
    }
}
