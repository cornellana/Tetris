//
//  TetrisGame.swift
//  Tetris
//

import SwiftUI
import Observation

enum GameState {
    case menu, playing, paused, gameOver
}

/// Modelo principal del juego. Lleva el tablero, la pieza actual, el siguiente, score, etc.
@Observable
final class TetrisGame {
    static let cols = 10
    static let rows = 20

    /// Devuelve una pieza aleatoria sin force-unwrap (el enum nunca está vacío,
    /// pero evitamos el `!` para cumplir con la guía de estilo).
    private static func randomType() -> TetrominoType {
        let all = TetrominoType.allCases
        let index = Int.random(in: 0..<all.count)
        return all[index]
    }

    // Tablero: nil = vacío, sino el tipo de pieza que dejó el bloque (para colorearlo).
    private(set) var board: [[TetrominoType?]] = Array(
        repeating: Array(repeating: nil, count: cols),
        count: rows
    )

    private(set) var current: Tetromino?
    private(set) var next: TetrominoType = TetrisGame.randomType()

    private(set) var score: Int = 0
    private(set) var lines: Int = 0
    private(set) var level: Int = 1
    private(set) var bestScore: Int = UserDefaults.standard.integer(forKey: "TetrisBestScore")

    var state: GameState = .menu

    /// Filas que están "explotando" — se animan antes de desaparecer.
    private(set) var clearingRows: Set<Int> = []

    private var tickTask: Task<Void, Never>?

    // MARK: - Lifecycle

    func startNewGame() {
        board = Array(repeating: Array(repeating: nil, count: Self.cols), count: Self.rows)
        score = 0
        lines = 0
        level = 1
        next = Self.randomType()
        spawnPiece()
        state = .playing
        startTicker()
    }

    func togglePause() {
        switch state {
        case .playing:
            state = .paused
            tickTask?.cancel()
        case .paused:
            state = .playing
            startTicker()
        default:
            break
        }
    }

    func quitToMenu() {
        tickTask?.cancel()
        state = .menu
    }

    // MARK: - Ticker (gravedad)

    private var fallInterval: Double {
        // Velocidad: empieza en 0.8 s y baja con el nivel.
        max(0.08, 0.8 * pow(0.82, Double(level - 1)))
    }

    private func startTicker() {
        tickTask?.cancel()
        tickTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                let interval = self.fallInterval
                try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
                if Task.isCancelled { return }
                await MainActor.run {
                    self.tickDown()
                }
            }
        }
    }

    private func tickDown() {
        guard state == .playing else { return }
        moveDown()
    }

    // MARK: - Movimiento

    func moveLeft() {
        guard state == .playing, let piece = current else { return }
        let moved = piece.moved(dx: -1, dy: 0)
        if isValid(moved) {
            current = moved
        }
    }

    func moveRight() {
        guard state == .playing, let piece = current else { return }
        let moved = piece.moved(dx: 1, dy: 0)
        if isValid(moved) {
            current = moved
        }
    }

    func rotate() {
        rotate(clockwise: true)
    }

    func rotateCounterClockwise() {
        rotate(clockwise: false)
    }

    private func rotate(clockwise: Bool) {
        guard state == .playing, let piece = current else { return }
        let rotated = clockwise ? piece.rotated() : piece.rotatedCounterClockwise()
        // Wall kick básico: probar desplazamientos pequeños.
        for dx in [0, -1, 1, -2, 2] {
            let candidate = rotated.moved(dx: dx, dy: 0)
            if isValid(candidate) {
                current = candidate
                return
            }
        }
    }

    @discardableResult
    func moveDown() -> Bool {
        guard state == .playing, let piece = current else { return false }
        let moved = piece.moved(dx: 0, dy: 1)
        if isValid(moved) {
            current = moved
            return true
        } else {
            lockPiece()
            return false
        }
    }

    func hardDrop() {
        guard state == .playing, var piece = current else { return }
        var dropped = 0
        while isValid(piece.moved(dx: 0, dy: 1)) {
            piece = piece.moved(dx: 0, dy: 1)
            dropped += 1
        }
        current = piece
        score += dropped * 2
        lockPiece()
    }

    // MARK: - Bloqueo y limpieza

    private func lockPiece() {
        guard let piece = current else { return }
        for block in piece.blocks {
            let x = Int(block.x)
            let y = Int(block.y)
            if y >= 0 && y < Self.rows && x >= 0 && x < Self.cols {
                board[y][x] = piece.type
            }
        }
        current = nil
        let cleared = detectFullRows()
        if cleared.isEmpty {
            spawnPiece()
        } else {
            // Animación de líneas: las marcamos, esperamos y luego las eliminamos.
            clearingRows = Set(cleared)
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 280_000_000)
                self.removeRows(cleared)
                self.clearingRows.removeAll()
                self.spawnPiece()
            }
        }
    }

    private func detectFullRows() -> [Int] {
        var full: [Int] = []
        for y in 0..<Self.rows {
            if board[y].allSatisfy({ $0 != nil }) {
                full.append(y)
            }
        }
        return full
    }

    private func removeRows(_ rows: [Int]) {
        let sorted = rows.sorted()
        for row in sorted {
            board.remove(at: row)
            board.insert(Array(repeating: nil, count: Self.cols), at: 0)
        }
        let count = rows.count
        // Sistema clásico de puntos por número de líneas eliminadas a la vez.
        let basePoints = [0, 100, 300, 500, 800][min(count, 4)]
        score += basePoints * level
        lines += count
        let newLevel = lines / 10 + 1
        if newLevel != level {
            level = newLevel
        }
        if score > bestScore {
            bestScore = score
            UserDefaults.standard.set(bestScore, forKey: "TetrisBestScore")
        }
    }

    // MARK: - Spawn

    private func spawnPiece() {
        let type = next
        next = Self.randomType()
        // Spawnear centrado en la parte superior.
        let piece = Tetromino(type: type, position: CGPoint(x: 3, y: 0), rotation: 0)
        if !isValid(piece) {
            // Game over.
            state = .gameOver
            tickTask?.cancel()
            current = nil
            if score > bestScore {
                bestScore = score
                UserDefaults.standard.set(bestScore, forKey: "TetrisBestScore")
            }
        } else {
            current = piece
        }
    }

    // MARK: - Validación

    private func isValid(_ piece: Tetromino) -> Bool {
        for block in piece.blocks {
            let x = Int(block.x)
            let y = Int(block.y)
            if x < 0 || x >= Self.cols || y >= Self.rows {
                return false
            }
            if y >= 0 && board[y][x] != nil {
                return false
            }
        }
        return true
    }

    // MARK: - Ghost piece

    /// Devuelve la posición donde caería la pieza si se soltase ahora — para dibujar la "sombra".
    var ghostPiece: Tetromino? {
        guard var piece = current else { return nil }
        while isValid(piece.moved(dx: 0, dy: 1)) {
            piece = piece.moved(dx: 0, dy: 1)
        }
        return piece
    }
}
