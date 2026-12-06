import Foundation
import Observation

/// Estado y acciones de la galería de cuadernos (patrón MVVM).
@MainActor
@Observable
final class GalleryViewModel {
    /// Cuadernos a mostrar, del usado más recientemente al más antiguo.
    private(set) var notebooks: [NotebookSummary] = []
    /// Los estantes de la galería: «Recientes», los del usuario y
    /// «Sin estante» (ver ``Bookcase``).
    var shelves: [Shelf] { Bookcase.shelves(of: notebooks) }
    /// Nombres de los estantes del usuario, para el menú «Mover a estante».
    var shelfNames: [String] { shelves.compactMap(\.name) }
    var alert: AlertMessage?
    /// Archivo exportado listo para compartir; la vista muestra la hoja de
    /// compartir mientras no sea `nil`.
    var sharedFile: SharedFile?

    private let listNotebooks: ListNotebooksUseCase
    private let createNotebook: CreateNotebookUseCase
    private let renameNotebook: RenameNotebookUseCase
    private let deleteNotebook: DeleteNotebookUseCase
    private let changeCover: ChangeCoverUseCase
    private let exportNotebook: ExportNotebookUseCase
    private let importNotebook: ImportNotebookUseCase
    private let moveToShelf: MoveToShelfUseCase
    private let renameShelf: RenameShelfUseCase

    init(
        listNotebooks: ListNotebooksUseCase,
        createNotebook: CreateNotebookUseCase,
        renameNotebook: RenameNotebookUseCase,
        deleteNotebook: DeleteNotebookUseCase,
        changeCover: ChangeCoverUseCase,
        exportNotebook: ExportNotebookUseCase,
        importNotebook: ImportNotebookUseCase,
        moveToShelf: MoveToShelfUseCase,
        renameShelf: RenameShelfUseCase
    ) {
        self.listNotebooks = listNotebooks
        self.createNotebook = createNotebook
        self.renameNotebook = renameNotebook
        self.deleteNotebook = deleteNotebook
        self.changeCover = changeCover
        self.exportNotebook = exportNotebook
        self.importNotebook = importNotebook
        self.moveToShelf = moveToShelf
        self.renameShelf = renameShelf
    }

    /// El estante, con sus cuadernos al día; `nil` si ya no existe (por
    /// ejemplo, se sacó su último cuaderno).
    func shelf(_ kind: Shelf.Kind) -> Shelf? {
        shelves.first { $0.kind == kind }
    }

    /// Vuelve a leer la lista (al aparecer y al volver de un cuaderno).
    func load() {
        perform { notebooks = try listNotebooks.execute() }
    }

    /// Crea un cuaderno con una hoja en blanco.
    /// - Returns: su identificador, para abrirlo; `nil` si falló.
    func create() -> UUID? {
        var id: UUID?
        perform {
            id = try createNotebook.execute().id
            notebooks = try listNotebooks.execute()
        }
        return id
    }

    func rename(id: UUID, to title: String) {
        perform {
            try renameNotebook.execute(id: id, title: title)
            notebooks = try listNotebooks.execute()
        }
    }

    func changeCover(id: UUID, to cover: NotebookCover) {
        perform {
            try changeCover.execute(id: id, cover: cover)
            notebooks = try listNotebooks.execute()
        }
    }

    /// Exporta el cuaderno a un archivo `.drawpad` y abre la hoja de compartir
    /// (desde ahí, "Guardar en Archivos" lo deja en iCloud Drive).
    func export(id: UUID) {
        perform {
            let url = try exportNotebook.execute(id: id)
            sharedFile = SharedFile(url: url)
        }
    }

    /// Importa un cuaderno desde un archivo `.drawpad`.
    func importNotebook(from url: URL) {
        perform {
            let result = try importNotebook.execute(fileURL: url)
            notebooks = try listNotebooks.execute()
            alert = AlertMessage(
                title: result.replacedExisting ? "Cuaderno actualizado" : "Cuaderno importado",
                message: result.replacedExisting
                    ? "\"\(result.notebook.title)\" se reemplazó por la versión del archivo."
                    : "\"\(result.notebook.title)\" ya está en tus cuadernos."
            )
        }
    }

    /// Pone el cuaderno en un estante; `nil` o vacío lo saca del suyo.
    func move(id: UUID, toShelf shelf: String?) {
        perform {
            try moveToShelf.execute(id: id, shelf: shelf)
            notebooks = try listNotebooks.execute()
        }
    }

    /// Cambia el nombre de un estante en todos sus cuadernos.
    /// - Returns: el nombre que quedó, para seguir mostrando ese estante;
    ///   `nil` si falló.
    @discardableResult
    func renameShelf(_ oldName: String, to newName: String) -> String? {
        var renamed: String?
        perform {
            try renameShelf.execute(from: oldName, to: newName)
            notebooks = try listNotebooks.execute()
            renamed = Bookcase.normalized(newName)
        }
        return renamed
    }

    func delete(id: UUID) {
        perform {
            try deleteNotebook.execute(id: id)
            notebooks = try listNotebooks.execute()
        }
    }

    /// Ejecuta una operación y convierte cualquier error en una alerta.
    private func perform(_ operation: () throws -> Void) {
        do {
            try operation()
        } catch {
            alert = AlertMessage(error: error)
        }
    }
}
