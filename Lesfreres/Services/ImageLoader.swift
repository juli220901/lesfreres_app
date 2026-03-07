//
//  ImageLoader.swift
//  Lesfreres
//

import SwiftUI

enum ImageLoader {
    static func loadImage(named name: String, subdirectory: String?) -> Image {
        // Try local app support first
        if let appSupportURL = localImageURL(named: name, subdirectory: subdirectory),
           let image = platformImage(from: appSupportURL) {
            return image
        }
        
        // Extract base name and extension
        let (baseName, ext) = splitNameAndExtension(name)
        
        // Build list of subdirectories to try
        var subdirectoriesToTry: [String?] = []
        if let subdir = subdirectory {
            subdirectoriesToTry.append(subdir)
            // Also try without "Resources/" prefix
            if subdir.hasPrefix("Resources/") {
                subdirectoriesToTry.append(String(subdir.dropFirst("Resources/".count)))
            }
            // Try with just the last path component (e.g., "perlen" from "Resources/images/perlen")
            let lastComponent = (subdir as NSString).lastPathComponent
            subdirectoriesToTry.append(lastComponent)
            // Try images/x path
            if subdir.contains("images/") {
                if let range = subdir.range(of: "images/") {
                    subdirectoriesToTry.append(String(subdir[range.lowerBound...]))
                }
            }
        }
        subdirectoriesToTry.append(nil) // Try bundle root
        
        for subdir in subdirectoriesToTry {
            // Try with extracted extension
            if let bundleURL = Bundle.main.url(forResource: baseName, withExtension: ext, subdirectory: subdir),
               let image = platformImage(from: bundleURL) {
                return image
            }
        }
        
        return Image(systemName: "photo")
    }
    
    /// Debug function to find where images are in the bundle
    static func debugBundleContents() {
        print("=== Bundle Debug ===")
        print("Bundle path: \(Bundle.main.bundlePath)")
        
        let fileManager = FileManager.default
        if let enumerator = fileManager.enumerator(atPath: Bundle.main.bundlePath) {
            var pngFiles: [String] = []
            while let file = enumerator.nextObject() as? String {
                if file.hasSuffix(".png") || file.hasSuffix(".jpg") || file.hasSuffix(".webp") {
                    pngFiles.append(file)
                    if pngFiles.count <= 20 { // Only print first 20
                        print("Found: \(file)")
                    }
                }
            }
            print("Total image files found: \(pngFiles.count)")
        }
        print("=== End Debug ===")
    }
    
    private static func splitNameAndExtension(_ name: String) -> (String, String?) {
        let url = URL(fileURLWithPath: name)
        let ext = url.pathExtension
        let baseName = url.deletingPathExtension().lastPathComponent
        return (baseName, ext.isEmpty ? nil : ext)
    }

    private static func localImageURL(named name: String, subdirectory: String?) -> URL? {
        var url = AppFileManager.imagesURL
        if let subdirectory {
            url = url.appendingPathComponent(subdirectory.replacingOccurrences(of: "Resources/", with: ""), isDirectory: true)
        }
        return url.appendingPathComponent(name)
    }

    private static func platformImage(from url: URL) -> Image? {
        #if os(macOS)
        if let nsImage = NSImage(contentsOf: url) {
            return Image(nsImage: nsImage)
        }
        #else
        if let uiImage = UIImage(contentsOfFile: url.path) {
            return Image(uiImage: uiImage)
        }
        #endif
        return nil
    }
}
