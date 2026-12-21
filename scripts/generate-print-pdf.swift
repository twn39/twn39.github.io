#!/usr/bin/env swift

import Foundation
import CoreGraphics
import CoreText

let cmykSpace = CGColorSpace(name: CGColorSpace.genericCMYK)!

func cmyk(_ c: CGFloat, _ m: CGFloat, _ y: CGFloat, _ k: CGFloat, a: CGFloat = 1.0) -> CGColor {
    CGColor(colorSpace: cmykSpace, components: [c, m, y, k, a])!
}

enum PrintColor {
    // Controlled Rich Black: C85 M70 Y55 K80 (total ink = 290% < 300% ISO Coated v2 limit).
    static let richBlack   = cmyk(0.85, 0.70, 0.55, 0.80)
    // Screen #3B82F6 mapped to clean printable CMYK cobalt (Pantone 2728 C reference).
    static let cobaltCMYK  = cmyk(0.82, 0.48, 0.00, 0.00)
    // Pure 100% K for foil / blind deboss / laser etching single-plate production.
    static let pureK100    = cmyk(0.00, 0.00, 0.00, 1.00)
    static let slateK65    = cmyk(0.00, 0.00, 0.00, 0.65)
    static let hairlineK15 = cmyk(0.00, 0.00, 0.00, 0.15)
    static let paperWhite  = cmyk(0.00, 0.00, 0.00, 0.00)
    static let tintSurface = cmyk(0.02, 0.01, 0.00, 0.02)
}

func makePDFContext(url: URL, width: CGFloat, height: CGFloat, title: String) -> CGContext {
    var box = CGRect(x: 0, y: 0, width: width, height: height)
    let info: [CFString: Any] = [
        kCGPDFContextTitle: title,
        kCGPDFContextAuthor: "bitsbyteslab (bitsbyteslab.com)",
        kCGPDFContextCreator: "bitsbyteslab Swift CoreGraphics Vector Engine"
    ]
    let ctx = CGContext(url as CFURL, mediaBox: &box, info as CFDictionary)!
    ctx.beginPDFPage(nil)
    // Flip Y to top-left coordinate system matching SVG/Master 64x64 grid.
    ctx.translateBy(x: 0, y: height)
    ctx.scaleBy(x: 1, y: -1)
    return ctx
}

func drawVariantDVector(in ctx: CGContext, rect: CGRect, primary: CGColor, accent: CGColor) {
    ctx.saveGState()
    ctx.translateBy(x: rect.minX, y: rect.minY)
    ctx.scaleBy(x: rect.width / 64.0, y: rect.height / 64.0)

    let base = CGMutablePath()
    let x0: CGFloat = 15.8, y0: CGFloat = 11.5, stemX1: CGFloat = 25.0
    let bowlY0: CGFloat = 32.9, bowlMaxX: CGFloat = 51.0, y1: CGFloat = 51.5
    let outerR: CGFloat = 2.6, innerR: CGFloat = 1.4, elbowR: CGFloat = 2.0, bowlR: CGFloat = 9.3
    base.move(to: CGPoint(x: x0 + outerR, y: y0))
    base.addLine(to: CGPoint(x: stemX1 - innerR, y: y0))
    base.addArc(center: CGPoint(x: stemX1 - innerR, y: y0 + innerR), radius: innerR, startAngle: -.pi/2, endAngle: 0, clockwise: false)
    base.addLine(to: CGPoint(x: stemX1, y: bowlY0 - elbowR))
    base.addArc(center: CGPoint(x: stemX1 + elbowR, y: bowlY0 - elbowR), radius: elbowR, startAngle: .pi, endAngle: .pi/2, clockwise: true)
    base.addLine(to: CGPoint(x: bowlMaxX - bowlR, y: bowlY0))
    base.addArc(center: CGPoint(x: bowlMaxX - bowlR, y: bowlY0 + bowlR), radius: bowlR, startAngle: -.pi/2, endAngle: .pi/2, clockwise: false)
    base.addLine(to: CGPoint(x: x0 + outerR, y: y1))
    base.addArc(center: CGPoint(x: x0 + outerR, y: y1 - outerR), radius: outerR, startAngle: .pi/2, endAngle: .pi, clockwise: false)
    base.addLine(to: CGPoint(x: x0, y: y0 + outerR))
    base.addArc(center: CGPoint(x: x0 + outerR, y: y0 + outerR), radius: outerR, startAngle: .pi, endAngle: 1.5 * .pi, clockwise: false)
    base.closeSubpath()

    let upper = CGMutablePath()
    let ux0: CGFloat = 28.6, ux1: CGFloat = 48.4, uy0: CGFloat = 11.5, uy1: CGFloat = 29.5
    let lr: CGFloat = 1.6, rr: CGFloat = 9.0
    upper.move(to: CGPoint(x: ux0 + lr, y: uy0))
    upper.addLine(to: CGPoint(x: ux1 - rr, y: uy0))
    upper.addArc(center: CGPoint(x: ux1 - rr, y: uy0 + rr), radius: rr, startAngle: -.pi/2, endAngle: .pi/2, clockwise: false)
    upper.addLine(to: CGPoint(x: ux0 + lr, y: uy1))
    upper.addArc(center: CGPoint(x: ux0 + lr, y: uy1 - lr), radius: lr, startAngle: .pi/2, endAngle: .pi, clockwise: false)
    upper.addLine(to: CGPoint(x: ux0, y: uy0 + lr))
    upper.addArc(center: CGPoint(x: ux0 + lr, y: uy0 + lr), radius: lr, startAngle: .pi, endAngle: 1.5 * .pi, clockwise: false)
    upper.closeSubpath()

    ctx.setFillColor(primary); ctx.addPath(base);  ctx.fillPath()
    ctx.setFillColor(accent);  ctx.addPath(upper); ctx.fillPath()
    ctx.restoreGState()
}

