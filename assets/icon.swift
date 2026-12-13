import AppKit

let size: CGFloat = 1024
let img = NSImage(size: NSSize(width: size, height: size))
img.lockFocus()
let ctx = NSGraphicsContext.current!.cgContext

// macOS-style squircle background with margin
let inset: CGFloat = 100
let rect = NSRect(x: inset, y: inset, width: size - 2*inset, height: size - 2*inset)
let bg = NSBezierPath(roundedRect: rect, xRadius: 185, yRadius: 185)

// drop shadow
ctx.saveGState()
let shadow = NSShadow()
shadow.shadowColor = NSColor.black.withAlphaComponent(0.35)
shadow.shadowBlurRadius = 28
shadow.shadowOffset = NSSize(width: 0, height: -12)
shadow.set()
NSColor.black.setFill()
bg.fill()
ctx.restoreGState()

let grad = NSGradient(colors: [
    NSColor(calibratedRed: 0.10, green: 0.11, blue: 0.24, alpha: 1),
    NSColor(calibratedRed: 0.20, green: 0.16, blue: 0.42, alpha: 1)
])!
grad.draw(in: bg, angle: 90)

let gold = NSGradient(colors: [
    NSColor(calibratedRed: 1.00, green: 0.84, blue: 0.40, alpha: 1),
    NSColor(calibratedRed: 0.96, green: 0.62, blue: 0.18, alpha: 1)
])!

// Wing (three feathers) on the left
func feather(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> NSBezierPath {
    let p = NSBezierPath()
    p.move(to: NSPoint(x: x, y: y))
    p.curve(to: NSPoint(x: x - w, y: y + h),
            controlPoint1: NSPoint(x: x - w * 0.35, y: y + 10),
            controlPoint2: NSPoint(x: x - w * 0.9, y: y + h * 0.35))
    p.curve(to: NSPoint(x: x, y: y + h * 0.55),
            controlPoint1: NSPoint(x: x - w * 0.45, y: y + h * 0.95),
            controlPoint2: NSPoint(x: x - w * 0.12, y: y + h * 0.75))
    p.close()
    return p
}
let wing = NSBezierPath()
wing.append(feather(400, 560, 230, 170))
wing.append(feather(400, 485, 190, 140))
wing.append(feather(400, 415, 150, 110))
gold.draw(in: wing, angle: 90)

// Bold "H"
let hPath = NSBezierPath()
hPath.append(NSBezierPath(roundedRect: NSRect(x: 410, y: 300, width: 95, height: 420), xRadius: 22, yRadius: 22))
hPath.append(NSBezierPath(roundedRect: NSRect(x: 620, y: 300, width: 95, height: 420), xRadius: 22, yRadius: 22))
hPath.append(NSBezierPath(roundedRect: NSRect(x: 480, y: 465, width: 170, height: 85), xRadius: 10, yRadius: 10))
gold.draw(in: hPath, angle: 90)

// Dashboard bars under the H
let barColor = NSColor.white.withAlphaComponent(0.85)
barColor.setFill()
let bars: [(CGFloat, CGFloat)] = [(300, 30), (350, 55), (400, 42), (450, 72), (500, 58), (550, 90), (600, 70), (650, 105), (700, 85)]
for (x, h) in bars {
    NSBezierPath(roundedRect: NSRect(x: x + 10, y: 170, width: 32, height: h), xRadius: 8, yRadius: 8).fill()
}

img.unlockFocus()
let rep = NSBitmapImageRep(data: img.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
