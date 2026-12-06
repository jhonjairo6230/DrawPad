import Foundation

/// Errores de negocio que la interfaz sabe mostrar al usuario.
///
/// Las capas externas (Data) traducen sus errores técnicos a estos casos, para
/// que la presentación nunca dependa de errores de SwiftData o `Photos`.
enum DrawingError: Error, Equatable {
    /// No se pudo leer o escribir en la base de datos local.
    case storageFailed
    /// La hoja ya no existe (por ejemplo, se eliminó).
    case drawingNotFound
    /// El cuaderno ya no existe.
    case notebookNotFound
    /// Se intentó eliminar la única hoja de un cuaderno.
    case lastPage
    /// El título está vacío.
    case invalidTitle
    /// El usuario no dio permiso para añadir imágenes a Fotos.
    case photoLibraryAccessDenied
    /// Fotos rechazó la imagen.
    case exportFailed
    /// No se pudo preparar el archivo para compartir.
    case shareFailed
    /// Se intentó guardar un cuadro de texto vacío.
    case emptyText
    /// No hay texto ni imágenes en el portapapeles.
    case clipboardEmpty
    /// El texto o la imagen ya no existe en la hoja.
    case elementNotFound
    /// Se intentó unir un elemento consigo mismo, o con una conexión.
    case invalidConnection
    /// El texto de Mermaid no se pudo dibujar; lleva el motivo que dio Mermaid.
    case invalidDiagram(String)
    /// El archivo no es un cuaderno de DrawPad o está dañado.
    case importFailed
    /// El archivo lo creó una versión de DrawPad más nueva que esta.
    case unsupportedArchiveVersion
    /// Se intentó exportar una hoja sin trazos.
    case emptyDrawing
    /// El nombre del estante está vacío.
    case invalidShelfName
}

extension DrawingError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .storageFailed:
            return "No se pudo guardar o recuperar tus cuadernos."
        case .drawingNotFound:
            return "Esa hoja ya no existe."
        case .notebookNotFound:
            return "Ese cuaderno ya no existe."
        case .lastPage:
            return "Un cuaderno necesita al menos una hoja."
        case .invalidTitle:
            return "El título no puede estar vacío."
        case .photoLibraryAccessDenied:
            return "DrawPad no tiene permiso para guardar en Fotos. Actívalo en Ajustes > DrawPad > Fotos."
        case .exportFailed:
            return "No se pudo guardar la imagen en Fotos."
        case .shareFailed:
            return "No se pudo preparar el archivo para compartir."
        case .emptyText:
            return "Escribe algo antes de guardar."
        case .clipboardEmpty:
            return "No hay texto ni imágenes en el portapapeles. Copia algo primero."
        case .elementNotFound:
            return "Ese elemento ya no está en la hoja."
        case .invalidDiagram(let reason):
            return "El diagrama tiene un error: \(reason)"
        case .invalidConnection:
            return "Elige otro elemento: no se puede unir uno consigo mismo."
        case .importFailed:
            return "El archivo no es un cuaderno de DrawPad o está dañado."
        case .unsupportedArchiveVersion:
            return "Este cuaderno se exportó con una versión más nueva de DrawPad. Actualiza la app para abrirlo."
        case .emptyDrawing:
            return "La hoja está vacía: dibuja algo antes de exportar o compartir."
        case .invalidShelfName:
            return "El estante necesita un nombre."
        }
    }
}
