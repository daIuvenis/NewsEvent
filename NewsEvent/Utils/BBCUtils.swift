//
//  BBCUtils.swift
//  NewsEvent
//
//  Created by User on 21/08/2025.
//

import Foundation

func bbcHighResImage(from urlString: String, targetWidth: Int = 720) -> String {
    guard var comps = URLComponents(string: urlString) else { return urlString }
    var parts = comps.path.split(separator: "/")

    guard let idx = parts.firstIndex(where: { $0 == "standard" || $0 == "ic" }),
          idx + 1 < parts.count else {
        return urlString
    }

    let isIC = (parts[idx] == "ic")
    if isIC {
        parts[idx + 1] = Substring("\(targetWidth)x405")
    } else {
        parts[idx + 1] = Substring("\(targetWidth)")
    }

    comps.path = "/" + parts.joined(separator: "/")
    return comps.string ?? urlString
}
