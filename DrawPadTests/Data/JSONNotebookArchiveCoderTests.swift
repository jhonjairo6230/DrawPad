import XCTest
@testable import DrawPad

final class JSONNotebookArchiveCoderTests: XCTestCase {
    private let coder = JSONNotebookArchiveCoder()

    /// Un cuaderno con todo lo que puede tener: tapa dibujada, hojas con papel
    /// distinto y todos los tipos de elemento.
    private func fullBundle() -> NotebookBundle {
        let notebook = Notebook.sample(
            title: "Arquitectura",
            createdAt: Date(timeIntervalSince1970: 1_700_000_000.25),
            cover: NotebookCover(
                color: .purple, style: .drawn,
                drawing: CoverDrawing(strokesData: Data("tapa".utf8), imageData: Data("png".utf8))
            ),
            shelf: "Universidad"
        )
        let first = Drawing.sample(
            notebookID: notebook.id, strokes: "trazos", thumbnail: "mini",
            createdAt: Date(timeIntervalSince1970: 1), updatedAt: Date(timeIntervalSince1970: 5),
            background: .dots, theme: .dark
        )
        let second = Drawing.sample(notebookID: notebook.id, createdAt: Date(timeIntervalSince1970: 2))
        let spec = Drawing.sample(
            notebookID: notebook.id, createdAt: Date(timeIntervalSince1970: 3),
            kind: .markdown, markdown: "# Spec\n\n| a | b |\n|---|---|"
        )
        let api = PageElement.sampleShape(pageID: second.id, .rectangle, label: "API")
        let queue = PageElement.sampleShape(pageID: second.id, .cylinder, label: "Kafka", quarterTurns: 1)
        return NotebookBundle(
            notebook: notebook,
            pages: [first, second, spec],
            elements: [
                .sampleText(pageID: first.id, "Hola\nmundo"),
                .sampleImage(pageID: first.id, data: "imagen"),
                api,
                queue,
                .sampleConnector(pageID: second.id, from: api.id, to: queue.id, style: .line),
                .sampleMermaid(pageID: second.id, source: "graph TD\n A-->B", image: "diagrama"),
            ]
        )
    }

    func testAWrittenNotebookReadsBackExactlyTheSame() throws {
        let bundle = fullBundle()

        let decoded = try coder.decode(try coder.encode(bundle))

        XCTAssertEqual(decoded, bundle)
        XCTAssertEqual(coder.fileExtension, "drawpad")
    }

    func testTheStrokesImageIsWrittenForWindowsButNotReadBack() throws {
        var bundle = fullBundle()
        let page = try XCTUnwrap(bundle.pages.first)
        bundle.strokesSnapshots[page.id] = StrokesSnapshot(
            image: Data("png".utf8), frame: CGRect(x: 10, y: 20.5, width: 300, height: 200)
        )

        let data = try coder.encode(bundle)

        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(json["version"] as? Int, 2) // Campo opcional: no cambia la versión.
        let pages = try XCTUnwrap(json["pages"] as? [[String: Any]])
        let image = try XCTUnwrap(pages[0]["strokesImage"] as? [String: Any])
        XCTAssertEqual(image["png"] as? String, Data("png".utf8).base64EncodedString())
        XCTAssertEqual(image["y"] as? Double, 20.5)
        XCTAssertEqual(image["width"] as? Double, 300)
        XCTAssertNil(pages[1]["strokesImage"])
        // Al leer, el iPad rehace la imagen desde los trazos: no la guarda.
        let decoded = try coder.decode(data)
        XCTAssertEqual(decoded.strokesSnapshots, [:])
        XCTAssertEqual(decoded.pages, bundle.pages)
    }

    func testTheFileSaysWhatItIsAndWhichVersion() throws {
        let json = try JSONSerialization.jsonObject(with: try coder.encode(fullBundle())) as? [String: Any]

        XCTAssertEqual(json?["format"] as? String, "drawpad-notebook")
        XCTAssertEqual(json?["version"] as? Int, JSONNotebookArchiveCoder.currentVersion)
    }

    func testAVersion1FileWithoutPageKindsIsReadAsDrawingPages() throws {
        var json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: try coder.encode(fullBundle())) as? [String: Any]
        )
        json["version"] = 1
        var pages = try XCTUnwrap(json["pages"] as? [[String: Any]])
        for index in pages.indices {
            pages[index].removeValue(forKey: "kind")
            pages[index].removeValue(forKey: "markdown")
        }
        json["pages"] = pages

        let decoded = try coder.decode(try JSONSerialization.data(withJSONObject: json))

        XCTAssertEqual(decoded.pages.map(\.kind), [.drawing, .drawing, .drawing])
        XCTAssertEqual(decoded.pages.map(\.markdown), ["", "", ""])
    }

    func testSomethingThatIsNotANotebookIsRejected() {
        let notNotebooks = [
            Data("no soy json".utf8),
            Data("{}".utf8),
            Data(#"{"format": "otra-app", "version": 1}"#.utf8),
            // Cabecera correcta pero sin contenido.
            Data(#"{"format": "drawpad-notebook", "version": 1}"#.utf8),
        ]
        for data in notNotebooks {
            XCTAssertThrowsError(try coder.decode(data)) { error in
                XCTAssertEqual(error as? DrawingError, .importFailed)
            }
        }
    }

    func testAFileFromANewerVersionGivesItsOwnError() {
        let future = Data(#"{"format": "drawpad-notebook", "version": 99, "algoNuevo": true}"#.utf8)

        XCTAssertThrowsError(try coder.decode(future)) { error in
            XCTAssertEqual(error as? DrawingError, .unsupportedArchiveVersion)
        }
    }

    func testUnknownValuesFallBackAndUnknownElementsAreSkipped() throws {
        var json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: try coder.encode(fullBundle())) as? [String: Any]
        )
        var notebook = try XCTUnwrap(json["notebook"] as? [String: Any])
        notebook["coverColor"] = "fucsia"
        json["notebook"] = notebook
        var pages = try XCTUnwrap(json["pages"] as? [[String: Any]])
        pages[0]["background"] = "hexagonos"
        json["pages"] = pages
        var elements = try XCTUnwrap(json["elements"] as? [[String: Any]])
        elements[0]["kind"] = "holograma"
        json["elements"] = elements

        let decoded = try coder.decode(try JSONSerialization.data(withJSONObject: json))

        XCTAssertEqual(decoded.notebook.cover.color, NotebookCover.standard.color)
        XCTAssertEqual(decoded.notebook.cover.style, .drawn)
        XCTAssertEqual(decoded.pages[0].background, .blank)
        XCTAssertEqual(decoded.elements.count, fullBundle().elements.count - 1)
    }

    func testTheShelfTravelsInTheFileAndAFileWithoutItHasNone() throws {
        var json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: try coder.encode(fullBundle())) as? [String: Any]
        )
        var notebook = try XCTUnwrap(json["notebook"] as? [String: Any])
        XCTAssertEqual(notebook["shelf"] as? String, "Universidad")

        // Un archivo de antes de los estantes no tiene la clave.
        notebook["shelf"] = nil
        json["notebook"] = notebook
        let decoded = try coder.decode(try JSONSerialization.data(withJSONObject: json))

        XCTAssertNil(decoded.notebook.shelf)
    }
}
