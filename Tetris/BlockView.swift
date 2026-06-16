//
//  BlockView.swift
//  Tetris
//

import SwiftUI

/// Un bloque individual con apariencia moderna: degradado, brillo y borde sutil.
struct BlockView: View {
    let type: TetrominoType
    var size: CGFloat
    var opacity: Double = 1.0
    var isGhost: Bool = false

    var body: some View {
        let radius = size * 0.18

        ZStack {
            // Base con degradado diagonal.
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [type.primaryColor, type.secondaryColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Highlight superior izquierdo para dar volumen.
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.55), Color.white.opacity(0.0)],
                        startPoint: .topLeading,
                        endPoint: .center
                    )
                )
                .padding(size * 0.08)
                .blendMode(.plusLighter)

            // Borde brillante.
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
        }
        .frame(width: size, height: size)
        .shadow(color: type.primaryColor.opacity(0.55), radius: size * 0.18, x: 0, y: 0)
        .opacity(opacity)
        .overlay(
            // Estilo "ghost" / sombra de la pieza: contorno hueco.
            Group {
                if isGhost {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(Color.black.opacity(0.55))
                        .overlay(
                            RoundedRectangle(cornerRadius: radius, style: .continuous)
                                .strokeBorder(type.primaryColor.opacity(0.65), style: StrokeStyle(lineWidth: 1.5, dash: [3, 2]))
                        )
                }
            }
        )
    }
}

/// Bloque vacío del tablero (celda).
struct EmptyCellView: View {
    var size: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.18, style: .continuous)
            .fill(Color.white.opacity(0.03))
            .overlay(
                RoundedRectangle(cornerRadius: size * 0.18, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.06), lineWidth: 0.6)
            )
            .frame(width: size, height: size)
    }
}
