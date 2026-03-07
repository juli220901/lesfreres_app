//
//  AppFileManager.swift
//  Lesfreres
//

import Foundation

enum AppFileManager {
    static var appSupportURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let url = base.appendingPathComponent("Lesfreres", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    static var imagesURL: URL {
        let url = appSupportURL.appendingPathComponent("images", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    static func importImages(from folderURL: URL) throws {
        let fileManager = FileManager.default
        let enumerator = fileManager.enumerator(at: folderURL, includingPropertiesForKeys: [.isDirectoryKey])!
        for case let fileURL as URL in enumerator {
            let values = try fileURL.resourceValues(forKeys: [.isDirectoryKey])
            if values.isDirectory == true { continue }
            let relativePath = fileURL.path.replacingOccurrences(of: folderURL.path, with: "")
            let destination = imagesURL.appendingPathComponent(relativePath)
            try fileManager.createDirectory(at: destination.deletingLastPathComponent(), withIntermediateDirectories: true)
            if fileManager.fileExists(atPath: destination.path) {
                try fileManager.removeItem(at: destination)
            }
            try fileManager.copyItem(at: fileURL, to: destination)
        }
    }

    static func urlForImportedResource(named name: String, ext: String) -> URL {
        appSupportURL.appendingPathComponent("\(name).\(ext)")
    }
}
