// Renders the 1024px app icon (red squircle + music.note.slash) to the PNG path given as argument.
import Cocoa

let size: CGFloat = 1024
let img = NSImage(size: NSSize(width: size, height: size))
img.lockFocus()

// macOS icon grid: 824px body centered in a 1024px canvas, room left for the drop shadow.
let body = NSRect(x: 100, y: 100, width: 824, height: 824)
let path = NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185)
let shadow = NSShadow()
shadow.shadowColor = NSColor.black.withAlphaComponent(0.3)
shadow.shadowOffset = NSSize(width: 0, height: -10)
shadow.shadowBlurRadius = 24
NSGraphicsContext.saveGraphicsState()
shadow.set()
NSColor.systemRed.setFill()
path.fill()
NSGraphicsContext.restoreGraphicsState()
NSGradient(starting: .systemRed, ending: NSColor(red: 0.55, green: 0, blue: 0.1, alpha: 1))!.draw(in: path, angle: -90)

let cfg = NSImage.SymbolConfiguration(pointSize: 420, weight: .semibold).applying(.init(paletteColors: [.white]))
let glyph = NSImage(systemSymbolName: "music.note.slash", accessibilityDescription: nil)!.withSymbolConfiguration(cfg)!
let g = glyph.size
glyph.draw(in: NSRect(x: body.midX - g.width / 2, y: body.midY - g.height / 2, width: g.width, height: g.height))
img.unlockFocus()

let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