@discardableResult
func drawPDFText(_ ctx: CGContext, _ text: String, at pt: CGPoint, font: String, size: CGFloat, color: CGColor, tracking: CGFloat = 0) -> CGFloat {
    let f = CTFontCreateWithName(font as CFString, size, nil)
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): f,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): color,
        NSAttributedString.Key(kCTKernAttributeName as String): tracking
    ]))
    let w = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
    ctx.saveGState()
    ctx.translateBy(x: pt.x, y: pt.y); ctx.scaleBy(x: 1, y: -1); ctx.textPosition = .zero
    CTLineDraw(line, ctx)
    ctx.restoreGState()
    return w
}

func measurePDFText(_ text: String, font: String, size: CGFloat, tracking: CGFloat = 0) -> CGFloat {
    let f = CTFontCreateWithName(font as CFString, size, nil)
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): f,
        NSAttributedString.Key(kCTKernAttributeName as String): tracking
    ]))
    return CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
}

func drawPDFRightText(_ ctx: CGContext, _ text: String, rightX: CGFloat, baselineY: CGFloat, font: String, size: CGFloat, color: CGColor, tracking: CGFloat = 0) {
    let w = measurePDFText(text, font: font, size: size, tracking: tracking)
    drawPDFText(ctx, text, at: CGPoint(x: rightX - w, y: baselineY), font: font, size: size, color: color, tracking: tracking)
}

func drawPDFCenteredText(_ ctx: CGContext, _ text: String, centerX: CGFloat, baselineY: CGFloat, font: String, size: CGFloat, color: CGColor, tracking: CGFloat = 0) {
    let w = measurePDFText(text, font: font, size: size, tracking: tracking)
    drawPDFText(ctx, text, at: CGPoint(x: centerX - w / 2.0, y: baselineY), font: font, size: size, color: color, tracking: tracking)
}

func generateStandaloneVectorPDF(url: URL, title: String, primary: CGColor, accent: CGColor) {
    let ctx = makePDFContext(url: url, width: 256, height: 256, title: title)
    drawVariantDVector(in: ctx, rect: CGRect(x: 0, y: 0, width: 256, height: 256), primary: primary, accent: accent)
    ctx.endPDFPage()
    ctx.closePDF()
}

