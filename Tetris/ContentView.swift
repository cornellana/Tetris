//
//  ContentView.swift
//  Tetris
//

import SwiftUI

struct ContentView: View {
    @State private var game = TetrisGame()

    var body: some View {
        ZStack {
            AnimatedBackground()
                .ignoresSafeArea()

            switch game.state {
            case .menu:
                MenuView(game: game)
                    .transition(.opacity.combined(with: .scale))
            case .playing, .paused:
                GameView(game: game)
                    .transition(.opacity)
            case .gameOver:
                GameView(game: game)
                GameOverOverlay(game: game)
                    .transition(.opacity.combined(with: .scale))
            }
        }
        .preferredColorScheme(.dark)
        .animation(.easeInOut(duration: 0.3), value: game.state)
    }
}

// MARK: - Fondo animado

/// Fondo con dos gradientes que se mueven lentamente — da sensación moderna y viva.
struct AnimatedBackground: View {
    @State private var animate = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.02, blue: 0.18),
                    Color(red: 0.02, green: 0.05, blue: 0.15)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // Manchas de color suaves que orbitan.
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.purple.opacity(0.4), Color.clear],
                        center: .center,
                        startRadius: 5,
                        endRadius: 280
                    )
                )
                .frame(width: 500, height: 500)
                .offset(x: animate ? -120 : 120, y: animate ? -200 : -260)
                .blur(radius: 40)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.cyan.opacity(0.35), Color.clear],
                        center: .center,
                        startRadius: 5,
                        endRadius: 280
                    )
                )
                .frame(width: 480, height: 480)
                .offset(x: animate ? 140 : -140, y: animate ? 260 : 200)
                .blur(radius: 50)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

// MARK: - Menú

struct MenuView: View {
    let game: TetrisGame

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 12) {
                Text("TETRIS")
                    .font(.system(size: 64, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.cyan, .purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .purple.opacity(0.6), radius: 24)

                Text("Clásico, reimaginado")
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
            }

            // Vista decorativa de piezas flotando.
            FloatingPiecesPreview()
                .frame(height: 180)
                .padding(.horizontal)

            VStack(spacing: 14) {
                Button {
                    game.startNewGame()
                } label: {
                    Label("Jugar", systemImage: "play.fill")
                        .font(.system(.title3, design: .rounded).bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [.cyan, .blue],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .shadow(color: .cyan.opacity(0.5), radius: 18, y: 6)
                }

                if game.bestScore > 0 {
                    HStack {
                        Image(systemName: "trophy.fill")
                        Text("Mejor: \(game.bestScore)")
                    }
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(.yellow)
                    .padding(.top, 4)
                }
            }
            .padding(.horizontal, 36)

            Spacer()

            // Pequeña guía de controles.
            VStack(spacing: 8) {
                Text("Controles")
                    .font(.system(.caption, design: .rounded).bold())
                    .foregroundStyle(.white.opacity(0.6))
                HStack(spacing: 18) {
                    controlHint(icon: "arrow.left.and.right", text: "Deslizar")
                    controlHint(icon: "hand.tap", text: "Rotar")
                    controlHint(icon: "arrow.down", text: "Caer")
                }
            }
            .padding(.bottom, 24)
        }
        .padding()
    }

    private func controlHint(icon: String, text: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
            Text(text)
                .font(.system(.caption2, design: .rounded))
        }
        .foregroundStyle(.white.opacity(0.7))
    }
}

/// Decoración del menú: piezas que flotan suavemente.
struct FloatingPiecesPreview: View {
    @State private var animate = false
    private let types: [TetrominoType] = [.T, .L, .I, .S, .O]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(Array(types.enumerated()), id: \.offset) { idx, type in
                    let cellSize: CGFloat = 22
                    let baseX = geo.size.width * CGFloat(idx + 1) / CGFloat(types.count + 1)
                    let yOffset: CGFloat = animate ? -10 : 10

                    ZStack {
                        ForEach(Array(type.blocks[0].enumerated()), id: \.offset) { _, p in
                            BlockView(type: type, size: cellSize)
                                .position(x: p.x * cellSize, y: p.y * cellSize)
                        }
                    }
                    .frame(width: cellSize * 4, height: cellSize * 4)
                    .rotationEffect(.degrees(animate ? 8 : -8))
                    .position(x: baseX, y: geo.size.height / 2 + yOffset * CGFloat(idx.isMultiple(of: 2) ? 1 : -1))
                    .animation(
                        .easeInOut(duration: 3 + Double(idx) * 0.3).repeatForever(autoreverses: true),
                        value: animate
                    )
                }
            }
        }
        .onAppear { animate = true }
    }
}

// MARK: - Vista de juego

struct GameView: View {
    let game: TetrisGame
    @State private var dragAccumulator: CGFloat = 0
    @State private var verticalAccumulator: CGFloat = 0
    @State private var didHardDrop = false
    @State private var didMoveSignificantly = false
    @State private var didRotateCCW = false

    var body: some View {
        VStack(spacing: 12) {
            // Top HUD
            HUDView(game: game)
                .padding(.horizontal)
                .padding(.top, 8)

            // Tablero
            GeometryReader { geo in
                BoardView(game: game)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                handleDrag(value)
                            }
                            .onEnded { value in
                                // Si el dedo apenas se movió, lo tratamos como tap.
                                // Mitad izquierda → antihorario, mitad derecha → horario.
                                let total = hypot(value.translation.width, value.translation.height)
                                if !didMoveSignificantly && total < 10 && !didHardDrop {
                                    if value.startLocation.x < geo.size.width / 2 {
                                        game.rotateCounterClockwise()
                                    } else {
                                        game.rotate()
                                    }
                                    haptic(.light)
                                }
                                dragAccumulator = 0
                                verticalAccumulator = 0
                                didHardDrop = false
                                didMoveSignificantly = false
                                didRotateCCW = false
                            }
                    )
            }
            .padding(.horizontal, 14)

