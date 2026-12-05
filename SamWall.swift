
import SwiftUI
import Photos
import UIKit

@main
struct SamWallApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

enum WallpaperStyle: String, CaseIterable, Identifiable {
    case aurora = "Aurora"
    case liquid = "Liquid"
    case particles = "Particles"
    case cosmos = "Cosmos"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .aurora: return "sparkles"
        case .liquid: return "drop.fill"
        case .particles: return "circle.hexagongrid.fill"
        case .cosmos: return "moon.stars.fill"
        }
    }
}

struct ContentView: View {
    @State private var style: WallpaperStyle = .aurora
    @State private var speed: Double = 1.0
    @State private var intensity: Double = 0.7
    @State private var selectedColor = 0
    @State private var showSaved = false
    @State private var saving = false
    @State private var fullScreen = false

    private let colors: [[Color]] = [
        [.blue, .purple, .cyan],
        [.pink, .purple, .orange],
        [.green, .cyan, .blue],
        [.red, .orange, .purple],
        [.black, .blue, .purple]
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    header

                    wallpaperPreview
                        .padding(.horizontal, 18)

                    styleSelector
                    colorSelector
                    settingsPanel
                    saveButton

                    Text("SAMWALL • CREATE YOUR WORLD")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(3)
                        .foregroundStyle(.white.opacity(0.35))
                        .padding(.bottom, 24)
                }
                .padding(.top, 12)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.035, green: 0.035, blue: 0.09),
                        Color(red: 0.08, green: 0.045, blue: 0.13),
                        .black
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .toolbar(.hidden, for: .navigationBar)
            .alert("Saved!", isPresented: $showSaved) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Your wallpaper has been saved to Photos.")
            }
            .fullScreenCover(isPresented: $fullScreen) {
                fullScreenPreview
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("SAMWALL")
                    .font(.system(size: 28, weight: .black))
                    .tracking(3)

                Text("Create animated wallpapers")
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.55))
            }

            Spacer()

            Image(systemName: "sparkles")
                .font(.system(size: 24))
                .foregroundStyle(.cyan)
                .padding(14)
                .background(.white.opacity(0.07))
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .padding(.horizontal, 22)
    }

    private var wallpaperPreview: some View {
        ZStack(alignment: .bottom) {
            WallpaperCanvas(
                style: style,
                colors: colors[selectedColor],
                speed: speed,
                intensity: intensity
            )

            HStack {
                Label(style.rawValue, systemImage: style.symbol)
                    .font(.system(size: 12, weight: .semibold))

                Spacer()

                Button {
                    fullScreen = true
                } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.system(size: 14, weight: .bold))
                        .padding(10)
                        .background(.black.opacity(0.35))
                        .clipShape(Circle())
                }
            }
            .foregroundStyle(.white)
            .padding(15)
            .background(
                LinearGradient(
                    colors: [.clear, .black.opacity(0.65)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
        .frame(height: 440)
        .clipShape(RoundedRectangle(cornerRadius: 30))
        .overlay {
            RoundedRectangle(cornerRadius: 30)
                .stroke(.white.opacity(0.13), lineWidth: 1)
        }
        .shadow(
            color: colors[selectedColor][0].opacity(0.25),
            radius: 25
        )
    }

    private var styleSelector: some View {
        VStack(alignment: .leading, spacing: 13) {
            sectionTitle("ANIMATION STYLE")

            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 10
            ) {
                ForEach(WallpaperStyle.allCases) { item in
                    Button {
                        withAnimation(.spring(response: 0.4)) {
                            style = item
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: item.symbol)
                                .font(.system(size: 17))

                            Text(item.rawValue)
                                .font(.system(size: 14, weight: .semibold))

                            Spacer()

                            if style == item {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.cyan)
                            }
                        }
                        .foregroundStyle(.white)
                        .padding(15)
                        .background(
                            style == item
                            ? Color.cyan.opacity(0.16)
                            : Color.white.opacity(0.055)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                        .overlay {
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(
                                    style == item
                                    ? Color.cyan.opacity(0.65)
                                    : Color.white.opacity(0.08),
                                    lineWidth: 1
                                )
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private var colorSelector: some View {
        VStack(alignment: .leading, spacing: 13) {
            sectionTitle("COLOR PALETTE")

            HStack(spacing: 13) {
                ForEach(colors.indices, id: \.self) { index in
                    Button {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            selectedColor = index
                        }
                    } label: {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: colors[index],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 48, height: 48)
                            .overlay {
                                Circle()
                                    .stroke(
                                        .white,
                                        lineWidth: selectedColor == index ? 3 : 0
                                    )
                                    .padding(-4)
                            }
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private var settingsPanel: some View {
        VStack(alignment: .leading, spacing: 22) {
            sectionTitle("CUSTOMIZE")

            VStack(spacing: 10) {
                HStack {
                    Label("Animation speed", systemImage: "speedometer")
                    Spacer()
                    Text(String(format: "%.1fx", speed))
                        .foregroundStyle(.cyan)
                        .monospacedDigit()
                }

                Slider(value: $speed, in: 0.2...3.0)
                    .tint(.cyan)
            }

            VStack(spacing: 10) {
                HStack {
                    Label("Intensity", systemImage: "sun.max")
                    Spacer()
                    Text("\(Int(intensity * 100))%")
                        .foregroundStyle(.cyan)
                        .monospacedDigit()
                }

                Slider(value: $intensity, in: 0.2...1.0)
                    .tint(.cyan)
            }
        }
        .font(.system(size: 14, weight: .medium))
        .foregroundStyle(.white)
        .padding(19)
        .background(.white.opacity(0.055))
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .padding(.horizontal, 20)
    }

    private var saveButton: some View {
        Button {
            saveWallpaper()
        } label: {
            HStack {
                if saving {
                    ProgressView()
                        .tint(.black)
                } else {
                    Image(systemName: "square.and.arrow.down.fill")
                }

                Text(saving ? "Saving..." : "Save wallpaper")
                    .fontWeight(.bold)
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .padding(18)
            .background(
                LinearGradient(
                    colors: [.cyan, .blue],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .disabled(saving)
        .padding(.horizontal, 20)
    }

    private var fullScreenPreview: some View {
        ZStack(alignment: .topTrailing) {
            WallpaperCanvas(
                style: style,
                colors: colors[selectedColor],
                speed: speed,
                intensity: intensity
            )
            .ignoresSafeArea()

            Button {
                fullScreen = false
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(15)
                    .background(.black.opacity(0.4))
                    .clipShape(Circle())
            }
            .padding(25)
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .bold))
            .tracking(2)
            .foregroundStyle(.white.opacity(0.48))
    }

    private func saveWallpaper() {
        saving = true

        let renderer = ImageRenderer(
            content: WallpaperCanvas(
                style: style,
                colors: colors[selectedColor],
                speed: speed,
                intensity: intensity
            )
            .frame(width: 1170, height: 2532)
        )

        renderer.scale = 1

        guard let image = renderer.uiImage else {
            saving = false
            return
        }

        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            DispatchQueue.main.async {
                guard status == .authorized || status == .limited else {
                    saving = false
                    return
                }

                UIImageWriteToSavedPhotosAlbum(
                    image,
                    nil,
                    nil,
                    nil
                )

                saving = false
                showSaved = true
            }
        }
    }
}

struct WallpaperCanvas: View {
    let style: WallpaperStyle
    let colors: [Color]
    let speed: Double
    let intensity: Double

    var body: some View {
        GeometryReader { geometry in
            TimelineView(
                .animation(minimumInterval: 1.0 / 30.0)
            ) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate * speed

                Canvas { context, size in
                    let rect = CGRect(origin: .zero, size: size)

                    context.fill(
                        Path(rect),
                        with: .linearGradient(
                            Gradient(colors: [
                                colors[0].opacity(0.95),
                                colors[1].opacity(0.8),
                                colors[2].opacity(0.95),
                                .black
                            ]),
                            startPoint: .zero,
                            endPoint: CGPoint(
                                x: size.width,
                                y: size.height
                            )
                        )
                    )

                    switch style {
                    case .aurora:
                        drawAurora(&context, size, time)
                    case .liquid:
                        drawLiquid(&context, size, time)
                    case .particles:
                        drawParticles(&context, size, time)
                    case .cosmos:
                        drawCosmos(&context, size, time)
                    }
                }
            }
        }
        .clipped()
    }

    private func drawAurora(
        _ context: inout GraphicsContext,
        _ size: CGSize,
        _ time: Double
    ) {
        for i in 0..<7 {
            let phase = Double(i) * 0.8
            var path = Path()

            let baseY = size.height * (0.25 + Double(i) * 0.11)

            path.move(to: CGPoint(x: 0, y: baseY))

            for x in stride(
                from: 0.0,
                through: Double(size.width),
                by: 8
            ) {
                let wave =
                    sin(x / 100 + time + phase) * 35 * intensity +
                    cos(x / 180 - time * 0.6) * 25

                path.addLine(
                    to: CGPoint(x: x, y: baseY + wave)
                )
            }

            path.addLine(
                to: CGPoint(x: size.width, y: size.height)
            )
            path.addLine(to: CGPoint(x: 0, y: size.height))
            path.closeSubpath()

            context.fill(
                path,
                with: .linearGradient(
                    Gradient(colors: [
                        colors[i % colors.count].opacity(0.03),
                        colors[(i + 1) % colors.count].opacity(0.42 * intensity),
                        colors[(i + 2) % colors.count].opacity(0.04)
                    ]),
                    startPoint: CGPoint(x: 0, y: baseY - 100),
                    endPoint: CGPoint(x: size.width, y: size.height)
                )
            )
        }
    }

    private func drawLiquid(
        _ context: inout GraphicsContext,
        _ size: CGSize,
        _ time: Double
    ) {
        for i in 0..<8 {
            let phase = Double(i) * 1.2

            let x = size.width * (
                0.5 + 0.32 * sin(time * 0.4 + phase)
            )

            let y = size.height * (
                0.5 + 0.3 * cos(time * 0.35 + phase)
            )

            let radius = min(size.width, size.height) *
                (0.15 + 0.07 * sin(time + phase)) *
                intensity

            let rect = CGRect(
                x: x - radius,
                y: y - radius,
                width: radius * 2,
                height: radius * 2
            )

            context.fill(
                Path(ellipseIn: rect),
                with: .radialGradient(
                    Gradient(colors: [
                        colors[i % colors.count].opacity(0.8),
                        colors[(i + 1) % colors.count].opacity(0.2),
                        .clear
                    ]),
                    center: CGPoint(
                        x: x - radius * 0.2,
                        y: y - radius * 0.2
                    ),
                    startRadius: 0,
                    endRadius: radius
                )
            )
        }
    }

    private func drawParticles(
        _ context: inout GraphicsContext,
        _ size: CGSize,
        _ time: Double
    ) {
        for i in 0..<110 {
            let seed = Double(i)

            let x = (
                sin(seed * 12.9898) * 0.5 + 0.5
            ) * size.width

            let initialY = (
                cos(seed * 7.233) * 0.5 + 0.5
            ) * size.height

            let y = (
                initialY - time * (
                    15 + seed.truncatingRemainder(dividingBy: 30)
                )
            )
            .truncatingRemainder(dividingBy: size.height)

            let radius = (
                2 + seed.truncatingRemainder(dividingBy: 5)
            ) * intensity

            let rect = CGRect(
                x: x,
                y: y,
                width: radius,
                height: radius
            )

            context.fill(
                Path(ellipseIn: rect),
                with: .color(
                    colors[i % colors.count].opacity(
                        0.3 + intensity * 0.7
                    )
                )
            )
        }
    }

    private func drawCosmos(
        _ context: inout GraphicsContext,
        _ size: CGSize,
        _ time: Double
    ) {
        let center = CGPoint(
            x: size.width / 2,
            y: size.height / 2
        )

        for i in 0..<12 {
            let angle = Double(i) * .pi / 6 + time * 0.15

            let distance = Double(
                min(size.width, size.height)
            ) * (0.12 + Double(i) * 0.035)

            let x = center.x + cos(angle) * distance
            let y = center.y + sin(angle) * distance

            let radius = 4 + Double(i % 4) * 3

            let rect = CGRect(
                x: x - radius,
                y: y - radius,
                width: radius * 2,
                height: radius * 2
            )

            context.fill(
                Path(ellipseIn: rect),
                with: .radialGradient(
                    Gradient(colors: [
                        colors[i % colors.count],
                        colors[(i + 1) % colors.count].opacity(0.2),
                        .clear
                    ]),
                    center: CGPoint(x: x, y: y),
                    startRadius: 0,
                    endRadius: radius * 2
                )
            )
        }

        for i in 0..<90 {
            let x = (
                Double(i) * 73.17
            ).truncatingRemainder(
                dividingBy: Double(size.width)
            )

            let y = (
                Double(i) * 137.31
            ).truncatingRemainder(
                dividingBy: Double(size.height)
            )

            let twinkle = 0.35 + 0.65 * abs(
                sin(time + Double(i))
            )

            let rect = CGRect(
                x: x,
                y: y,
                width: 2,
                height: 2
            )

            context.fill(
                Path(ellipseIn: rect),
                with: .color(
                    .white.opacity(twinkle * intensity)
                )
            )
        }
    }
}
