//
//  Tetromino.swift
//  Tetris
//

import SwiftUI

/// Las 7 piezas clásicas de Tetris.
enum TetrominoType: CaseIterable {
    case I, O, T, S, Z, J, L

    /// Forma en su rotación base, expresada como coordenadas (x, y) ocupadas en una rejilla 4x4.
    var blocks: [[CGPoint]] {
        switch self {
        case .I:
            return [
                [CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1), CGPoint(x: 3, y: 1)],
                [CGPoint(x: 2, y: 0), CGPoint(x: 2, y: 1), CGPoint(x: 2, y: 2), CGPoint(x: 2, y: 3)],
                [CGPoint(x: 0, y: 2), CGPoint(x: 1, y: 2), CGPoint(x: 2, y: 2), CGPoint(x: 3, y: 2)],
                [CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 1, y: 2), CGPoint(x: 1, y: 3)]
            ]
        case .O:
            let shape = [CGPoint(x: 1, y: 0), CGPoint(x: 2, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1)]
            return [shape, shape, shape, shape]
        case .T:
            return [
                [CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1)],
                [CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1), CGPoint(x: 1, y: 2)],
                [CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1), CGPoint(x: 1, y: 2)],
                [CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 1, y: 2)]
            ]
        case .S:
            return [
                [CGPoint(x: 1, y: 0), CGPoint(x: 2, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1)],
                [CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1), CGPoint(x: 2, y: 2)],
                [CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1), CGPoint(x: 0, y: 2), CGPoint(x: 1, y: 2)],
                [CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 1, y: 2)]
            ]
        case .Z:
            return [
                [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1)],
                [CGPoint(x: 2, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1), CGPoint(x: 1, y: 2)],
                [CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 1, y: 2), CGPoint(x: 2, y: 2)],
                [CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 0, y: 2)]
            ]
        case .J:
            return [
                [CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1)],
                [CGPoint(x: 1, y: 0), CGPoint(x: 2, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 1, y: 2)],
                [CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1), CGPoint(x: 2, y: 2)],
                [CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 0, y: 2), CGPoint(x: 1, y: 2)]
            ]
        case .L:
            return [
                [CGPoint(x: 2, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1)],
                [CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 1, y: 2), CGPoint(x: 2, y: 2)],
                [CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 2, y: 1), CGPoint(x: 0, y: 2)],
                [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: 1, y: 1), CGPoint(x: 1, y: 2)]
            ]
        }
    }

    /// Color principal vibrante de la pieza.
    var primaryColor: Color {
        switch self {
        case .I: return Color(red: 0.30, green: 0.85, blue: 1.00) // cyan
        case .O: return Color(red: 1.00, green: 0.85, blue: 0.20) // amarillo
        case .T: return Color(red: 0.75, green: 0.40, blue: 1.00) // morado
        case .S: return Color(red: 0.35, green: 0.95, blue: 0.55) // verde
        case .Z: return Color(red: 1.00, green: 0.35, blue: 0.45) // rojo
        case .J: return Color(red: 0.35, green: 0.55, blue: 1.00) // azul
        case .L: return Color(red: 1.00, green: 0.60, blue: 0.25) // naranja
        }
    }

    /// Color secundario más oscuro para el degradado.
    var secondaryColor: Color {
        switch self {
        case .I: return Color(red: 0.10, green: 0.50, blue: 0.80)
        case .O: return Color(red: 0.85, green: 0.55, blue: 0.05)
        case .T: return Color(red: 0.45, green: 0.15, blue: 0.75)
        case .S: return Color(red: 0.10, green: 0.65, blue: 0.30)
        case .Z: return Color(red: 0.75, green: 0.10, blue: 0.25)
        case .J: return Color(red: 0.15, green: 0.25, blue: 0.75)
        case .L: return Color(red: 0.80, green: 0.35, blue: 0.05)
        }
    }
}

/// Una pieza en el tablero con posición y rotación.
struct Tetromino {
    let type: TetrominoType
    var position: CGPoint   // posición de la esquina superior izquierda del bounding box 4x4 dentro del tablero
    var rotation: Int       // 0...3

    var blocks: [CGPoint] {
        let local = type.blocks[rotation % 4]
        return local.map { CGPoint(x: $0.x + position.x, y: $0.y + position.y) }
    }

    func rotated() -> Tetromino {
        Tetromino(type: type, position: position, rotation: (rotation + 1) % 4)
    }

    func rotatedCounterClockwise() -> Tetromino {
        Tetromino(type: type, position: position, rotation: (rotation + 3) % 4)
    }

    func moved(dx: Int, dy: Int) -> Tetromino {
        Tetromino(type: type, position: CGPoint(x: position.x + CGFloat(dx), y: position.y + CGFloat(dy)), rotation: rotation)
    }
}
