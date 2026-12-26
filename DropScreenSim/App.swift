
import SwiftUI
import CoreMotion

@main
struct DropScreenSimApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @StateObject private var detector = DropDetector()
    @State private var showSettings = false
    @State private var sensitivity = 1.0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.10, green: 0.20, blue: 0.38),
                    Color(red: 0.36, green: 0.20, blue: 0.48),
                    Color(red: 0.08, green: 0.12, blue: 0.25)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Text(Date.now, style: .time)
                        .font(.system(size: 15, weight: .semibold))

                    Spacer()

                    Image(systemName: "antenna.radiowaves.left.and.right")
                    Image(systemName: "wifi")
                    Image(systemName: "battery.100")
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 26)
                .padding(.top, 12)

                Spacer()

                Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))

                Text(Date.now, style: .time)
                    .font(.system(size: 72, weight: .light, design: .rounded))
                    .foregroundStyle(.white)

                Spacer()

                LazyVGrid(
                    columns: Array(
                        repeating: GridItem(.flexible(), spacing: 22),
                        count: 4
                    ),
                    spacing: 25
                ) {
                    appIcon("message.fill", "Messages", .green)
                    appIcon("phone.fill", "Phone", .green)
                    appIcon("safari.fill", "Safari", .blue)
                    appIcon("music.note", "Music", .pink)
                    appIcon("photo.fill", "Photos", .white)
                    appIcon("camera.fill", "Camera", .gray)
                    appIcon("gear", "Settings", .gray)
                    appIcon("cloud.fill", "Weather", .cyan)
                }
                .padding(.horizontal, 26)

                Spacer()

                HStack(spacing: 20) {
                    appIcon("phone.fill", "", .green)
                    appIcon("message.fill", "", .green)
                    appIcon("safari.fill", "", .blue)
                    appIcon("music.note", "", .pink)
                }
                .padding(.vertical, 13)
                .padding(.horizontal, 24)
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: 30)
                )
                .padding(.bottom, 28)

                VStack(spacing: 8) {
                    HStack {
                        Circle()
                            .fill(detector.isMonitoring ? .green : .orange)
                            .frame(width: 8, height: 8)

                        Text(
                            detector.isMonitoring
                            ? "Đang theo dõi chuyển động"
                            : "Chưa bật cảm biến"
                        )

                        Spacer()

                        Button {
                            showSettings = true
                        } label: {
                            Image(systemName: "slider.horizontal.3")
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.9))

                    HStack {
                        Button(
                            detector.isMonitoring
                            ? "Tạm dừng"
                            : "Bắt đầu theo dõi"
                        ) {
                            if detector.isMonitoring {
                                detector.stop()
                            } else {
                                detector.start(sensitivity: sensitivity)
                            }
                        }
                        .buttonStyle(.borderedProminent)

                        Button("Thử hiệu ứng") {
                            detector.triggerDemo()
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 12)
            }

            if detector.damageShown {
                DamageOverlay {
                    withAnimation(.easeOut(duration: 0.35)) {
                        detector.reset()
                    }
                }
                .transition(.opacity)
            }
        }
        .statusBarHidden(true)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showSettings) {
            NavigationStack {
                Form {
                    Section("Độ nhạy phát hiện") {
                        Slider(
                            value: $sensitivity,
                            in: 0.6...1.8,
                            step: 0.1
                        )

                        Text(
                            String(
                                format: "%.1fx — càng thấp càng dễ kích hoạt",
                                sensitivity
                            )
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }

                    Section {
                        Text(
                            "Ứng dụng chỉ theo dõi khi đang mở ở màn hình này. " +
                            "iOS không đảm bảo app được chạy nền liên tục, " +
                            "nên không thể cam kết phát hiện mọi cú rơi."
                        )
                    }

                    Section {
                        Button("Xong") {
                            showSettings = false
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .navigationTitle("Cài đặt mô phỏng")
            }
            .presentationDetents([.medium])
        }
        .onAppear {
            detector.start(sensitivity: sensitivity)
        }
        .onChange(of: sensitivity) { value in
            if detector.isMonitoring {
                detector.start(sensitivity: value)
            }
        }
    }

    private func appIcon(
        _ symbol: String,
        _ title: String,
        _ color: Color
    ) -> some View {
        VStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.system(size: 27, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: 58, height: 58)
                .background(
                    LinearGradient(
                        colors: [
                            color.opacity(0.95),
                            color.opacity(0.65)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: RoundedRectangle(cornerRadius: 14)
                )
                .shadow(
                    color: .black.opacity(0.18),
                    radius: 6,
                    y: 3
                )

            if !title.isEmpty {
                Text(title)
                    .font(.system(size: 11))
                    .foregroundStyle(.white)
                    .lineLimit(1)
            }
        }
    }
}

final class DropDetector: ObservableObject {
    private let motion = CMMotionManager()
    private var wasInFreeFall = false
    private var freeFallAt: Date?
    private var sensitivity = 1.0

    @Published var isMonitoring = false
    @Published var damageShown = false

    func start(sensitivity: Double) {
        self.sensitivity = sensitivity

        guard motion.isAccelerometerAvailable else {
            isMonitoring = false
            return
        }

        stop()
        isMonitoring = true
        motion.accelerometerUpdateInterval = 0.02

        motion.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let self, let acceleration = data?.acceleration else {
                return
            }

            let magnitude = sqrt(
                acceleration.x * acceleration.x +
                acceleration.y * acceleration.y +
                acceleration.z * acceleration.z
            )

            let now = Date()

            if magnitude < 0.35 / self.sensitivity {
                self.wasInFreeFall = true
                self.freeFallAt = now
            } else if self.wasInFreeFall,
                      let start = self.freeFallAt,
                      now.timeIntervalSince(start) < 1.2,
                      magnitude > 2.3 * self.sensitivity {
                self.wasInFreeFall = false
                self.freeFallAt = nil
                self.triggerDrop()
            } else if let start = self.freeFallAt,
                      now.timeIntervalSince(start) > 1.2 {
                self.wasInFreeFall = false
                self.freeFallAt = nil
            }
        }
    }

    func stop() {
        motion.stopAccelerometerUpdates()
        isMonitoring = false
        wasInFreeFall = false
        freeFallAt = nil
    }

    private func triggerDrop() {
        withAnimation(.easeIn(duration: 0.4)) {
            damageShown = true
        }
        stop()
    }

    func triggerDemo() {
        withAnimation(.easeIn(duration: 0.4)) {
            damageShown = true
        }
        stop()
    }

    func reset() {
        damageShown = false
        start(sensitivity: sensitivity)
    }
}

struct DamageOverlay: View {
    let onReset: () -> Void

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.opacity(0.12)
                    .ignoresSafeArea()

                Ellipse()
                    .fill(Color.black.opacity(0.96))
                    .frame(
                        width: geo.size.width * 0.72,
                        height: geo.size.height * 0.48
                    )
                    .blur(radius: 18)
                    .rotationEffect(.degrees(-24))
                    .position(
                        x: geo.size.width * 0.98,
                        y: geo.size.height * 0.04
                    )

                Ellipse()
                    .fill(Color.black)
                    .frame(
                        width: geo.size.width * 0.52,
                        height: geo.size.height * 0.34
                    )
                    .rotationEffect(.degrees(-32))
                    .position(
                        x: geo.size.width * 1.02,
                        y: geo.size.height * 0.02
                    )

                Canvas { context, size in
                    for i in 0..<19 {
                        let x = size.width * (
                            0.52 + CGFloat(i % 7) * 0.075
                        )

                        var path = Path()
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(
                            to: CGPoint(
                                x: x + CGFloat((i % 3) - 1) * 9,
                                y: size.height * (
                                    0.2 + CGFloat(i % 6) * 0.12
                                )
                            )
                        )

                        context.stroke(
                            path,
                            with: .color(
                                .white.opacity(i % 3 == 0 ? 0.85 : 0.35)
                            ),
                            lineWidth: i % 4 == 0 ? 2.2 : 0.8
                        )
                    }

                    for i in 0..<12 {
                        var path = Path()
                        let x = size.width * (
                            0.62 + CGFloat(i % 5) * 0.075
                        )

                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(
                            to: CGPoint(
                                x: x - 30 + CGFloat(i % 4) * 17,
                                y: size.height * (
                                    0.22 + CGFloat(i % 5) * 0.11
                                )
                            )
                        )

                        context.stroke(
                            path,
                            with: .color(.black.opacity(0.95)),
                            lineWidth: CGFloat(i % 3 + 1)
                        )
                    }
                }

                VStack {
                    Spacer()

                    Text("MÔ PHỎNG MÀN HÌNH BỊ HỎNG")
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(
                            .black.opacity(0.65),
                            in: Capsule()
                        )

                    Button(action: onReset) {
                        Label(
                            "Khôi phục màn hình",
                            systemImage: "arrow.counterclockwise"
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.white)
                    .foregroundStyle(.black)
                    .padding(.bottom, 34)
                }
            }
            .ignoresSafeArea()
        }
    }
}
