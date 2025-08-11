//
//  FlagDecoder.swift
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//


import UIKit

struct FlagDecoder {
    static func imageFromBase64Flag(_ flagString: String) -> UIImage? {
        var base64: String
        if let commaIndex = flagString.firstIndex(of: ",") {
            base64 = String(flagString[flagString.index(after: commaIndex)...])
        } else {
            base64 = flagString
        }
        guard let data = Data(base64Encoded: base64) else { return nil }
        return UIImage(data: data)
    }
}

