import Foundation
import XCTest
@testable import AINotebookCore

final class RetrievalDiagnosticExportTests: XCTestCase {
    func testRankBoundaryMissingGoldAndMultipleGoldChunks() throws {
        let rows = try RetrievalDiagnosticExport.rows(queryId: "q001", query: "question",
            gold: [(10, "doc#0"), (20, "doc#1"), (30, "doc#2"), (40, "doc#3")],
            retrieved: [99, 10, 20, 20, 40], k: 2, fetchK: 4, embedderMode: "nl")
        XCTAssertEqual(rows.map(\.retrievedRank), [2, 3, nil, nil])
        XCTAssertEqual(rows.map(\.hit), [true, false, false, false])
        let report = RetrievalDiagnosticExport.failuresMarkdown(rows)
        XCTAssertTrue(report.contains("| Hit | 1 |"))
        XCTAssertTrue(report.contains("| Gold never retrieved | 2 |"))
        XCTAssertTrue(report.contains("| Gold retrieved below cut-off | 1 |"))
        XCTAssertTrue(report.contains("| q001 | doc#1 | 3 | 2 | 4 | nl | question |"))
        XCTAssertFalse(report.contains("| q001 | doc#0 |"))
    }

    func testJSONNullAndCSVQuotedCommaQuoteNewline() throws {
        let query = "Why, \"this\"?\nNext line"
        let rows = try RetrievalDiagnosticExport.rows(queryId: "q002", query: query,
            gold: [(7, "doc#0")], retrieved: [], k: 8, fetchK: 24, embedderMode: "lexical")
        let decoded = try XCTUnwrap(JSONSerialization.jsonObject(with: RetrievalDiagnosticExport.json(rows)) as? [[String: Any]])
        let row = try XCTUnwrap(decoded.first)
        XCTAssertEqual(Set(row.keys), ["queryId", "query", "expectedChunk", "retrievedRank", "hit", "k", "fetchK", "embedderMode"])
        XCTAssertEqual(row["queryId"] as? String, "q002")
        XCTAssertEqual(row["query"] as? String, query)
        XCTAssertEqual(row["expectedChunk"] as? String, "doc#0")
        XCTAssertTrue(row["retrievedRank"] is NSNull)
        XCTAssertEqual(row["hit"] as? Bool, false)
        XCTAssertEqual(row["k"] as? Int, 8)
        XCTAssertEqual(row["fetchK"] as? Int, 24)
        XCTAssertEqual(row["embedderMode"] as? String, "lexical")
        XCTAssertEqual(RetrievalDiagnosticExport.csv(rows),
            "queryId,query,expectedChunk,retrievedRank,hit,k,fetchK,embedderMode\r\n"
            + "\"q002\",\"Why, \"\"this\"\"?\nNext line\",\"doc#0\",\"\",\"false\",\"8\",\"24\",\"lexical\"\r\n")
    }

    func testEmptyAndAllHitReportsAndMarkdownEscaping() throws {
        XCTAssertEqual((try JSONSerialization.jsonObject(with: RetrievalDiagnosticExport.json([])) as? [Any])?.count, 0)
        XCTAssertEqual(RetrievalDiagnosticExport.csv([]).components(separatedBy: "\r\n").count, 2)
        let hit = try RetrievalDiagnosticExport.rows(queryId: "q1", query: "hit", gold: [(1, "doc#0")],
            retrieved: [1], k: 8, fetchK: 1, embedderMode: "nl")
        XCTAssertEqual(hit.map(\.hit), [true]) // fetchK need not reach k
        XCTAssertTrue(RetrievalDiagnosticExport.failuresMarkdown(hit).contains("## Gold never retrieved\n\nNone."))
        XCTAssertTrue(RetrievalDiagnosticExport.failuresMarkdown([]).contains("| Hit | 0 |"))
        let miss = try RetrievalDiagnosticExport.rows(queryId: "q1", query: "a|b\n<script>", gold: [(1, "doc#0")],
            retrieved: [], k: 1, fetchK: 1, embedderMode: "nl")
        XCTAssertTrue(RetrievalDiagnosticExport.failuresMarkdown(miss).contains("a&#124;b &lt;script>"))
    }

    func testInvalidWindowsAndAtomicOutputInNewDirectory() throws {
        for (k, fetchK) in [(0, 1), (1, 0), (-1, 2)] {
            XCTAssertThrowsError(try RetrievalDiagnosticExport.rows(queryId: "q", query: "q", gold: [],
                retrieved: [], k: k, fetchK: fetchK, embedderMode: "nl"))
        }
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appendingPathComponent("nested/eval.json")
        try RetrievalDiagnosticExport.write(Data("first".utf8), to: file)
        try RetrievalDiagnosticExport.write(Data("second".utf8), to: file)
        XCTAssertEqual(try String(contentsOf: file, encoding: .utf8), "second")
    }
}
