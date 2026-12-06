import SwiftUI
import UniformTypeIdentifiers

/// A dónde se navega desde la galería: «Ver todos» de un estante o un
/// cuaderno abierto.
enum GalleryRoute: Hashable {
    case shelf(Shelf.Kind)
    case notebook(NotebookViewModel)
}

/// Pantalla inicial: los cuadernos en estantes de madera (ver docs/adr/0028).
///
/// También es la dueña de la navegación (`path`): «Ver todos» muestra un
/// estante completo y tocar una tapa abre ``NotebookScreen``.
struct GalleryScreen: View {
    @Bindable var viewModel: GalleryViewModel
    /// Fábrica que monta un cuaderno abierto (la da ``AppContainer``).
    let makeNotebook: (UUID) -> NotebookViewModel
    /// Fábrica de la pantalla para dibujar una portada (la da ``AppContainer``).
    let makeCoverDrawing: (CoverDrawing?, CoverColor) -> CoverDrawingModule

    @State private var path: [GalleryRoute] = []
    @State private var notebookToRename: NotebookSummary?
    @State private var newTitle = ""
    @State private var notebookToDelete: NotebookSummary?
    @State private var notebookToRestyle: NotebookSummary?
    @State private var notebookForNewShelf: NotebookSummary?
    @State private var newShelfName = ""
    @State private var shelfToRename: String?
    @State private var newShelfTitle = ""
    @State private var isImporting = false
    @Environment(\.editing) private var editing

