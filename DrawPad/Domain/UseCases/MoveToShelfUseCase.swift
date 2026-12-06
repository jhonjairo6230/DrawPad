import Foundation

/// Pone un cuaderno en un estante, o lo saca de él.
///
/// Un estante nuevo nace al poner en él su primer cuaderno.
struct MoveToShelfUseCase {
    private let notebooks: NotebookRepository

    init(notebooks: NotebookRepository) {
        self.notebooks = notebooks
    }

    /// - Parameter shelf: nombre del estante; `nil` o vacío lo saca de su
    ///   estante.
    /// - Throws: ``DrawingError/notebookNotFound``.
    func execute(id: UUID, shelf: String?) throws {
        guard var notebook = try notebooks.findNotebook(id: id) else {
            throw DrawingError.notebookNotFound
        }
        notebook.shelf = Bookcase.normalized(shelf)
        try notebooks.save(notebook)
    }
}
