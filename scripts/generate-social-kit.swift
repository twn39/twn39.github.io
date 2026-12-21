#!/usr/bin/env swift

import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

struct RGBA {
    let r: CGFloat, g: CGFloat, b: CGFloat, a: CGFloat
    init(hex: UInt32, alpha: CGFloat = 1.0) {
        self.r = CGFloat((hex >> 16) & 0xFF) / 255.0
        self.g = CGFloat((hex >> 8) & 0xFF) / 255.0
        self.b = CGFloat(hex & 0xFF) / 255.0
        self.a = alpha
    }
    var cgColor: CGColor {
        CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [r, g, b, a])!
    }
}

enum C {
    static let bg       = RGBA(hex: 0x090D16)
    static let top      = RGBA(hex: 0x152036)
    static let bottom   = RGBA(hex: 0x0B1120)
    static let edge     = RGBA(hex: 0x1E293B)
    static let white    = RGBA(hex: 0xF8FAFC)
    static let muted    = RGBA(hex: 0x94A3B8)
    static let cobalt   = RGBA(hex: 0x3B82F6)
    static let cobaltHi = RGBA(hex: 0x60A5FA)
}

func makeCtx(_ w: Int, _ h: Int) -> CGContext {
    let cs = CGColorSpace(name: CGColorSpace.sRGB)!
    let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.setAllowsAntialiasing(true); ctx.setShouldAntialias(true); ctx.interpolationQuality = .high
    ctx.translateBy(x: 0, y: CGFloat(h)); ctx.scaleBy(x: 1, y: -1)
    return ctx
}

func savePNG(_ ctx: CGContext, to url: URL) throws {
    let img = ctx.makeImage()!
    let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, img, nil)
    CGImageDestinationFinalize(dest)
}

// Variant D ("Unified b + Active Bit") with optical centering (+0.8 X, -0.5 Y) on 64x64 grid.
func drawVariantD(in ctx: CGContext, rect: CGRect, primary: RGBA = C.white, accent: RGBA = C.cobalt) {
    ctx.saveGState()
    ctx.translateBy(x: rect.minX, y: rect.minY)
    ctx.scaleBy(x: rect.width / 64.0, y: rect.height / 64.0)

    let p = CGMutablePath()
    let x0: CGFloat = 15.8, y0: CGFloat = 11.5, stemX1: CGFloat = 25.0
    let bowlY0: CGFloat = 32.9, bowlMaxX: CGFloat = 51.0, y1: CGFloat = 51.5
    let outerR: CGFloat = 2.6, innerR: CGFloat = 1.4, elbowR: CGFloat = 2.0, bowlR: CGFloat = 9.3
    p.move(to: CGPoint(x: x0 + outerR, y: y0))
    p.addLine(to: CGPoint(x: stemX1 - innerR, y: y0))
    p.addArc(center: CGPoint(x: stemX1 - innerR, y: y0 + innerR), radius: innerR, startAngle: -.pi/2, endAngle: 0, clockwise: false)
    p.addLine(to: CGPoint(x: stemX1, y: bowlY0 - elbowR))
    p.addArc(center: CGPoint(x: stemX1 + elbowR, y: bowlY0 - elbowR), radius: elbowR, startAngle: .pi, endAngle: .pi/2, clockwise: true)
    p.addLine(to: CGPoint(x: bowlMaxX - bowlR, y: bowlY0))
    p.addArc(center: CGPoint(x: bowlMaxX - bowlR, y: bowlY0 + bowlR), radius: bowlR, startAngle: -.pi/2, endAngle: .pi/2, clockwise: false)
    p.addLine(to: CGPoint(x: x0 + outerR, y: y1))
    p.addArc(center: CGPoint(x: x0 + outerR, y: y1 - outerR), radius: outerR, startAngle: .pi/2, endAngle: .pi, clockwise: false)
    p.addLine(to: CGPoint(x: x0, y: y0 + outerR))
    p.addArc(center: CGPoint(x: x0 + outerR, y: y0 + outerR), radius: outerR, startAngle: .pi, endAngle: 1.5 * .pi, clockwise: false)
    p.closeSubpath()

    let u = CGMutablePath()
    let ux0: CGFloat = 28.6, ux1: CGFloat = 48.4, uy0: CGFloat = 11.5, uy1: CGFloat = 29.5
    let lr: CGFloat = 1.6, rr: CGFloat = 9.0
    u.move(to: CGPoint(x: ux0 + lr, y: uy0))
    u.addLine(to: CGPoint(x: ux1 - rr, y: uy0))
    u.addArc(center: CGPoint(x: ux1 - rr, y: uy0 + rr), radius: rr, startAngle: -.pi/2, endAngle: .pi/2, clockwise: false)
    u.addLine(to: CGPoint(x: ux0 + lr, y: uy1))
    u.addArc(center: CGPoint(x: ux0 + lr, y: uy1 - lr), radius: lr, startAngle: .pi/2, endAngle: .pi, clockwise: false)
    u.addLine(to: CGPoint(x: ux0, y: uy0 + lr))
    u.addArc(center: CGPoint(x: ux0 + lr, y: uy0 + lr), radius: lr, startAngle: .pi, endAngle: 1.5 * .pi, clockwise: false)
    u.closeSubpath()

    ctx.setFillColor(primary.cgColor); ctx.addPath(p); ctx.fillPath()
    ctx.setFillColor(accent.cgColor);  ctx.addPath(u); ctx.fillPath()
    ctx.restoreGState()
}

