import Foundation

/// Una fila de la galería: un estante con sus cuadernos, del usado más
/// recientemente al más antiguo.
struct Shelf: Equatable, Identifiable {
    /// Qué estante es. Sirve también de identificador para navegar a
    /// «Ver todos».
    enum Kind: Hashable {
        /// Todos los cuadernos, del más reciente al más antiguo. Siempre va
        /// primero.
        case recent
        /// Un estante que puso el usuario, con su nombre.
        case named(String)
        /// Los cuadernos que no están en ningún estante.
        case unshelved
    }

    let kind: Kind
    let notebooks: [NotebookSummary]

    var id: Kind { kind }

    /// Lo que dice la plaquita del estante.
    var title: String {
        switch kind {
        case .recent: "Recientes"
        case .named(let name): name
        case .unshelved: "Sin estante"
        }
    }

    /// El nombre, solo si es un estante del usuario (se puede renombrar).
    var name: String? {
        if case .named(let name) = kind { name } else { nil }
    }
}

/// Ordena los cuadernos en estantes para la galería (ver docs/adr/0028).
///
/// Un estante no se guarda aparte: es el nombre que llevan sus cuadernos.
/// Existe mientras tenga alguno, y así viaja solo en cada `.drawpad`.
enum Bookcase {
    /// - Parameter notebooks: del usado más recientemente al más antiguo.
    /// - Returns: «Recientes» con todos; después los estantes del usuario por
    ///   orden alfabético; y al final «Sin estante», solo si hay cuadernos
    ///   sueltos y también algún estante (si no, sería igual a «Recientes»).
    static func shelves(of notebooks: [NotebookSummary]) -> [Shelf] {
        guard !notebooks.isEmpty else { return [] }
        let names = Set(notebooks.compactMap(\.shelf))
            .sorted { $0.localizedStandardCompare($1) == .orderedAscending }
        var shelves = [Shelf(kind: .recent, notebooks: notebooks)]
        shelves += names.map { name in
            Shelf(kind: .named(name), notebooks: notebooks.filter { $0.shelf == name })
        }
        let loose = notebooks.filter { $0.shelf == nil }
        if !names.isEmpty, !loose.isEmpty {
            shelves.append(Shelf(kind: .unshelved, notebooks: loose))
        }
        return shelves
    }

    /// Limpia un nombre de estante: sin espacios a los lados; vacío es `nil`.
    static func normalized(_ name: String?) -> String? {
        guard let trimmed = name?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }
}