    var body: some View {
        NavigationStack(path: $path) {
            gallery
                .navigationTitle("Cuadernos")
                .toolbar {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button { isImporting = true } label: {
                            Label("Importar", systemImage: "square.and.arrow.down.on.square")
                        }
                        if editing.canManageNotebooks {
                            Button { createAndOpen() } label: {
                                Label("Nuevo cuaderno", systemImage: "plus")
                            }
                        }
                    }
                }
                .navigationDestination(for: GalleryRoute.self) { route in
                    switch route {
                    case .shelf(let kind):
                        shelfDetail(kind)
                    case .notebook(let notebook):
                        NotebookScreen(viewModel: notebook)
                    }
                }
        }
        .onAppear { viewModel.load() }
        // Elegir un archivo .drawpad en Archivos / iCloud Drive.
        .fileImporter(isPresented: $isImporting, allowedContentTypes: [.drawPadNotebook]) { result in
            if case .success(let url) = result {
                viewModel.importNotebook(from: url)
            }
        }
        // Tocar un archivo .drawpad en la app Archivos abre DrawPad con él.
        .onOpenURL { url in
            path = []
            viewModel.importNotebook(from: url)
        }
        .sheet(item: $viewModel.sharedFile) { file in
            ActivityView(items: [file.url])
        }
        .onChange(of: path) { old, new in
            // Al salir de un cuaderno: guardar lo pendiente y refrescar la
            // lista, en ese orden, para que la portada salga actualizada.
            let closed = old.compactMap(\.notebook).filter { notebook in
                !new.contains(.notebook(notebook))
            }
            guard !closed.isEmpty else { return }
            closed.forEach { $0.flushPendingSave() }
            viewModel.load()
        }
        .sheet(item: $notebookToRestyle) { notebook in
            CoverEditorSheet(
                title: notebook.title,
                cover: notebook.cover,
                makeCoverDrawing: makeCoverDrawing
            ) { cover in
                viewModel.changeCover(id: notebook.id, to: cover)
            }
        }
        .alert("Renombrar cuaderno", isPresented: isRenaming) {
            TextField("Título", text: $newTitle)
            Button("Guardar") {
                if let notebook = notebookToRename {
                    viewModel.rename(id: notebook.id, to: newTitle)
                }
            }
            Button("Cancelar", role: .cancel) {}
        }
        .confirmationDialog(
            "¿Eliminar este cuaderno?",
            isPresented: isDeleting,
            titleVisibility: .visible,
            presenting: notebookToDelete
        ) { notebook in
            Button("Eliminar", role: .destructive) { viewModel.delete(id: notebook.id) }
        } message: { notebook in
            Text("\"\(notebook.title)\" y todas sus hojas se borrarán para siempre.")
        }
        // Cada alerta en su propia vista: dos `.alert` en la misma no conviven bien.
        .background {
            Color.clear.alert(
                viewModel.alert?.title ?? "",
                isPresented: isShowingError,
                presenting: viewModel.alert
            ) { _ in
                Button("Aceptar", role: .cancel) {}
            } message: { alert in
                Text(alert.message)
            }
        }
        .background {
            Color.clear.alert("Nuevo estante", isPresented: isCreatingShelf) {
                TextField("Nombre", text: $newShelfName)
                Button("Crear") {
                    if let notebook = notebookForNewShelf {
                        viewModel.move(id: notebook.id, toShelf: newShelfName)
                    }
                }
                .disabled(Bookcase.normalized(newShelfName) == nil)
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Pon un nombre, por ejemplo «Universidad».")
            }
        }
        .background {
            Color.clear.alert("Renombrar estante", isPresented: isRenamingShelf) {
                TextField("Nombre", text: $newShelfTitle)
                Button("Guardar") {
                    if let old = shelfToRename, let renamed = viewModel.renameShelf(old, to: newShelfTitle),
                       let last = path.indices.last, path[last] == .shelf(.named(old)) {
                        path[last] = .shelf(.named(renamed))
                    }
                }
                Button("Cancelar", role: .cancel) {}
            }
        }
    }

    // MARK: - Galería

    /// Todos los estantes, uno debajo de otro. Cada fila muestra las tapas
    /// que caben y «Ver todos».
    private var gallery: some View {
        GeometryReader { geometry in
            let metrics = ShelfMetrics(width: geometry.size.width)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 22) {
                    ForEach(viewModel.shelves) { shelf in
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                ShelfPlate(text: "\(shelf.title) · \(shelf.notebooks.count)")
                                Spacer()
                                Button {
                                    path.append(.shelf(shelf.kind))
                                } label: {
                                    Text("Ver todos \(Image(systemName: "chevron.right"))")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(Wood.link)
                                }
                                .accessibilityLabel("Ver todos: \(shelf.title)")
                            }
                            .padding(.horizontal, metrics.padding)

                            ShelfRow(
                                notebooks: Array(shelf.notebooks.prefix(metrics.perRow)),
                                metrics: metrics,
                                card: card
                            )
                        }
                    }
                }
                .padding(.vertical, 12)
            }
            .overlay {
                if viewModel.notebooks.isEmpty {
                    ContentUnavailableView(
                        "Aún no hay cuadernos",
                        systemImage: "book.closed",
                        description: Text(editing.canManageNotebooks
                            ? "Toca + para crear el primero."
                            : "Exporta un cuaderno en el iPad y ábrelo aquí con Importar.")
                    )
                }
            }
        }
        .woodScreen()
    }

    /// «Ver todos»: el estante completo, en repisas.
    @ViewBuilder
    private func shelfDetail(_ kind: Shelf.Kind) -> some View {
        let shelf = viewModel.shelf(kind)
        GeometryReader { geometry in
            let metrics = ShelfMetrics(width: geometry.size.width)
            ScrollView {
                LazyVStack(spacing: 22) {
                    let notebooks = shelf?.notebooks ?? []
                    ForEach(Array(stride(from: 0, to: notebooks.count, by: metrics.perRow)), id: \.self) { start in
                        ShelfRow(
                            notebooks: Array(notebooks[start ..< min(start + metrics.perRow, notebooks.count)]),
                            metrics: metrics,
                            card: card
                        )
                    }
                }
                .padding(.vertical, 12)
            }
            .overlay {
                if shelf == nil {
                    ContentUnavailableView(
                        "Este estante está vacío",
                        systemImage: "books.vertical",
                        description: Text("Sus cuadernos se movieron a otro estante.")
                    )
                }
            }
        }
        .woodScreen()
        .navigationTitle(shelf?.title ?? "Estante")
        .toolbar {
            if let name = shelf?.name, editing.canManageNotebooks {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        newShelfTitle = name
                        shelfToRename = name
                    } label: {
                        Label("Renombrar estante", systemImage: "pencil")
                    }
                }
            }
        }
    }

    // MARK: - Tapa

    /// Una tapa: tocarla abre el cuaderno; mantenerla pulsada, su menú.
    private func card(_ notebook: NotebookSummary) -> some View {
        Button { open(notebook.id) } label: {
            NotebookCoverView(title: notebook.title, cover: notebook.cover)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(notebook.title)
        .accessibilityValue(details(of: notebook))
        .contextMenu { menu(for: notebook) }
    }

    @ViewBuilder
    private func menu(for notebook: NotebookSummary) -> some View {
        // Lo que no se ve en la tapa: hojas y última vez que se usó.
        Text(details(of: notebook))
        if editing.canManageNotebooks {
            Button {
                newTitle = notebook.title
                notebookToRename = notebook
            } label: {
                Label("Renombrar", systemImage: "pencil")
            }
            Button {
                notebookToRestyle = notebook
            } label: {
                Label("Cambiar portada", systemImage: "paintpalette")
            }
            Menu {
                ForEach(viewModel.shelfNames, id: \.self) { name in
                    Button {
                        viewModel.move(id: notebook.id, toShelf: name)
                    } label: {
                        if notebook.shelf == name {
                            Label(name, systemImage: "checkmark")
                        } else {
                            Text(name)
                        }
                    }
                }
                Button {
                    newShelfName = ""
                    notebookForNewShelf = notebook
                } label: {
                    Label("Nuevo estante…", systemImage: "plus")
                }
                if notebook.shelf != nil {
                    Button {
                        viewModel.move(id: notebook.id, toShelf: nil)
                    } label: {
                        Label("Quitar del estante", systemImage: "tray.and.arrow.up")
                    }
                }
            } label: {
                Label("Mover a estante", systemImage: "books.vertical")
            }
        }
        Button {
            viewModel.export(id: notebook.id)
        } label: {
            Label("Exportar", systemImage: "square.and.arrow.up")
        }
        Button(role: .destructive) {
            notebookToDelete = notebook
        } label: {
            Label("Eliminar", systemImage: "trash")
        }
    }

    /// "5 hojas · hace 2 horas".
    private func details(of notebook: NotebookSummary) -> String {
        let pages = notebook.pageCount == 1 ? "1 hoja" : "\(notebook.pageCount) hojas"
        let date = notebook.lastActivityAt.formatted(.relative(presentation: .named))
        return "\(pages) · \(date)"
    }

    // MARK: - Acciones

    private func open(_ id: UUID) {
        path.append(.notebook(makeNotebook(id)))
    }

    private func createAndOpen() {
        guard let id = viewModel.create() else { return }
        open(id)
    }

    // MARK: - Enlaces para alertas y diálogos

    private var isRenaming: Binding<Bool> {
        Binding(get: { notebookToRename != nil }, set: { if !$0 { notebookToRename = nil } })
    }

    private var isDeleting: Binding<Bool> {
        Binding(get: { notebookToDelete != nil }, set: { if !$0 { notebookToDelete = nil } })
    }

    private var isCreatingShelf: Binding<Bool> {
        Binding(get: { notebookForNewShelf != nil }, set: { if !$0 { notebookForNewShelf = nil } })
    }

    private var isRenamingShelf: Binding<Bool> {
        Binding(get: { shelfToRename != nil }, set: { if !$0 { shelfToRename = nil } })
    }

    private var isShowingError: Binding<Bool> {
        Binding(get: { viewModel.alert != nil }, set: { if !$0 { viewModel.alert = nil } })
    }
}

private extension GalleryRoute {
    var notebook: NotebookViewModel? {
        if case .notebook(let notebook) = self { notebook } else { nil }
    }
}

private extension View {
    /// Fondo de madera, con la barra de navegación del mismo tono y textos
    /// claros encima.
    func woodScreen() -> some View {
        self
            .background { WoodBackground() }
            .environment(\.colorScheme, .dark)
            .toolbarBackground(Wood.light, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