            Spacer(minLength: 0)
        }
        .overlay {
            if game.state == .paused {
                PauseOverlay(game: game)
            }
        }
    }

    private func handleDrag(_ value: DragGesture.Value) {
        guard game.state == .playing else { return }
        let threshold: CGFloat = 28

        // Marcamos si hubo movimiento real para distinguir de un tap.
        if hypot(value.translation.width, value.translation.height) > 8 {
            didMoveSignificantly = true
        }

        // Movimiento horizontal continuo.
        let dx = value.translation.width - dragAccumulator
        if abs(dx) >= threshold {
            let steps = Int(dx / threshold)
            for _ in 0..<abs(steps) {
                if steps > 0 { game.moveRight() } else { game.moveLeft() }
            }
            dragAccumulator += CGFloat(steps) * threshold
            haptic(.light)
        }

        // Movimiento vertical: si es muy fuerte, hard drop.
        let dy = value.translation.height - verticalAccumulator
        if dy > threshold {
            let steps = Int(dy / threshold)
            for _ in 0..<steps {
                game.moveDown()
            }
            verticalAccumulator += CGFloat(steps) * threshold
        }

        // Hard drop con swipe fuerte hacia abajo.
        if value.translation.height > 160 && abs(value.translation.width) < 60 && !didHardDrop {
            game.hardDrop()
            didHardDrop = true
            haptic(.medium)
        }
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let gen = UIImpactFeedbackGenerator(style: style)
        gen.impactOccurred()
    }
}

// MARK: - HUD

struct HUDView: View {
    let game: TetrisGame

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            statCard(title: "PUNTOS", value: "\(game.score)", color: .cyan)
            statCard(title: "NIVEL", value: "\(game.level)", color: .purple)
            statCard(title: "LÍNEAS", value: "\(game.lines)", color: .pink)

            VStack(spacing: 6) {
                Text("SIGUIENTE")
                    .font(.system(.caption2, design: .rounded).bold())
                    .foregroundStyle(.white.opacity(0.6))
                NextPieceView(type: game.next)
                    .frame(width: 60, height: 50)
            }
            .padding(8)
            .background(glassBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            Button {
                game.togglePause()
            } label: {
                Image(systemName: game.state == .paused ? "play.fill" : "pause.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(glassBackground)
                    .clipShape(Circle())
            }
        }
    }

    private func statCard(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(.caption2, design: .rounded).bold())
                .foregroundStyle(.white.opacity(0.6))
            Text(value)
                .font(.system(.title3, design: .rounded).bold())
                .foregroundStyle(color)
                .shadow(color: color.opacity(0.5), radius: 8)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.3), value: value)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(glassBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var glassBackground: some View {
        ZStack {
            Color.white.opacity(0.06)
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
        }
    }
}

// MARK: - Overlays

struct PauseOverlay: View {
    let game: TetrisGame

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()

            VStack(spacing: 22) {
                Text("Pausa")
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundStyle(.white)

                VStack(spacing: 12) {
                    bigButton(title: "Continuar", icon: "play.fill", colors: [.cyan, .blue]) {
                        game.togglePause()
                    }
                    bigButton(title: "Salir al menú", icon: "house.fill", colors: [.purple, .pink]) {
                        game.quitToMenu()
                    }
                }
                .padding(.horizontal, 40)
            }
        }
    }

    private func bigButton(title: String, icon: String, colors: [Color], action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(.title3, design: .rounded).bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: colors.first?.opacity(0.5) ?? .clear, radius: 12, y: 4)
        }
    }
}

struct GameOverOverlay: View {
    let game: TetrisGame

    var body: some View {
        ZStack {
            Color.black.opacity(0.65).ignoresSafeArea()

            VStack(spacing: 18) {
                Text("Game Over")
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.pink, .red], startPoint: .leading, endPoint: .trailing)
                    )
                    .shadow(color: .red.opacity(0.6), radius: 18)

                VStack(spacing: 6) {
                    Text("Puntos")
                        .font(.system(.caption, design: .rounded).bold())
                        .foregroundStyle(.white.opacity(0.7))
                    Text("\(game.score)")
                        .font(.system(size: 50, weight: .black, design: .rounded))
                        .foregroundStyle(.white)

                    HStack(spacing: 6) {
                        Image(systemName: "trophy.fill")
                        Text("Mejor: \(game.bestScore)")
                    }
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundStyle(.yellow)
                }

                VStack(spacing: 10) {
                    Button {
                        game.startNewGame()
                    } label: {
                        Label("Reintentar", systemImage: "arrow.clockwise")
                            .font(.system(.title3, design: .rounded).bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .shadow(color: .cyan.opacity(0.5), radius: 14, y: 4)
                    }
                    Button {
                        game.quitToMenu()
                    } label: {
                        Label("Menú", systemImage: "house.fill")
                            .font(.system(.headline, design: .rounded).bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.white.opacity(0.1))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                }
                .padding(.horizontal, 40)
            }
            .padding(28)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.15), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 30)
        }
    }
}

#Preview {
    ContentView()
}