// Draws Variant D tightly cropped to its exact bounding box (35.2 x 40.0) for precise lockup alignment.
@discardableResult
func drawTightVariantD(in ctx: CGContext, origin: CGPoint, height: CGFloat) -> CGFloat {
    let scale = height / 40.0
    let width = 35.2 * scale
    let tile = 64.0 * scale
    drawVariantD(in: ctx, rect: CGRect(x: origin.x - 15.8 * scale, y: origin.y - 11.5 * scale, width: tile, height: tile))
    return width
}

@discardableResult
func drawText(_ ctx: CGContext, _ text: String, at pt: CGPoint, font: String, size: CGFloat, color: RGBA, tracking: CGFloat = 0) -> CGFloat {
    let f = CTFontCreateWithName(font as CFString, size, nil)
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): f,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): color.cgColor,
        NSAttributedString.Key(kCTKernAttributeName as String): tracking
    ]))
    let w = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
    ctx.saveGState()
    ctx.translateBy(x: pt.x, y: pt.y); ctx.scaleBy(x: 1, y: -1); ctx.textPosition = .zero
    CTLineDraw(line, ctx)
    ctx.restoreGState()
    return w
}

func drawBlueprintBg(_ ctx: CGContext, w: CGFloat, h: CGFloat, step: CGFloat, glowCenter: CGPoint, glowR: CGFloat) {
    let cs = CGColorSpace(name: CGColorSpace.sRGB)!
    ctx.setFillColor(C.bg.cgColor); ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
    let g = CGGradient(colorsSpace: cs, colors: [RGBA(hex: 0x3B82F6, alpha: 0.14).cgColor, RGBA(hex: 0x3B82F6, alpha: 0.0).cgColor] as CFArray, locations: [0, 1])!
    ctx.drawRadialGradient(g, startCenter: glowCenter, startRadius: 0, endCenter: glowCenter, endRadius: glowR, options: [.drawsAfterEndLocation])
    ctx.setStrokeColor(RGBA(hex: 0x60A5FA, alpha: 0.045).cgColor); ctx.setLineWidth(1)
    for x in stride(from: step, to: w, by: step) { ctx.move(to: CGPoint(x: x, y: 0)); ctx.addLine(to: CGPoint(x: x, y: h)) }
    for y in stride(from: step, to: h, by: step) { ctx.move(to: CGPoint(x: 0, y: y)); ctx.addLine(to: CGPoint(x: w, y: y)) }
    ctx.strokePath()
}

