import XCTest
@testable import DrawPad

/// Estantes: cómo se arma la galería y cómo se mueven y renombran.
final class ShelfUseCasesTests: XCTestCase {
    private func summary(_ title: String, shelf: String? = nil) -> NotebookSummary {
        NotebookSummary(
            id: UUID(), title: title, cover: .standard, pageCount: 1,
            lastActivityAt: Date(timeIntervalSince1970: 0), shelf: shelf
        )
    }

    // MARK: - Bookcase

    func testWithoutNotebooksThereAreNoShelves() {
        XCTAssertEqual(Bookcase.shelves(of: []), [])
    }

    func testWithoutShelvesOnlyRecentAppears() {
        let notebooks = [summary("Ideas"), summary("Física")]

        let shelves = Bookcase.shelves(of: notebooks)

        XCTAssertEqual(shelves, [Shelf(kind: .recent, notebooks: notebooks)])
    }

    func testRecentComesFirstThenShelvesInOrderThenTheLooseOnes() {
        let ideas = summary("Ideas")
        let specs = summary("Specs API", shelf: "trabajo")
        let physics = summary("Física", shelf: "Universidad")
        let calculus = summary("Cálculo", shelf: "Universidad")
        let notebooks = [ideas, specs, physics, calculus]

        let shelves = Bookcase.shelves(of: notebooks)

        XCTAssertEqual(shelves.map(\.title), ["Recientes", "trabajo", "Universidad", "Sin estante"])
        XCTAssertEqual(shelves[0].notebooks, notebooks)
        XCTAssertEqual(shelves[2].notebooks, [physics, calculus])
        XCTAssertEqual(shelves[3].notebooks, [ideas])
        XCTAssertEqual(shelves.map(\.name), [nil, "trabajo", "Universidad", nil])
    }

    func testWhenEveryNotebookHasAShelfThereIsNoLooseShelf() {
        let shelves = Bookcase.shelves(of: [summary("Física", shelf: "Universidad")])

        XCTAssertEqual(shelves.map(\.kind), [.recent, .named("Universidad")])
    }

    // MARK: - Mover a un estante

    func testMovingPutsTheTrimmedShelfAndKeepsTheRest() throws {
        let notebook = Notebook.sample(title: "Física", cover: NotebookCover(color: .red, style: .spine))
        let library = InMemoryLibrary(notebooks: [notebook])

        try MoveToShelfUseCase(notebooks: library).execute(id: notebook.id, shelf: "  Universidad ")

        var expected = notebook
        expected.shelf = "Universidad"
        XCTAssertEqual(try library.findNotebook(id: notebook.id), expected)
    }

    func testMovingToNoShelfOrABlankOneTakesItOut() throws {
        let notebook = Notebook.sample(shelf: "Universidad")
        let library = InMemoryLibrary(notebooks: [notebook])
        let move = MoveToShelfUseCase(notebooks: library)

        try move.execute(id: notebook.id, shelf: "   ")
        XCTAssertNil(try library.findNotebook(id: notebook.id)?.shelf)

        try move.execute(id: notebook.id, shelf: "Trabajo")
        try move.execute(id: notebook.id, shelf: nil)
        XCTAssertNil(try library.findNotebook(id: notebook.id)?.shelf)
    }

    func testMovingFailsWhenTheNotebookDoesNotExist() {
        XCTAssertThrowsError(
            try MoveToShelfUseCase(notebooks: InMemoryLibrary()).execute(id: UUID(), shelf: "Trabajo")
        ) { error in
            XCTAssertEqual(error as? DrawingError, .notebookNotFound)
        }
    }

    // MARK: - Renombrar un estante

    func testRenamingAShelfChangesAllItsNotebooksAndOnlyThem() throws {
        let physics = Notebook.sample(title: "Física", shelf: "Uni")
        let calculus = Notebook.sample(title: "Cálculo", shelf: "Uni")
        let specs = Notebook.sample(title: "Specs", shelf: "Trabajo")
        let ideas = Notebook.sample(title: "Ideas")
        let library = InMemoryLibrary(notebooks: [physics, calculus, specs, ideas])

        try RenameShelfUseCase(notebooks: library).execute(from: "Uni", to: " Universidad ")

        XCTAssertEqual(try library.findNotebook(id: physics.id)?.shelf, "Universidad")
        XCTAssertEqual(try library.findNotebook(id: calculus.id)?.shelf, "Universidad")
        XCTAssertEqual(try library.findNotebook(id: specs.id)?.shelf, "Trabajo")
        XCTAssertNil(try library.findNotebook(id: ideas.id)?.shelf)
    }

    func testRenamingAShelfToABlankNameIsRejected() {
        let notebook = Notebook.sample(shelf: "Uni")
        let library = InMemoryLibrary(notebooks: [notebook])

        XCTAssertThrowsError(try RenameShelfUseCase(notebooks: library).execute(from: "Uni", to: "  ")) { error in
            XCTAssertEqual(error as? DrawingError, .invalidShelfName)
        }
        XCTAssertEqual(try library.findNotebook(id: notebook.id)?.shelf, "Uni")
    }
}
