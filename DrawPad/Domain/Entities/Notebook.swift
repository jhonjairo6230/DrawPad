import Foundation

/// Un cuaderno: una carpeta con título que agrupa hojas (``Drawing``).
struct Notebook: Equatable, Identifiable {
    let id: UUID
    var title: String
    let createdAt: Date
    var cover: NotebookCover = .standard
    /// Nombre del estante donde está (ver ``Bookcase``); `nil` si no está en
    /// ninguno. Viaja en el `.drawpad`, así que todos los dispositivos lo ven
    /// en el mismo estante.
    var shelf: String?
}
