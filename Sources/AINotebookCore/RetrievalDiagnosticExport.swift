import Foundation

/// One expected chunk per query, ranked within a specific fetched candidate window.
/// Multi-gold queries produce multiple rows rather than hiding partially missed gold.
public struct RetrievalDiagnosticRow: Encodable, Sendable {
    public let queryId: String
    public let query: String
    public let expectedChunk: String
    public let retrievedRank: Int?
    public let k: Int
    public let fetchK: Int
    public let embedderMode: String
    public var hit: Bool { retrievedRank.map { $0 <= k } ?? false }

    private enum CodingKeys: String, CodingKey {
        case queryId, query, expectedChunk, retrievedRank, hit, k, fetchK, embedderMode
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(queryId, forKey: .queryId)
        try c.encode(query, forKey: .query)
        try c.encode(expectedChunk, forKey: .expectedChunk)
        try c.encode(retrievedRank, forKey: .retrievedRank) // explicit null for absent gold
        try c.encode(hit, forKey: .hit)
        try c.encode(k, forKey: .k)
        try c.encode(fetchK, forKey: .fetchK)
        try c.encode(embedderMode, forKey: .embedderMode)
    }
}

public enum RetrievalDiagnosticExport {
    public static func rows(queryId: String, query: String,
                            gold: [(chunkId: Int64, label: String)], retrieved: [Int64],
                            k: Int, fetchK: Int, embedderMode: String) throws -> [RetrievalDiagnosticRow] {
        guard k > 0, fetchK > 0 else { throw EvalFailure("invalid_diagnostic_window") }
        let window = Array(retrieved.prefix(fetchK))
        return gold.map { expected in
            RetrievalDiagnosticRow(queryId: queryId, query: query, expectedChunk: expected.label,
                retrievedRank: window.firstIndex(of: expected.chunkId).map { $0 + 1 },
                k: k, fetchK: fetchK, embedderMode: embedderMode)
        }
    }

    public static func json(_ rows: [RetrievalDiagnosticRow]) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(rows)
    }

    public static func csv(_ rows: [RetrievalDiagnosticRow]) -> String {
        func field(_ value: String) -> String {
            "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        let header = "queryId,query,expectedChunk,retrievedRank,hit,k,fetchK,embedderMode\r\n"
        return header + rows.map { row in
            [row.queryId, row.query, row.expectedChunk, row.retrievedRank.map(String.init) ?? "",
             String(row.hit), String(row.k), String(row.fetchK), row.embedderMode]
                .map(field).joined(separator: ",") + "\r\n"
        }.joined()
    }

    public static func failuresMarkdown(_ rows: [RetrievalDiagnosticRow]) -> String {
        func cell(_ value: String) -> String {
            value.replacingOccurrences(of: "&", with: "&amp;")
                .replacingOccurrences(of: "<", with: "&lt;")
                .replacingOccurrences(of: "|", with: "&#124;")
                .replacingOccurrences(of: "\r", with: " ")
                .replacingOccurrences(of: "\n", with: " ")
        }
        let absent = rows.filter { $0.retrievedRank == nil }
        let below = rows.filter { !$0.hit && $0.retrievedRank != nil }
        var md = "# Retrieval failure breakdown\n\n"
        md += "Counts are expected chunks, not queries when a query has multiple gold chunks. "
        md += "Never retrieved means absent from that row's fetchK window, not absent from the whole corpus.\n\n"
        md += "| Outcome | Count |\n|---|---:|\n"
        md += "| Hit | \(rows.filter(\.hit).count) |\n"
        md += "| Gold never retrieved | \(absent.count) |\n"
        md += "| Gold retrieved below cut-off | \(below.count) |\n"
        for (title, failures) in [("Gold never retrieved", absent), ("Gold retrieved below cut-off", below)] {
            md += "\n## \(title)\n\n"
            if failures.isEmpty { md += "None.\n"; continue }
            md += "| Query ID | Expected chunk | Rank | k | fetchK | Embedder | Query |\n|---|---|---:|---:|---:|---|---|\n"
            for row in failures {
                let fields = [row.queryId, row.expectedChunk, row.retrievedRank.map(String.init) ?? "—",
                              String(row.k), String(row.fetchK), row.embedderMode, row.query]
                md += "| " + fields.map(cell).joined(separator: " | ") + " |\n"
            }
        }
        return md
    }

    public static func write(_ data: Data, to url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
    }
}
