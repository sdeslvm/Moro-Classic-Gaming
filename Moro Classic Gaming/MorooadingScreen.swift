import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Новый стиль загрузочного оверлея

struct MoroLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var animate = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        ZStack {
            // Новый фон: размытый неоновый градиент
            MoroNeonBlurBackground()
                .ignoresSafeArea()

            VStack {
                Spacer()
                // Круговой прогрессбар с неоновым свечением
                ZStack {
                    MoroCircularNeonProgressBar(progress: progress, animate: $animate)
                        .frame(width: 160, height: 160)
                    // Процент по центру
                    Text("\(progressPercentage)%")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.cyan, Color.purple, Color.pink],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: .white.opacity(0.8), radius: 8, y: 2)
                }
                .padding(.bottom, 36)

                // Лейбл загрузки
                Text("Loading...")
                    .font(.system(size: 24, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.85))
                    .shadow(radius: 2)
                    .padding(.top, 8)

                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear { animate = true }
    }
}

// MARK: - Новый фон с неоновым размытием

struct MoroNeonBlurBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.cyan.opacity(0.7),
                    Color.purple.opacity(0.6),
                    Color.pink.opacity(0.7),
                    Color.blue.opacity(0.5)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .blur(radius: 60)
            .opacity(0.85)

            RadialGradient(
                gradient: Gradient(colors: [
                    Color.cyan.opacity(0.5),
                    Color.purple.opacity(0.3),
                    Color.clear
                ]),
                center: .topLeading,
                startRadius: 10,
                endRadius: 350
            )
            .blendMode(.plusLighter)
            .blur(radius: 40)
        }
    }
}

// MARK: - Круговой неоновый прогрессбар

struct MoroCircularNeonProgressBar: View {
    let progress: Double
    @Binding var animate: Bool

    var body: some View {
        ZStack {
            // Фоновый круг
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [Color.gray.opacity(0.25), Color.gray.opacity(0.10)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 16
                )

            // Прогресс-дуга с неоновым свечением и анимацией вращения
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            Color.cyan, Color.blue, Color.purple, Color.pink, Color.cyan
                        ]),
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 16, lineCap: .round)
                )
                .shadow(color: Color.cyan.opacity(0.7), radius: 12, x: 0, y: 0)
                .shadow(color: Color.purple.opacity(0.4), radius: 18, x: 0, y: 0)
                .rotationEffect(.degrees(animate ? 360 : 0))
                .animation(
                    animate
                        ? Animation.linear(duration: 2.5).repeatForever(autoreverses: false)
                        : .default,
                    value: animate
                )

            // Внутреннее мягкое свечение
            Circle()
                .stroke(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.25),
                            Color.clear
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: 80
                    ),
                    lineWidth: 8
                )
        }
        .padding(8)
        .background(
            Circle()
                .fill(Color.black.opacity(0.25))
                .blur(radius: 6)
        )
    }
}

// MARK: - Новый фон (если нужно использовать как отдельный view)

struct MoroBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        MoroNeonBlurBackground()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Превью

#Preview("Vertical") {
    MoroLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    MoroLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
