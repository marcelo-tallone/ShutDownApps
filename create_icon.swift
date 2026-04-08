import AppKit

let sizes: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024),
]

let dir = "ShutDownApps.iconset"
try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)

for (name, size) in sizes {
    let sz = CGFloat(size)
    let img = NSImage(size: NSSize(width: sz, height: sz))
    img.lockFocus()

    // Background: dark red circle
    let bgRect = NSRect(x: sz * 0.05, y: sz * 0.05, width: sz * 0.9, height: sz * 0.9)
    let bg = NSBezierPath(ovalIn: bgRect)
    NSColor(red: 0.8, green: 0.15, blue: 0.15, alpha: 1.0).setFill()
    bg.fill()

    // Inner circle (darker)
    let innerRect = NSRect(x: sz * 0.15, y: sz * 0.15, width: sz * 0.7, height: sz * 0.7)
    let inner = NSBezierPath(ovalIn: innerRect)
    NSColor(red: 0.6, green: 0.1, blue: 0.1, alpha: 1.0).setFill()
    inner.fill()

    // Power symbol: circle arc
    let center = NSPoint(x: sz / 2, y: sz / 2)
    let radius = sz * 0.22
    let arc = NSBezierPath()
    arc.appendArc(withCenter: center, radius: radius, startAngle: 50, endAngle: 310)
    NSColor.white.setStroke()
    arc.lineWidth = sz * 0.06
    arc.lineCapStyle = .round
    arc.stroke()

    // Power symbol: vertical line
    let line = NSBezierPath()
    line.move(to: NSPoint(x: sz / 2, y: sz / 2 + radius * 1.15))
    line.line(to: NSPoint(x: sz / 2, y: sz / 2 + radius * 0.15))
    NSColor.white.setStroke()
    line.lineWidth = sz * 0.06
    line.lineCapStyle = .round
    line.stroke()

    img.unlockFocus()

    if let tiff = img.tiffRepresentation,
       let rep = NSBitmapImageRep(data: tiff),
       let png = rep.representation(using: .png, properties: [:]) {
        let path = "\(dir)/\(name)"
        try? png.write(to: URL(fileURLWithPath: path))
        print("  \(name)")
    }
}

print("Iconset listo.")
