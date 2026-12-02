//
//  ScriptedCameraScene.swift
//  BelloHub
//

#if DEBUG
import UIKit

/// The picture the scripted camera shows and "takes": a drawn face on a plain wall, so screenshots look like a photo.
/// DEBUG only; it never ships.
enum ScriptedCameraScene {
    static func draw(in context: CGContext, size: CGSize) {
        let unit = size.width / 402
        func fill(_ rect: CGRect, _ color: UIColor) {
            color.setFill()
            context.fillEllipse(in: CGRect(
                x: rect.minX * unit, y: rect.minY * unit, width: rect.width * unit, height: rect.height * unit
            ))
        }
        UIColor(red: 0.36, green: 0.30, blue: 0.27, alpha: 1).setFill()
        context.fill(CGRect(origin: .zero, size: size))
        fill(CGRect(x: 92, y: 46, width: 218, height: 300), UIColor(red: 0.16, green: 0.11, blue: 0.09, alpha: 1))
        fill(CGRect(x: 30, y: 382, width: 342, height: 340), UIColor(red: 0.91, green: 0.88, blue: 0.85, alpha: 1))
        fill(CGRect(x: 168, y: 270, width: 66, height: 150), UIColor(red: 0.72, green: 0.50, blue: 0.40, alpha: 1))
        fill(CGRect(x: 116, y: 90, width: 170, height: 228), UIColor(red: 0.87, green: 0.69, blue: 0.56, alpha: 1))
    }
}
#endif
