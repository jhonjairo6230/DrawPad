import Foundation

/// Cambia el nombre de un estante: se lo cambia a todos sus cuadernos.
///
/// Si ya hay un estante con el nombre nuevo, los dos quedan juntos.
struct RenameShelfUseCase {
    private let notebooks: NotebookRepository

    init(notebooks: NotebookRepository) {
        self.notebooks = notebooks
    }

    /// - Throws: ``DrawingError/invalidShelfName`` si el nombre nuevo queda
    ///   vacío al quitar espacios.
    func execute(from oldName: String, to newName: String) throws {
        guard let name = Bookcase.normalized(newName) else { throw DrawingError.invalidShelfName }
        for summary in try notebooks.listNotebooks() where summary.shelf == oldName {
            guard var notebook = try notebooks.findNotebook(id: summary.id) else { continue }
            notebook.shelf = name
            try notebooks.save(notebook)
        }
    }
}