// 1. Universal Social Avatar (800x800 full-bleed, calibrated for 72% circular crop safe zone, zero border).
func renderSocialAvatar(to url: URL) throws {
    let S = 800
    let ctx = makeCtx(S, S)
    let cs = CGColorSpace(name: CGColorSpace.sRGB)!
    let bg = CGGradient(colorsSpace: cs, colors: [C.top.cgColor, C.bottom.cgColor] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(bg, start: CGPoint(x: 400, y: 0), end: CGPoint(x: 400, y: 800), options: [])

    let glow = CGGradient(colorsSpace: cs, colors: [RGBA(hex: 0x3B82F6, alpha: 0.16).cgColor, RGBA(hex: 0x3B82F6, alpha: 0).cgColor] as CFArray, locations: [0, 1])!
    ctx.drawRadialGradient(glow, startCenter: CGPoint(x: 470, y: 270), startRadius: 0, endCenter: CGPoint(x: 470, y: 270), endRadius: 340, options: [.drawsAfterEndLocation])

    // Calibrated so diagonal corners of 'B' sit cleanly at ~77% of circular crop radius.
    let drawSize = CGFloat(S) * 0.94
    let offset = (CGFloat(S) - drawSize) / 2.0
    drawVariantD(in: ctx, rect: CGRect(x: offset, y: offset, width: drawSize, height: drawSize))
    try savePNG(ctx, to: url)
}

// 2. X (Twitter) Header Banner (1500x500, strictly clearing bottom-left 360x200 avatar occlusion zone).
func renderXBanner(to url: URL) throws {
    let W = 1500, H = 500
    let ctx = makeCtx(W, H)
    drawBlueprintBg(ctx, w: CGFloat(W), h: CGFloat(H), step: 40, glowCenter: CGPoint(x: 1120, y: 180), glowR: 520)

    let frame = CGRect(x: 48, y: 40, width: CGFloat(W) - 96, height: CGFloat(H) - 80)
    ctx.setStrokeColor(C.edge.cgColor); ctx.setLineWidth(1.5); ctx.stroke(frame)

    // Left safe column aligned razor-straight at sx = 430 (clears X's bottom-left avatar overlay).
    let sx: CGFloat = 430
    drawText(ctx, "INDIE DEV  ·  OPEN SOURCE  ·  APPLE NATIVE APPS", at: CGPoint(x: sx, y: 136), font: "Menlo-Regular", size: 15, color: C.cobaltHi, tracking: 2.2)

    let markH: CGFloat = 72
    let markW = drawTightVariantD(in: ctx, origin: CGPoint(x: sx, y: 184), height: markH)
    let textX = sx + markW + 26
    let baselineY: CGFloat = 184 + markH * 0.87
    let w1 = drawText(ctx, "bitsbytes", at: CGPoint(x: textX, y: baselineY), font: "HelveticaNeue-Bold", size: 76, color: C.white, tracking: -2.4)
    drawText(ctx, "lab", at: CGPoint(x: textX + w1, y: baselineY), font: "HelveticaNeue-Medium", size: 76, color: C.muted, tracking: -1.8)

    drawText(ctx, "C++17 / Python nanobind / Rust / Swift 6 / Computational Photography", at: CGPoint(x: sx, y: 318), font: "Menlo-Regular", size: 18, color: C.muted)
    drawText(ctx, "bitsbyteslab.com", at: CGPoint(x: sx, y: 376), font: "Menlo-Bold", size: 18, color: C.white, tracking: 0.8)
    drawText(ctx, "·   github.com/twn39", at: CGPoint(x: sx + 210, y: 376), font: "Menlo-Regular", size: 17, color: C.muted)

    try savePNG(ctx, to: url)
}

// 3. Xiaohongshu (小红书) 3:4 Technical Essay Cover Template (1080x1440, balanced editorial rhythm).
func renderXHSCover(to url: URL) throws {
    let W = 1080, H = 1440
    let ctx = makeCtx(W, H)
    drawBlueprintBg(ctx, w: CGFloat(W), h: CGFloat(H), step: 48, glowCenter: CGPoint(x: 820, y: 340), glowR: 560)

    let frame = CGRect(x: 64, y: 72, width: CGFloat(W) - 128, height: CGFloat(H) - 144)
    ctx.setStrokeColor(C.edge.cgColor); ctx.setLineWidth(2); ctx.stroke(frame)
    ctx.move(to: CGPoint(x: frame.minX, y: frame.minY + 96)); ctx.addLine(to: CGPoint(x: frame.maxX, y: frame.minY + 96))
    ctx.move(to: CGPoint(x: frame.minX, y: frame.maxY - 104)); ctx.addLine(to: CGPoint(x: frame.maxX, y: frame.maxY - 104))
    ctx.strokePath()

    let tx = frame.minX + 52

    // Top brand header (tight cap-height lockup alignment)
    let topMarkW = drawTightVariantD(in: ctx, origin: CGPoint(x: tx, y: frame.minY + 32), height: 32)
    let w1 = drawText(ctx, "bitsbytes", at: CGPoint(x: tx + topMarkW + 12, y: frame.minY + 59), font: "HelveticaNeue-Bold", size: 30, color: C.white, tracking: -0.8)
    drawText(ctx, "lab", at: CGPoint(x: tx + topMarkW + 12 + w1, y: frame.minY + 59), font: "HelveticaNeue-Medium", size: 30, color: C.muted, tracking: -0.6)
    drawText(ctx, "ENGINEERING NOTE", at: CGPoint(x: frame.maxX - 246, y: frame.minY + 56), font: "Menlo-Regular", size: 15, color: C.cobaltHi, tracking: 2.0)

    // Large architectural B hero mark aligned cleanly to left editorial axis tx
    drawTightVariantD(in: ctx, origin: CGPoint(x: tx, y: 274), height: 154)

    // Main title block (balanced vertical rhythm)
    drawText(ctx, "独立开发 · 硬核工程实践", at: CGPoint(x: tx, y: 544), font: "PingFangSC-Medium", size: 34, color: C.cobaltHi, tracking: 1.0)
    drawText(ctx, "用原生技术", at: CGPoint(x: tx, y: 664), font: "PingFangSC-Semibold", size: 96, color: C.white, tracking: 1.5)
    drawText(ctx, "打磨好用的软件", at: CGPoint(x: tx, y: 786), font: "PingFangSC-Semibold", size: 96, color: C.white, tracking: 1.5)

    // Clean monospace spec tags
    let tags = ["Swift 6 / Metal", "Rust / C++17", "CoreML 端侧推理"]
    var tagX = tx
    for tag in tags {
        let f = CTFontCreateWithName("PingFangSC-Medium" as CFString, 24, nil)
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: tag, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): f]))
        let tw = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil)) + 36
        let r = CGRect(x: tagX, y: 874, width: tw, height: 52)
        let path = CGPath(roundedRect: r, cornerWidth: 10, cornerHeight: 10, transform: nil)
        ctx.setFillColor(RGBA(hex: 0x3B82F6, alpha: 0.12).cgColor); ctx.addPath(path); ctx.fillPath()
        ctx.setStrokeColor(RGBA(hex: 0x60A5FA, alpha: 0.35).cgColor); ctx.setLineWidth(1.5); ctx.addPath(path); ctx.strokePath()
        drawText(ctx, tag, at: CGPoint(x: tagX + 18, y: 909), font: "PingFangSC-Medium", size: 24, color: C.white)
        tagX += tw + 18
    }

    // Minimalist architectural spec strip (anchors lower third without clutter)
    let stripY: CGFloat = 1046
    ctx.setStrokeColor(C.edge.cgColor); ctx.setLineWidth(1.5)
    ctx.move(to: CGPoint(x: tx, y: stripY)); ctx.addLine(to: CGPoint(x: frame.maxX - 52, y: stripY)); ctx.strokePath()
    let cols: [(String, String)] = [
        ("FOCUS", "开源库 · App Store 原生应用"),
        ("STACK", "零依赖性能与架构权衡实录"),
        ("INDEX", "中英双语 · llms.txt 友好")
    ]
    let colSpan = (frame.maxX - 52 - tx) / 3.0
    for (idx, item) in cols.enumerated() {
        let cx = tx + CGFloat(idx) * colSpan
        drawText(ctx, item.0, at: CGPoint(x: cx, y: stripY + 40), font: "Menlo-Bold", size: 15, color: C.cobaltHi, tracking: 2.0)
        drawText(ctx, item.1, at: CGPoint(x: cx, y: stripY + 76), font: "PingFangSC-Regular", size: 20, color: C.muted)
    }

    // Bottom safe bar (above Xiaohongshu's bottom UI overlay)
    drawText(ctx, "bitsbyteslab.com", at: CGPoint(x: tx, y: frame.maxY - 40), font: "Menlo-Bold", size: 24, color: C.white, tracking: 0.6)
    drawText(ctx, "@twn39  ·  zh-CN / EN", at: CGPoint(x: frame.maxX - 340, y: frame.maxY - 40), font: "Menlo-Regular", size: 22, color: C.muted)

    try savePNG(ctx, to: url)
}

func main() throws {
    let out = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("assets/social", isDirectory: true)
    try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
    try renderSocialAvatar(to: out.appendingPathComponent("avatar-circle-800.png"))
    try renderXBanner(to: out.appendingPathComponent("x-banner-1500x500.png"))
    try renderXHSCover(to: out.appendingPathComponent("xiaohongshu-cover-1080x1440.png"))
    print("Generated social media kit in \(out.path)")
}

try main()
