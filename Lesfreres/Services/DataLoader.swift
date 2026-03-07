//
//  DataLoader.swift
//  Lesfreres
//

import Foundation

enum DataLoaderError: Error {
    case resourceNotFound(String)
    case invalidFormat
}

struct DataLoader {
    static func loadProducts() throws -> [Product] {
        let data = try loadData(resource: "produkte", withExtension: "json", subdirectory: nil)
        return try JSONDecoder().decode([Product].self, from: data)
    }

    static func loadBeads() throws -> [Bead] {
        // Try JSON first, then fall back to TS format
        if let data = try? loadData(resource: "perlen", withExtension: "json", subdirectory: nil) {
            return try JSONDecoder().decode([Bead].self, from: data)
        }
        let data = try loadData(resource: "perlen", withExtension: "ts", subdirectory: nil)
        guard let source = String(data: data, encoding: .utf8) else {
            throw DataLoaderError.invalidFormat
        }
        let arrayString = extractJSONArray(from: source, arrayName: "perlenData")
        guard let jsonData = arrayString.data(using: .utf8) else {
            throw DataLoaderError.invalidFormat
        }
        return try JSONDecoder().decode([Bead].self, from: jsonData)
    }

    static func loadBeadGroups() throws -> [BeadGroup] {
        let data = try loadData(resource: "gruppen", withExtension: "json", subdirectory: nil)
        return try JSONDecoder().decode([BeadGroup].self, from: data)
    }

    private static func loadData(resource: String, withExtension ext: String, subdirectory: String?) throws -> Data {
        let importedURL = AppFileManager.urlForImportedResource(named: resource, ext: ext)
        if FileManager.default.fileExists(atPath: importedURL.path) {
            return try Data(contentsOf: importedURL)
        }
        // Try multiple subdirectory paths
        let subdirectories: [String?] = [subdirectory, "Resources", nil]
        for subdir in subdirectories {
            if let url = Bundle.main.url(forResource: resource, withExtension: ext, subdirectory: subdir) {
                return try Data(contentsOf: url)
            }
        }
        throw DataLoaderError.resourceNotFound("\(resource).\(ext)")
    }

    private static func extractJSONArray(from source: String, arrayName: String) -> String {
        guard let nameRange = source.range(of: "export const \(arrayName)") else {
            return "[]"
        }
        guard let start = source[nameRange.upperBound...].firstIndex(of: "[") else {
            return "[]"
        }
        var depth = 0
        var end: String.Index?
        for index in source[start...].indices {
            let char = source[index]
            if char == "[" {
                depth += 1
            } else if char == "]" {
                depth -= 1
                if depth == 0 {
                    end = index
                    break
                }
            }
        }
        guard let end else { return "[]" }
        return String(source[start...end])
    }
}
