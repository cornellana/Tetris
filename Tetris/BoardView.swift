//
//  BoardView.swift
//  Tetris
//

import SwiftUI

/// El tablero de juego con bloques fijos, pieza actual y "fantasma".
struct BoardView: View {
    let game: TetrisGame

    var body: some View {
        GeometryReader { geo in
            let cellSize = min(
                geo.size.width / CGFloat(TetrisGame.cols),
                geo.size.height / CGFloat(TetrisGame.rows)
            )
            let boardWidth = cellSize * CGFloat(TetrisGame.cols)
            let boardHeight = cellSize * CGFloat(TetrisGame.rows)

            ZStack(alignment: .topLeading) {
                // Fondo del tablero.
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.black.opacity(0.55), Color.black.opacity(0.35)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.3), Color.white.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.2
                            )
                    )
                    .frame(width: boardWidth, height: boardHeight)

                // Celdas vacías de fondo.
                ForEach(0..<TetrisGame.rows, id: \.self) { y in
                    ForEach(0..<TetrisGame.cols, id: \.self) { x in
                        EmptyCellView(size: cellSize)
                            .position(
                                x: cellSize * (CGFloat(x) + 0.5),
                                y: cellSize * (CGFloat(y) + 0.5)
                            )
                    }
                }

                // Bloques bloqueados en el tablero.
                ForEach(0..<TetrisGame.rows, id: \.self) { y in
                    ForEach(0..<TetrisGame.cols, id: \.self) { x in
                        if let type = game.board[y][x] {
                            let isClearing = game.clearingRows.contains(y)
                            BlockView(type: type, size: cellSize, opacity: isClearing ? 0.2 : 1.0)
                                .scaleEffect(isClearing ? 1.15 : 1.0)
                                .animation(.easeOut(duration: 0.25), value: game.clearingRows)
                                .position(
                                    x: cellSize * (CGFloat(x) + 0.5),
                                    y: cellSize * (CGFloat(y) + 0.5)
                                )
                        }
                    }
                }

                // Pieza fantasma (sombra de aterrizaje).
                if let ghost = game.ghostPiece, let current = game.current,
                   ghost.position != current.position {
                    ForEach(Array(ghost.blocks.enumerated()), id: \.offset) { _, p in
                        if p.y >= 0 {
                            BlockView(type: ghost.type, size: cellSize, isGhost: true)
                                .position(
                                    x: cellSize * (p.x + 0.5),
                                    y: cellSize * (p.y + 0.5)
                                )
                        }
                    }
                }

                // Pieza activa.
                if let current = game.current {
                    ForEach(Array(current.blocks.enumerated()), id: \.offset) { _, p in
                        if p.y >= 0 {
                            BlockView(type: current.type, size: cellSize)
                                .position(
                                    x: cellSize * (p.x + 0.5),
                                    y: cellSize * (p.y + 0.5)
                                )
                        }
                    }
                }
            }
            .frame(width: boardWidth, height: boardHeight)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
        .aspectRatio(CGFloat(TetrisGame.cols) / CGFloat(TetrisGame.rows), contentMode: .fit)
    }
}

/// Muestra la siguiente pieza en una rejilla pequeña 4x4.
struct NextPieceView: View {
    let type: TetrominoType

    var body: some View {
        GeometryReader { geo in
            let cellSize = min(geo.size.width, geo.size.height) / 4.5
            let blocks = type.blocks[0]
            let minX = blocks.map { $0.x }.min() ?? 0
            let maxX = blocks.map { $0.x }.max() ?? 0
            let minY = blocks.map { $0.y }.min() ?? 0
            let maxY = blocks.map { $0.y }.max() ?? 0
            let w = (maxX - minX + 1) * cellSize
            let h = (maxY - minY + 1) * cellSize

            ZStack {
                ForEach(Array(blocks.enumerated()), id: \.offset) { _, p in
                    BlockView(type: type, size: cellSize)
                        .position(
                            x: (p.x - minX + 0.5) * cellSize,
                            y: (p.y - minY + 0.5) * cellSize
                        )
                }
            }
            .frame(width: w, height: h)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }
}
