//
//  FlagDecoder.swift
//  CowrywiseAssessment
//
//  Created by GIGL-IT on 05/08/2025.
//

// Provides utility for decoding Base64 flag images.

import UIKit

/// Utility for decoding Base64 encoded flag images into UIImage objects.
struct FlagDecoder {
    /// Converts a Base64 encoded flag string into a UIImage.
    ///
    /// - Parameter flagString: A string representing the flag image data in Base64 format.
    ///                         It may include a data URL prefix which will be stripped if present.
    /// - Returns: An optional UIImage created from the decoded Base64 data, or nil if the decoding fails.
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