func generateA4SpecSheet(url: URL) {
    let W: CGFloat = 595.28, H: CGFloat = 841.89
    let ctx = makePDFContext(url: url, width: W, height: H, title: "bitsbyteslab Print & Packaging Vector Specification")

    let m: CGFloat = 44
    let frame = CGRect(x: m, y: m, width: W - m * 2, height: H - m * 2)
    ctx.setFillColor(PrintColor.paperWhite); ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))
    ctx.setStrokeColor(PrintColor.hairlineK15); ctx.setLineWidth(0.75); ctx.stroke(frame)

    // Header bar (right-aligned precisely inside frame with 20pt inner margin)
    drawVariantDVector(in: ctx, rect: CGRect(x: m + 18, y: m + 16, width: 28, height: 28), primary: PrintColor.richBlack, accent: PrintColor.cobaltCMYK)
    let w1 = drawPDFText(ctx, "bitsbytes", at: CGPoint(x: m + 50, y: m + 36), font: "HelveticaNeue-Bold", size: 16, color: PrintColor.richBlack, tracking: -0.4)
    drawPDFText(ctx, "lab", at: CGPoint(x: m + 50 + w1, y: m + 36), font: "HelveticaNeue-Medium", size: 16, color: PrintColor.slateK65, tracking: -0.3)
    drawPDFRightText(ctx, "PRINT & PACKAGING VECTOR SPEC  ·  ISO COATED V2", rightX: frame.maxX - 20, baselineY: m + 34, font: "Menlo-Regular", size: 7.5, color: PrintColor.slateK65, tracking: 0.6)

    let yTop = m + 58
    ctx.move(to: CGPoint(x: frame.minX, y: yTop)); ctx.addLine(to: CGPoint(x: frame.maxX, y: yTop)); ctx.strokePath()

    // Section 1: CMYK vs 100% K Single-Plate Artwork
    drawPDFText(ctx, "01 / MASTER VECTOR ARTWORK (CMYK 2-COLOR & 100% K SINGLE-PLATE)", at: CGPoint(x: m + 20, y: yTop + 26), font: "Menlo-Bold", size: 8.5, color: PrintColor.slateK65, tracking: 1.0)

    let cardW = (frame.width - 60) / 2.0
    let c1 = CGRect(x: m + 20, y: yTop + 38, width: cardW, height: 162)
    let c2 = CGRect(x: c1.maxX + 20, y: yTop + 38, width: cardW, height: 162)

    ctx.setFillColor(PrintColor.tintSurface); ctx.fill(c1); ctx.stroke(c1)
    drawVariantDVector(in: ctx, rect: CGRect(x: c1.midX - 56, y: c1.midY - 64, width: 112, height: 112), primary: PrintColor.richBlack, accent: PrintColor.cobaltCMYK)
    drawPDFCenteredText(ctx, "CMYK PROCESS  ·  C82 M48 Y0 K0 + RICH BLACK (290%)", centerX: c1.midX, baselineY: c1.maxY - 12, font: "Menlo-Regular", size: 6.4, color: PrintColor.slateK65)

    ctx.setFillColor(PrintColor.paperWhite); ctx.fill(c2); ctx.stroke(c2)
    drawVariantDVector(in: ctx, rect: CGRect(x: c2.midX - 56, y: c2.midY - 64, width: 112, height: 112), primary: PrintColor.pureK100, accent: PrintColor.pureK100)
    drawPDFCenteredText(ctx, "100% K SINGLE-PLATE  ·  FOIL / BLIND DEBOSS / LASER", centerX: c2.midX, baselineY: c2.maxY - 12, font: "Menlo-Regular", size: 6.4, color: PrintColor.slateK65)

    // Section 2: Cross-Medium Color Swatch Spec
    let ySec2 = c1.maxY + 26
    drawPDFText(ctx, "02 / CROSS-MEDIUM COLOR SPECIFICATION (sRGB · PANTONE · CMYK)", at: CGPoint(x: m + 20, y: ySec2), font: "Menlo-Bold", size: 8.5, color: PrintColor.slateK65, tracking: 1.0)

    let swatches: [(String, CGColor, String, String)] = [
        ("BLUEPRINT COBALT", PrintColor.cobaltCMYK, "HEX #3B82F6 / #2563EB", "PMS 2728 C · C82 M48 Y0 K0 (130%)"),
        ("OBSIDIAN RICH BLACK", PrintColor.richBlack, "HEX #090D16 / #0F172A", "PMS Black 6 C · C85 M70 Y55 K80 (290%)"),
        ("SINGLE-PLATE MONO K", PrintColor.pureK100, "HEX #000000 (Print)", "C0 M0 Y0 K100 (Overprint Foil / Deboss)"),
        ("ARCHITECTURAL SLATE", PrintColor.slateK65, "HEX #64748B / #94A3B8", "PMS Cool Gray 9 C · C0 M0 Y0 K65")
    ]
    let swW = (frame.width - 60) / 2.0
    for (idx, sw) in swatches.enumerated() {
        let col = CGFloat(idx % 2), row = CGFloat(idx / 2)
        let box = CGRect(x: m + 20 + col * (swW + 20), y: ySec2 + 14 + row * 66, width: swW, height: 54)
        ctx.setFillColor(PrintColor.paperWhite); ctx.fill(box); ctx.stroke(box)
        ctx.setFillColor(sw.1); ctx.fill(CGRect(x: box.minX + 9, y: box.minY + 9, width: 34, height: 36))
        drawPDFText(ctx, sw.0, at: CGPoint(x: box.minX + 51, y: box.minY + 21), font: "Menlo-Bold", size: 7.5, color: PrintColor.pureK100)
        drawPDFText(ctx, sw.2, at: CGPoint(x: box.minX + 51, y: box.minY + 34), font: "Menlo-Regular", size: 6.5, color: PrintColor.slateK65)
        drawPDFText(ctx, sw.3, at: CGPoint(x: box.minX + 51, y: box.minY + 45), font: "Menlo-Regular", size: 6.3, color: PrintColor.slateK65)
    }

    // Section 3: Physical Production & Packaging Tolerances
    let ySec3 = ySec2 + 162
    drawPDFText(ctx, "03 / PHYSICAL PRODUCTION, PACKAGING & DIE-CUT TOLERANCES", at: CGPoint(x: m + 20, y: ySec3), font: "Menlo-Bold", size: 8.5, color: PrintColor.slateK65, tracking: 1.0)

    let specs = [
        "• Minimum Physical Mark Height: 8.0 mm (at 8 mm, L-channel negative gap = 0.43 mm > 0.4 mm foil/deboss threshold).",
        "• Clearspace Rule (1x): Reserve 1x stem width around all 4 sides of the mark; never crop inside 1x boundary.",
        "• Ink Limit & Profile: ISO Coated v2 300% (ECI); total CMYK coverage capped at <= 290% to prevent set-off.",
        "• Specialty Finishes: Place 100% K vector on named spot separation (Foil_Silver / Blind_Deboss / CutContour)",
        "  with Overprint enabled to eliminate registration white halos on dark matte substrates.",
        "• Bleed & Safe Trim: Minimum 3.0 mm bleed for packaging/cards; keep all typography >= 2.0 mm inside trim line."
    ]
    var sy = ySec3 + 20
    // Small text strictly uses 100% K (single-plate black) to prevent 4-color press misregistration.
    for line in specs {
        drawPDFText(ctx, line, at: CGPoint(x: m + 20, y: sy), font: "HelveticaNeue", size: 8.5, color: PrintColor.pureK100)
        sy += 15.0
    }

    // Physical actual-size scale proof (baseline-aligned for Swiss specimen precision).
    let yScale = sy + 14
    drawPDFText(ctx, "04 / ACTUAL PHYSICAL SCALE PROOF (1:1 AT 100% PRINT · BASELINE ALIGNED)", at: CGPoint(x: m + 20, y: yScale), font: "Menlo-Bold", size: 8.5, color: PrintColor.slateK65, tracking: 1.0)
    var px = m + 24
    let mmToPt: CGFloat = 2.83465
    let baselineY = yScale + 14 + 24.0 * mmToPt
    for mm in [24.0, 16.0, 12.0, 8.0] {
        let markH = CGFloat(mm) * mmToPt
        let tile = markH * (64.0 / 40.0)
        let tileY = baselineY - tile * (51.5 / 64.0)
        drawVariantDVector(in: ctx, rect: CGRect(x: px, y: tileY, width: tile, height: tile), primary: PrintColor.pureK100, accent: PrintColor.cobaltCMYK)
        let markCenterX = px + tile * (33.4 / 64.0)
        drawPDFCenteredText(ctx, "\(Int(mm)) mm", centerX: markCenterX, baselineY: baselineY + 14, font: "Menlo-Regular", size: 7.5, color: PrintColor.pureK100)
        px += tile + 30
    }

    // Footer (right-aligned precisely inside frame with 20pt inner margin)
    let yFoot = frame.maxY - 24
    ctx.move(to: CGPoint(x: frame.minX, y: yFoot - 12)); ctx.addLine(to: CGPoint(x: frame.maxX, y: yFoot - 12)); ctx.strokePath()
    drawPDFText(ctx, "https://bitsbyteslab.com", at: CGPoint(x: m + 20, y: yFoot + 5), font: "Menlo-Bold", size: 8.5, color: PrintColor.pureK100)
    drawPDFRightText(ctx, "VARIANT D (UNIFIED b + ACTIVE BIT)  ·  100% K TYPE + CMYK VECTOR", rightX: frame.maxX - 20, baselineY: yFoot + 5, font: "Menlo-Regular", size: 7.3, color: PrintColor.slateK65)

    ctx.endPDFPage()
    ctx.closePDF()
}

func main() throws {
    let out = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("assets/print", isDirectory: true)
    try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)

    generateStandaloneVectorPDF(
        url: out.appendingPathComponent("bitsbyteslab-logo-cmyk-vector.pdf"),
        title: "bitsbyteslab Logo Vector (CMYK)",
        primary: PrintColor.richBlack,
        accent: PrintColor.cobaltCMYK
    )
    generateStandaloneVectorPDF(
        url: out.appendingPathComponent("bitsbyteslab-logo-mono-100k-vector.pdf"),
        title: "bitsbyteslab Logo Vector (100% K Single-Plate)",
        primary: PrintColor.pureK100,
        accent: PrintColor.pureK100
    )
    generateA4SpecSheet(url: out.appendingPathComponent("bitsbyteslab-brand-print-spec.pdf"))
    print("Generated vector CMYK print PDFs in \(out.path)")
}

try main()
