import SwiftUI

/// Colores de la madera de la galería: los mismos tonos que en Windows.
enum Wood {
    static let light = Color(red: 0x6B / 255, green: 0x44 / 255, blue: 0x29 / 255)
    static let dark = Color(red: 0x4D / 255, green: 0x2F / 255, blue: 0x1B / 255)
    static let plankTop = Color(red: 0xC5 / 255, green: 0x8B / 255, blue: 0x55 / 255)
    static let plankBottom = Color(red: 0x7A / 255, green: 0x4D / 255, blue: 0x27 / 255)
    static let plateTop = Color(red: 0xE9 / 255, green: 0xD5 / 255, blue: 0xA8 / 255)
    static let plateBottom = Color(red: 0xC9 / 255, green: 0xAD / 255, blue: 0x73 / 255)
    static let plateText = Color(red: 0x3B / 255, green: 0x2A / 255, blue: 0x14 / 255)
    /// «Ver todos» sobre la madera: claro, para que se lea.
    static let link = Color(red: 0xFD / 255, green: 0xE6 / 255, blue: 0x8A / 255)
}

/// Pared de tablas de madera detrás de los estantes (ver docs/adr/0028).
///
/// Se dibuja con degradados y líneas, sin imágenes: pesa nada y se ve nítida
/// en cualquier pantalla.
struct WoodBackground: View {
    var body: some View {
        LinearGradient(colors: [Wood.light, Wood.dark], startPoint: .top, endPoint: .bottom)
            .overlay {
                Canvas { context, size in
                    // Vetas: rayas horizontales muy suaves.
                    var y: CGFloat = 0
                    while y < size.height {
                        context.fill(
                            Path(CGRect(x: 0, y: y, width: size.width, height: 2)),
                            with: .color(.black.opacity(0.05))
                        )
                        y += 7
                    }
                    // Juntas entre tablas.
                    var x: CGFloat = 64
                    while x < size.width {
                        context.fill(
                            Path(CGRect(x: x, y: 0, width: 2, height: size.height)),
                            with: .color(.black.opacity(0.18))
                        )
                        x += 66
                    }
                }
            }
            .ignoresSafeArea()
    }
}

/// La repisa sobre la que se apoyan las tapas.
struct ShelfPlank: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(LinearGradient(colors: [Wood.plankTop, Wood.plankBottom], startPoint: .top, endPoint: .bottom))
            .frame(height: 14)
            .shadow(color: .black.opacity(0.55), radius: 7, y: 8)
            .accessibilityHidden(true)
    }
}

/// La plaquita con el nombre del estante y cuántos cuadernos tiene.
struct ShelfPlate: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline.weight(.bold))
            .foregroundStyle(Wood.plateText)
            .padding(.horizontal, 10)
            .padding(.vertical, 3)
            .background(
                LinearGradient(colors: [Wood.plateTop, Wood.plateBottom], startPoint: .top, endPoint: .bottom),
                in: RoundedRectangle(cornerRadius: 4)
            )
            .shadow(color: .black.opacity(0.4), radius: 1.5, y: 2)
    }
}

/// Medidas de la galería según el ancho disponible: en el iPhone caben tres
/// tapas por fila; en el iPad y en ventanas anchas, las que quepan de 150.
struct ShelfMetrics {
    let width: CGFloat

    static let spacing: CGFloat = 14

    var padding: CGFloat { width < 500 ? 16 : 24 }

    var coverWidth: CGFloat {
        width < 500 ? max(80, (width - padding * 2 - Self.spacing * 2) / 3) : 150
    }

    /// Cuántas tapas caben en una fila.
    var perRow: Int {
        max(1, Int((width - padding * 2 + Self.spacing) / (coverWidth + Self.spacing)))
    }
}

/// Una fila de tapas apoyadas en su repisa.
struct ShelfRow<Card: View>: View {
    let notebooks: [NotebookSummary]
    let metrics: ShelfMetrics
    @ViewBuilder let card: (NotebookSummary) -> Card

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: ShelfMetrics.spacing) {
                ForEach(notebooks) { notebook in
                    card(notebook).frame(width: metrics.coverWidth)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, metrics.padding)
            ShelfPlank()
                .padding(.horizontal, metrics.padding / 2)
        }
    }
}
