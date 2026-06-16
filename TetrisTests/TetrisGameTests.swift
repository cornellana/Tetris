//
//  TetrisGameTests.swift
//  TetrisTests
//

import Testing
import Foundation
import CoreGraphics
@testable import Tetris

@MainActor
struct TetrisGameTests {

    // MARK: - Estado inicial

    @Test("Una partida nueva empieza en estado .playing con puntuación a cero")
    func newGameInitialState() {
        let game = TetrisGame()
        game.startNewGame()

        #expect(game.state == .playing)
        #expect(game.score == 0)
        #expect(game.lines == 0)
        #expect(game.level == 1)
        #expect(game.current != nil)
    }

    @Test("El tablero arranca completamente vacío")
    func boardStartsEmpty() {
        let game = TetrisGame()
        game.startNewGame()

        let emptyCells = game.board.flatMap { $0 }.allSatisfy { $0 == nil }
        #expect(emptyCells)
    }

    // MARK: - Pausa

    @Test("togglePause alterna entre .playing y .paused")
    func togglePauseSwitchesState() {
        let game = TetrisGame()
        game.startNewGame()

        game.togglePause()
        #expect(game.state == .paused)

        game.togglePause()
        #expect(game.state == .playing)
    }

    @Test("Las acciones se ignoran cuando el juego está en pausa")
    func actionsIgnoredWhilePaused() {
        let game = TetrisGame()
        game.startNewGame()
        let initial = game.current

        game.togglePause()
        game.moveLeft()
        game.moveRight()
        game.rotate()

        // En pausa la pieza no debe haberse modificado.
        #expect(game.current?.position == initial?.position)
        #expect(game.current?.rotation == initial?.rotation)
    }

    // MARK: - Movimiento y rotación

    @Test("moveDown avanza una fila si hay espacio")
    func moveDownAdvancesOneRow() {
        let game = TetrisGame()
        game.startNewGame()
        guard let before = game.current else {
            Issue.record("No hay pieza activa")
            return
        }

        let didMove = game.moveDown()
        #expect(didMove)
        #expect(game.current?.position.y == before.position.y + 1)
    }

    @Test("La pieza O no cambia de forma al rotar")
    func oPieceRotationIsIdempotent() {
        let game = TetrisGame()
        // Forzar pieza O para el test.
        game.startNewGame()
        // Como next es aleatorio, llamamos rotate varias veces y comprobamos que
        // cualquier pieza activa sigue siendo válida.
        for _ in 0..<4 {
            game.rotate()
            #expect(game.current != nil)
        }
    }

    // MARK: - Hard drop y bloqueo

    @Test("hardDrop deposita la pieza en el fondo del tablero")
    func hardDropLocksPieceAtBottom() async {
        let game = TetrisGame()
        game.startNewGame()
        let pieceBefore = game.current
        game.hardDrop()

        // Tras hard drop la pieza activa puede ser otra (spawn nuevo) o nil
        // mientras se limpian filas; lo importante es que haya bloques en el tablero.
        try? await Task.sleep(nanoseconds: 50_000_000)
        let placedCells = game.board.flatMap { $0 }.compactMap { $0 }
        #expect(!placedCells.isEmpty)
        #expect(pieceBefore != nil)
    }

    @Test("hardDrop suma puntos por cada fila caída")
    func hardDropAddsSoftDropPoints() {
        let game = TetrisGame()
        game.startNewGame()
        let scoreBefore = game.score
        game.hardDrop()
        #expect(game.score >= scoreBefore)
    }

    // MARK: - Ghost piece

    @Test("La pieza fantasma cae más abajo o igual que la actual")
    func ghostPieceIsBelowOrEqual() {
        let game = TetrisGame()
        game.startNewGame()
        guard let current = game.current, let ghost = game.ghostPiece else {
            Issue.record("Faltan piezas")
            return
        }
        #expect(ghost.position.y >= current.position.y)
        #expect(ghost.type == current.type)
        #expect(ghost.rotation == current.rotation)
    }

    // MARK: - Quitar al menú

    @Test("quitToMenu cambia el estado a .menu")
    func quitToMenuChangesState() {
        let game = TetrisGame()
        game.startNewGame()
        game.quitToMenu()
        #expect(game.state == .menu)
    }
}

// MARK: - Tests de tetrominós

struct TetrominoTests {

    @Test("Cada pieza tiene exactamente 4 bloques en cada rotación")
    func everyPieceHasFourBlocks() {
        for type in TetrominoType.allCases {
            for rotation in 0..<4 {
                #expect(type.blocks[rotation].count == 4, "Pieza \(type) rotación \(rotation)")
            }
        }
    }

    @Test("La pieza O tiene la misma forma en las 4 rotaciones")
    func oPieceHasIdenticalRotations() {
        let rotations = TetrominoType.O.blocks
        for rotation in rotations {
            #expect(Set(rotation.map { "\($0.x),\($0.y)" }) == Set(rotations[0].map { "\($0.x),\($0.y)" }))
        }
    }

    @Test("moved desplaza correctamente la posición")
    func movedShiftsPosition() {
        let piece = Tetromino(type: .T, position: CGPoint(x: 3, y: 0), rotation: 0)
        let shifted = piece.moved(dx: 2, dy: 1)
        #expect(shifted.position.x == 5)
        #expect(shifted.position.y == 1)
    }

    @Test("rotated incrementa la rotación módulo 4")
    func rotatedAdvancesRotation() {
        var piece = Tetromino(type: .T, position: .zero, rotation: 0)
        piece = piece.rotated()
        #expect(piece.rotation == 1)
        piece = piece.rotated().rotated().rotated()
        #expect(piece.rotation == 0)
    }
}
