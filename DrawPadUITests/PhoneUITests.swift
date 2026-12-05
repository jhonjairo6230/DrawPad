import XCTest

/// Pruebas del modo iPhone: se puede lo mismo que en el iPad, dibujando con
/// el dedo, y la barra del lienzo junta sus acciones en "Insertar" y "Más".
///
/// Corren en el simulador de iPad con `-phoneMode`, que hace que la app se
/// comporte como en el iPhone, y con un cuaderno de ejemplo ("Cuaderno 1",
/// tres hojas: "Hola desde el iPad" en la primera y una hoja Markdown al
/// final), para tener algo hecho en el iPad.
final class PhoneUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-phoneMode", "-uiTestingSampleNotebook"]
        app.launch()
    }

    func testANotebookCanBeCreatedAndWrittenIn() {
        XCTAssertTrue(app.buttons["Cuaderno 1"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Importar"].exists)

        app.buttons["Nuevo cuaderno"].tap()
        assertTitle(contains: "Hoja 1 de 1")
        // La primera hoja es de dibujo: sirve para diagramas.
        XCTAssertTrue(app.buttons["Insertar"].waitForExistence(timeout: 5))
        app.buttons["Nueva hoja"].tap()
        let markdown = app.buttons["Hoja Markdown"]
        XCTAssertTrue(markdown.waitForExistence(timeout: 5))
        markdown.tap()
        assertTitle(contains: "Hoja 2 de 2")

        app.navigationBars.buttons["Cuadernos"].tap()
        XCTAssertTrue(app.buttons["Cuaderno 2"].waitForExistence(timeout: 5))
    }

    func testANotebookCanBeRenamedAndGetADrawnCover() {
        app.openContextMenu(on: app.buttons["Cuaderno 1"], showing: "Exportar")
        XCTAssertTrue(app.buttons["Renombrar"].exists)
        let cover = app.buttons["Cambiar portada"]
        XCTAssertTrue(cover.exists)
        cover.tap()

        XCTAssertTrue(app.buttons["Guardar"].waitForExistence(timeout: 5))
        app.buttons["Dibujo"].tap()
        // En el iPhone el dedo dibuja desde el principio (sin tocar "Dibujar
        // con el dedo"). Si el primer trazo no llega al lienzo, la portada
        // queda vacía y se dibuja otra vez, una sola vez.
        var drawn = false
        for _ in 0..<2 where !drawn {
            app.buttons["Dibujar portada"].tap()
            XCTAssertTrue(app.buttons["Usar dibujo"].waitForExistence(timeout: 5))
            screenPoint(0.45, 0.4).press(forDuration: 0.1, thenDragTo: screenPoint(0.5, 0.6))
            app.buttons["Usar dibujo"].tap()
            drawn = app.buttons["Editar dibujo"].waitForExistence(timeout: 5)
        }
        XCTAssertTrue(drawn, "El trazo no llegó a la portada")
        app.buttons["Guardar"].tap()
        XCTAssertTrue(app.buttons["Cuaderno 1"].waitForExistence(timeout: 5))
    }

    func testTheCanvasOffersEverythingInACompactToolbar() {
        openSampleNotebook()
        XCTAssertTrue(app.staticTexts["Hola desde el iPad"].waitForExistence(timeout: 5))
        assertTitle(contains: "Hoja 1 de 3")
        // Junto al título solo caben "Insertar" y "Más".
        XCTAssertFalse(app.buttons["Fondo"].exists)
        XCTAssertFalse(app.buttons["Compartir"].exists)

        app.buttons["Insertar"].tap()
        for action in ["Cuadro de texto", "Pegar", "Figura", "Diagrama Mermaid"] {
            XCTAssertTrue(app.buttons[action].waitForExistence(timeout: 5), "Falta en Insertar: \(action)")
        }
        closeMenu(showing: "Figura")

        app.buttons["Más"].tap()
        for action in ["Deshacer", "Rehacer", "Fondo", "Suavizar trazos", "Borrar todo", "Compartir"] {
            XCTAssertTrue(app.buttons[action].waitForExistence(timeout: 5), "Falta en Más: \(action)")
        }
        closeMenu(showing: "Deshacer")
    }

    func testDrawingWithTheFingerAndUndoing() {
        openSampleNotebook()
        XCTAssertTrue(app.staticTexts["Hola desde el iPad"].waitForExistence(timeout: 5))

        // Un dedo dibuja (vertical: a la derecha sería "volver" en iOS 26).
        screenPoint(0.45, 0.45).press(forDuration: 0.1, thenDragTo: screenPoint(0.5, 0.7))
        app.buttons["Más"].tap()
        let undo = app.buttons["Deshacer"]
        XCTAssertTrue(undo.waitForExistence(timeout: 5))
        undo.tap()

        // Dos dedos amplían; la hoja y su texto siguen ahí.
        app.windows.firstMatch.pinch(withScale: 2, velocity: 2)
        app.windows.firstMatch.pinch(withScale: 0.5, velocity: -2)
        assertSampleTextIsShown(after: "dibujar, deshacer y ampliar")
        _ = app.wait(for: .notRunning, timeout: 2)
        XCTAssertEqual(app.state, .runningForeground, "La app se cerró")
    }

    func testATextBoxCanBeWrittenAndTextPasted() {
        openSampleNotebook()

        app.buttons["Insertar"].tap()
        let textBox = app.buttons["Cuadro de texto"]
        XCTAssertTrue(textBox.waitForExistence(timeout: 5))
        textBox.tap()
        typeInEditor("Nota del iPhone")
        XCTAssertTrue(app.staticTexts["Nota del iPhone"].waitForExistence(timeout: 5))
        app.buttons["Listo"].tap()

        app.buttons["Insertar"].tap()
        let paste = app.buttons["Pegar"]
        XCTAssertTrue(paste.waitForExistence(timeout: 5))
        paste.tap()
        XCTAssertTrue(app.staticTexts["Texto pegado"].waitForExistence(timeout: 5))
    }

    func testAMarkdownPageCanBeEdited() {
        openSampleNotebook()
        app.buttons["Hoja siguiente"].tap()
        app.buttons["Hoja siguiente"].tap()
        assertTitle(contains: "Hoja 3 de 3")
        XCTAssertTrue(app.staticTexts["Hola Markdown"].waitForExistence(timeout: 10))

        app.buttons["Editar"].tap()
        let editor = app.textViews["Texto Markdown"]
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        editor.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.98)).tap()
        editor.typeText("\n\n## Escrito en el iPhone\n")
        app.buttons["Ver"].tap()

        XCTAssertTrue(app.staticTexts["Escrito en el iPhone"].waitForExistence(timeout: 10))
    }

    func testPagesOfBothKindsCanBeAddedAndDeleted() {
        openSampleNotebook()

        app.buttons["Nueva hoja"].tap()
        let drawingPage = app.buttons["Hoja de dibujo"]
        XCTAssertTrue(drawingPage.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Hoja Markdown"].exists)
        drawingPage.tap()
        assertTitle(contains: "Hoja 4 de 4")

        app.buttons["Hojas"].tap()
        let delete = app.buttons["Eliminar esta hoja"]
        XCTAssertTrue(delete.waitForExistence(timeout: 5))
        delete.tap()
        app.buttons["Eliminar hoja"].firstMatch.tap()
        assertTitle(contains: "Hoja 3 de 3")
    }

    func testBuildingADiagramWithShapesAndAnArrow() {
        openSampleNotebook()

        insertShape("Cuadrado")
        dragElement(app.staticTexts["Cuadrado"], to: screenPoint(0.25, 0.6))
        app.buttons["Editar texto"].tap()
        typeInEditor("App")
        XCTAssertTrue(app.staticTexts["Cuadrado: App"].waitForExistence(timeout: 5))

        insertShape("Cilindro")
        dragElement(app.staticTexts["Cilindro"], to: screenPoint(0.7, 0.6))
        app.buttons["Girar"].tap()

        app.staticTexts["Cuadrado: App"].tap()
        app.buttons["Conectar"].tap()
        app.buttons["Con flecha"].tap()
        XCTAssertTrue(app.staticTexts["Toca el elemento de destino"].waitForExistence(timeout: 5))
        app.staticTexts["Cilindro"].tap()
        XCTAssertTrue(app.staticTexts["Conexión seleccionada"].waitForExistence(timeout: 5))
        app.buttons["Listo"].tap()

        // Se guardó: sigue ahí al volver a abrir el cuaderno.
        app.navigationBars.buttons["Cuadernos"].tap()
        openSampleNotebook()
        XCTAssertTrue(app.staticTexts["Cuadrado: App"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Hola desde el iPad"].exists)
    }

    func testInsertingAMermaidDiagram() {
        openSampleNotebook()

        app.buttons["Insertar"].tap()
        let mermaid = app.buttons["Diagrama Mermaid"]
        XCTAssertTrue(mermaid.waitForExistence(timeout: 5))
        mermaid.tap()
        let insert = app.buttons["Confirmar diagrama"]
        XCTAssertTrue(insert.waitForExistence(timeout: 10))
        let enabled = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isEnabled == true"), object: insert)
        XCTAssertEqual(XCTWaiter().wait(for: [enabled], timeout: 20), .completed, "Mermaid no dibujó la plantilla")
        insert.tap()

        XCTAssertTrue(app.images["Diagrama Mermaid"].waitForExistence(timeout: 10))
        app.buttons["Listo"].tap()
        _ = app.wait(for: .notRunning, timeout: 2)
        XCTAssertEqual(app.state, .runningForeground, "La app se cerró")
    }

    /// El texto de ejemplo sigue en la hoja. Si no, deja en el log el árbol
    /// de elementos de la pantalla, para ver qué pasó.
    private func assertSampleTextIsShown(after step: String, file: StaticString = #filePath, line: UInt = #line) {
        // El zoom termina con una animación: se espera a que se asiente.
        if app.staticTexts["Hola desde el iPad"].waitForExistence(timeout: 5) { return }
        print("Árbol de elementos tras \(step):\n\(app.debugDescription)")
        XCTFail("El texto de ejemplo no está tras \(step)", file: file, line: line)
    }

    // MARK: - Utilidades

    /// Cierra un menú abierto tocando fuera, sin elegir nada, y espera a que
    /// desaparezca de verdad (su opción `item` deja de estar): si se abre otro
    /// menú mientras este aún se cierra, ese toque solo termina de cerrarlo.
    private func closeMenu(showing item: String, file: StaticString = #filePath, line: UInt = #line) {
        let gone = NSPredicate(format: "exists == false")
        for _ in 0..<2 {
            screenPoint(0.1, 0.95).tap()
            let closed = XCTNSPredicateExpectation(predicate: gone, object: app.buttons[item])
            if XCTWaiter().wait(for: [closed], timeout: 3) == .completed { return }
        }
        XCTFail("El menú no se cerró", file: file, line: line)
    }

    private func openSampleNotebook() {
        let card = app.buttons["Cuaderno 1"]
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        card.tap()
        XCTAssertTrue(app.buttons["Hoja siguiente"].waitForExistence(timeout: 5))
    }

    private func insertShape(_ title: String) {
        app.buttons["Insertar"].tap()
        let shapes = app.buttons["Figura"]
        XCTAssertTrue(shapes.waitForExistence(timeout: 5))
        shapes.tap()
        let shape = app.buttons[title]
        XCTAssertTrue(shape.waitForExistence(timeout: 5))
        shape.tap()
        XCTAssertTrue(app.staticTexts[title].waitForExistence(timeout: 5))
    }

    /// Arrastra un elemento (en el modo de mover) hasta un punto de la pantalla.
    private func dragElement(_ element: XCUIElement, to point: XCUICoordinate) {
        XCTAssertTrue(element.waitForExistence(timeout: 5))
        element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            .press(forDuration: 0.2, thenDragTo: point)
    }

    /// Escribe en el editor de texto abierto y guarda.
    private func typeInEditor(_ text: String) {
        let editor = app.textViews.firstMatch
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        editor.tap()
        editor.typeText(text)
        app.buttons["Guardar"].tap()
    }

    private func screenPoint(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
        app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y))
    }

    /// Espera a que el título de la barra diga, por ejemplo, "Hoja 2 de 2".
    private func assertTitle(contains text: String, file: StaticString = #filePath, line: UInt = #line) {
        // Es texto en las hojas de dibujo y un botón (menú) en las Markdown.
        let title = app.navigationBars.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
        if title.waitForExistence(timeout: 5) { return }
        // Deja en el log lo que había en pantalla, para saber qué pasó.
        print("Árbol de elementos sin \"\(text)\":\n\(app.debugDescription)")
        XCTFail("El título no muestra \"\(text)\"", file: file, line: line)
    }
}
