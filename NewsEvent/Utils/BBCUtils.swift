//
//  BBCUtils.swift
//  NewsEvent
//
//  Created by User on 21/08/2025.
//

import Foundation

enum BBCImageURLProcessor {
    
    static func highResImageURL(from urlString: String, targetWidth: Int = 720) -> String {
        guard var components = URLComponents(string: urlString) else { return urlString }
        var pathParts = components.path.split(separator: "/")
        
        guard let sizeIndex = findSizeComponentIndex(in: pathParts),
              sizeIndex + 1 < pathParts.count else {
            return urlString
        }
        
        let isICFormat = (pathParts[sizeIndex] == "ic")
        pathParts[sizeIndex + 1] = Substring(newSizeComponent(for: isICFormat, targetWidth: targetWidth))
        
        components.path = "/" + pathParts.joined(separator: "/")
        return components.string ?? urlString
    }
}

private extension BBCImageURLProcessor {
    
    static func findSizeComponentIndex(in pathParts: [Substring]) -> Int? {
        pathParts.firstIndex(where: { $0 == "standard" || $0 == "ic" })
    }
    
    static func newSizeComponent(for isICFormat: Bool, targetWidth: Int) -> String {
        if isICFormat {
            return "\(targetWidth)x405"
        } else {
            return "\(targetWidth)"
        }
    }
}
