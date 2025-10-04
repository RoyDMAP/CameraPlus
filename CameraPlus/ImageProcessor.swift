//
//  ImageProcessor.swift
//  CameraPlus
//
//  Created by Roy Dimapilis on 10/4/25.
//

import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins

final class ImageProcessor {
    private let context = CIContext(options: nil)
    
    func apply(filter: FilterOption, intensity: Double, to image: UIImage) -> UIImage {
        let t = max(0, min(1, intensity))
        guard filter != .original else { return image }
        guard let ciInput = CIImage(image: image) else { return image }
        
        let outputCI: CIImage?
        
        switch filter {
        case .noir:
            let f = CIFilter.photoEffectNoir()
            f.inputImage = ciInput
            outputCI = f.outputImage
            
        case .sepia:
            let f = CIFilter.sepiaTone()
            f.inputImage = ciInput
            f.intensity = Float(t)
            outputCI = f.outputImage
            
        case .colorControls:
            let f = CIFilter.colorControls()
            f.inputImage = ciInput
            f.saturation = Float(0.5 + t)
            f.contrast   = Float(0.9 + t * 0.4)
            f.brightness = Float((t - 0.5) * 0.2)
            outputCI = f.outputImage
            
        case .comic:
            let f = CIFilter.comicEffect()
            f.inputImage = ciInput
            outputCI = f.outputImage
            
        case .blur:
            let f = CIFilter.gaussianBlur()
            f.inputImage = ciInput
            f.radius = Float(t * 10)
            outputCI = f.outputImage
            
        case .original:
            outputCI = ciInput
        }
        
        guard
            let finalCI = outputCI,
            let cg = context.createCGImage(finalCI, from: finalCI.extent)
        else {
            return image
        }
        
        return UIImage(cgImage: cg, scale: image.scale, orientation: image.imageOrientation)
    }
}
