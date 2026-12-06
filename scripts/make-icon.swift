// Renders the Focus Time app icon into an .iconset folder.
// Usage: swift scripts/make-icon.swift <output.iconset>
import AppKit

guard CommandLine.arguments.count > 1 else {
    print("usage: make-icon.swift <output.iconset>")
    exit(1)
}
let outDir = URL(fileURLWithPath: CommandLine.arguments[1])

let variants: [(String, Int)] = [
    ("icon_16x16", 16), ("icon_16x16@2x", 32),
    ("icon_32x32", 32), ("icon_32x32@2x", 64),
    ("icon_128x128", 128), ("icon_128x128@2x", 256),
    ("icon_256x256", 256), ("icon_256x256@2x", 512),
    ("icon_512x512", 512), ("icon_512x512@2x", 1024),
]

func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: r, green: g, blue: b, alpha: a)
}

func render(_ px: Int) -> Data? {
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    ), let gc = NSGraphicsContext(bitmapImageRep: rep) else { return nil }

    let ctx = gc.cgContext
    let s = CGFloat(px)
    let inset = s * 0.09
    let rect = CGRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
    let space = CGColorSpace(name: CGColorSpace.sRGB)!

    // Background squircle
    let bg = CGPath(roundedRect: rect, cornerWidth: rect.width * 0.225,
                    cornerHeight: rect.width * 0.225, transform: nil)
    ctx.saveGState()
    ctx.addPath(bg)
    ctx.clip()
    let bgGrad = CGGradient(colorsSpace: space,
                            colors: [rgb(0.16, 0.14, 0.34), rgb(0.05, 0.05, 0.13)] as CFArray,
                            locations: nil)!
    ctx.drawLinearGradient(bgGrad, start: CGPoint(x: rect.midX, y: rect.maxY),
                           end: CGPoint(x: rect.midX, y: rect.minY), options: [])
    ctx.restoreGState()

    let center = CGPoint(x: s / 2, y: s / 2)
    let radius = rect.width * 0.30
    let lineWidth = rect.width * 0.085

    // Ring track
    ctx.setLineWidth(lineWidth)
    ctx.setStrokeColor(rgb(1, 1, 1, 0.12))
    ctx.addArc(center: center, radius: radius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.strokePath()

    // Progress arc (three quarters, starting at 12 o'clock, clockwise)
    let arc = CGMutablePath()
    arc.addArc(center: center, radius: radius, startAngle: .pi / 2, endAngle: -.pi, clockwise: true)
    ctx.saveGState()
    ctx.addPath(arc)
    ctx.setLineWidth(lineWidth)
    ctx.setLineCap(.round)
    ctx.replacePathWithStrokedPath()
    ctx.clip()
    let arcGrad = CGGradient(colorsSpace: space,
                             colors: [rgb(0.35, 0.86, 1.0), rgb(0.38, 0.52, 1.0),
                                      rgb(0.66, 0.42, 1.0), rgb(0.98, 0.42, 0.72)] as CFArray,
                             locations: nil)!
    ctx.drawLinearGradient(arcGrad, start: CGPoint(x: rect.maxX, y: rect.maxY),
                           end: CGPoint(x: rect.minX, y: rect.minY), options: [])
    ctx.restoreGState()

    // Center dot
    let dot = rect.width * 0.07
    ctx.setFillColor(rgb(1, 1, 1, 0.9))
    ctx.fillEllipse(in: CGRect(x: center.x - dot / 2, y: center.y - dot / 2, width: dot, height: dot))

    gc.flushGraphics()
    return rep.representation(using: .png, properties: [:])
}

try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
for (name, px) in variants {
    guard let data = render(px) else { print("failed to render \(name)"); exit(1) }
    try data.write(to: outDir.appendingPathComponent("\(name).png"))
}
print("icon written to \(outDir.path)")
