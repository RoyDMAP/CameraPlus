//
//  FilterOption.swift
//  CameraPlus
//
//  Created by Roy Dimapilis on 10/4/25.
//

import Foundation

enum FilterOption: String, CaseIterable, Identifiable {
    case original = "Original"
    case noir = "Noir"
    case sepia = "Sepia"
    case colorControls = "Color Controls"
    case comic = "Comic"
    case blur = "Blur"
    
    var id: String { rawValue }
    
    /// Returns whether this filter supports intensity adjustment
    var supportsIntensity: Bool {
        switch self {
        case .sepia, .colorControls, .blur:
            return true
        default:
            return false
        }
    }
}
