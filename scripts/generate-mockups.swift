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
    static let gallery   = RGBA(hex: 0xF1F5F9)
    static let surface   = RGBA(hex: 0xFFFFFF)
    static let edge      = RGBA(hex: 0xCBD5E1)
    static let text      = RGBA(hex: 0x0F172A)
    static let muted     = RGBA(hex: 0x64748B)
    static let darkBg    = RGBA(hex: 0x000000)
    static let xBorder   = RGBA(hex: 0x2F3336)
    static let xMuted    = RGBA(hex: 0x71767B)
    static let xhsBg     = RGBA(hex: 0xF7F8FA)
    static let white     = RGBA(hex: 0xF8FAFC)
    static let cobalt    = RGBA(hex: 0x3B82F6)
}

func makeCtx(_ w: Int, _ h: Int) -> CGContext {
    let cs = CGColorSpace(name: CGColorSpace.sRGB)!
    let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.setAllowsAntialiasing(true); ctx.setShouldAntialias(true); ctx.interpolationQuality = .high
    ctx.translateBy(x: 0, y: CGFloat(h)); ctx.scaleBy(x: 1, y: -1)
    return ctx
}

func loadPNG(_ url: URL) -> CGImage {
    let src = CGImageSourceCreateWithURL(url as CFURL, nil)!
    return CGImageSourceCreateImageAtIndex(src, 0, nil)!
}

func drawFlippedImage(_ ctx: CGContext, _ img: CGImage, in rect: CGRect) {
    ctx.saveGState()
    ctx.translateBy(x: rect.minX, y: rect.maxY)
    ctx.scaleBy(x: 1, y: -1)
    ctx.draw(img, in: CGRect(x: 0, y: 0, width: rect.width, height: rect.height))
    ctx.restoreGState()
}

func drawPDFPage(_ ctx: CGContext, url: URL, in rect: CGRect) {
    guard let doc = CGPDFDocument(url as CFURL), let page = doc.page(at: 1) else { return }
    let media = page.getBoxRect(.mediaBox)
    ctx.saveGState()
    ctx.translateBy(x: rect.minX, y: rect.maxY)
    ctx.scaleBy(x: rect.width / media.width, y: -rect.height / media.height)
    ctx.drawPDFPage(page)
    ctx.restoreGState()
}

func variantDPaths() -> (CGPath, CGPath) {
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
    return (p, u)
}

func drawText(_ ctx: CGContext, _ text: String, at pt: CGPoint, font: String, size: CGFloat, color: RGBA, tracking: CGFloat = 0) {
    let f = CTFontCreateWithName(font as CFString, size, nil)
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): f,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): color.cgColor,
        NSAttributedString.Key(kCTKernAttributeName as String): tracking
    ]))
    ctx.saveGState()
    ctx.translateBy(x: pt.x, y: pt.y); ctx.scaleBy(x: 1, y: -1); ctx.textPosition = .zero
    CTLineDraw(line, ctx)
    ctx.restoreGState()
}

func drawCenteredText(_ ctx: CGContext, _ text: String, centerX: CGFloat, baselineY: CGFloat, font: String, size: CGFloat, color: RGBA, tracking: CGFloat = 0) {
    let f = CTFontCreateWithName(font as CFString, size, nil)
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): f,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): color.cgColor,
        NSAttributedString.Key(kCTKernAttributeName as String): tracking
    ]))
    let w = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
    ctx.saveGState()
    ctx.translateBy(x: centerX - w / 2.0, y: baselineY); ctx.scaleBy(x: 1, y: -1); ctx.textPosition = .zero
    CTLineDraw(line, ctx)
    ctx.restoreGState()
}

func drawCardShadow(_ ctx: CGContext, rect: CGRect, radius: CGFloat, blur: CGFloat, alpha: CGFloat) {
    ctx.saveGState()
    let path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
    ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: blur, color: RGBA(hex: 0x0F172A, alpha: alpha).cgColor)
    ctx.setFillColor(C.surface.cgColor); ctx.addPath(path); ctx.fillPath()
    ctx.restoreGState()
}

func drawCircleAvatar(_ ctx: CGContext, img: CGImage, rect: CGRect, borderColor: RGBA? = nil, borderW: CGFloat = 0) {
    ctx.saveGState()
    let circle = CGPath(ellipseIn: rect, transform: nil)
    ctx.addPath(circle); ctx.clip()
    drawFlippedImage(ctx, img, in: rect)
    ctx.restoreGState()
    if let bc = borderColor, borderW > 0 {
        ctx.saveGState()
        ctx.addPath(circle); ctx.setStrokeColor(bc.cgColor); ctx.setLineWidth(borderW); ctx.strokePath()
        ctx.restoreGState()
    }
}

func savePNG(_ ctx: CGContext, to url: URL) throws {
    let img = ctx.makeImage()!
    let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, img, nil)
    CGImageDestinationFinalize(dest)
}

func main() throws {
    let cwd = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    let avatarImg = loadPNG(cwd.appendingPathComponent("assets/social/avatar-circle-800.png"))
    let xBannerImg = loadPNG(cwd.appendingPathComponent("assets/social/x-banner-1500x500.png"))
    let xhsCoverImg = loadPNG(cwd.appendingPathComponent("assets/social/xiaohongshu-cover-1080x1440.png"))
    let pdfSpecURL = cwd.appendingPathComponent("assets/print/bitsbyteslab-brand-print-spec.pdf")

    let W = 2400, H = 1560
    let ctx = makeCtx(W, H)
    ctx.setFillColor(C.gallery.cgColor); ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))

    let m: CGFloat = 56, headerH: CGFloat = 82
    drawText(ctx, "BITSBYTESLAB  ·  MULTI-MEDIUM BRAND APPLICATION MOCKUPS", at: CGPoint(x: m, y: m + 30), font: "Menlo-Bold", size: 18, color: C.text, tracking: 1.8)
    drawText(ctx, "VARIANT D (UNIFIED b + ACTIVE BIT)  /  X (TWITTER)  ·  XIAOHONGSHU  ·  VECTOR CMYK PDF  ·  PACKAGING & BLIND DEBOSS", at: CGPoint(x: m, y: m + 56), font: "Menlo-Regular", size: 12.5, color: C.muted, tracking: 1.0)

    let grid = CGRect(x: m, y: m + headerH, width: CGFloat(W) - m * 2, height: CGFloat(H) - m * 2 - headerH)
    let colW = grid.width / 2.0, rowH = grid.height / 2.0

    // --- PANEL 01: X (Twitter) Profile + 40px Feed Mockup ---
    let p1 = CGRect(x: grid.minX, y: grid.minY, width: colW, height: rowH)
    ctx.setFillColor(RGBA(hex: 0x0B0F17).cgColor); ctx.fill(p1)
    drawText(ctx, "01 / X (TWITTER) PROFILE & 40PX FEED", at: CGPoint(x: p1.minX + 32, y: p1.minY + 38), font: "Menlo-Bold", size: 12.5, color: RGBA(hex: 0x94A3B8), tracking: 1.5)

    let xCard = CGRect(x: p1.midX - 460, y: p1.minY + 68, width: 920, height: 556)
    drawCardShadow(ctx, rect: xCard, radius: 18, blur: 40, alpha: 0.65)
    ctx.saveGState()
    let xClip = CGPath(roundedRect: xCard, cornerWidth: 18, cornerHeight: 18, transform: nil)
    ctx.addPath(xClip); ctx.clip()
    ctx.setFillColor(C.darkBg.cgColor); ctx.fill(xCard)

    // Real 1500x500 banner (height = 920/3 = 306.7)
    let bRect = CGRect(x: xCard.minX, y: xCard.minY, width: xCard.width, height: 306)
    drawFlippedImage(ctx, xBannerImg, in: bRect)

    // Overlapping circular avatar in exact bottom-left X position (proving zero banner text occlusion)
    let xAv = CGRect(x: xCard.minX + 28, y: bRect.maxY - 68, width: 136, height: 136)
    drawCircleAvatar(ctx, img: avatarImg, rect: xAv, borderColor: C.darkBg, borderW: 5)

    // Follow pill
    let fPill = CGRect(x: xCard.maxX - 134, y: bRect.maxY + 18, width: 106, height: 38)
    ctx.setFillColor(C.white.cgColor); ctx.addPath(CGPath(roundedRect: fPill, cornerWidth: 19, cornerHeight: 19, transform: nil)); ctx.fillPath()
    drawText(ctx, "Follow", at: CGPoint(x: fPill.minX + 26, y: fPill.minY + 25), font: "HelveticaNeue-Bold", size: 16, color: C.darkBg)

    // Profile text
    drawText(ctx, "bitsbyteslab", at: CGPoint(x: xCard.minX + 28, y: bRect.maxY + 100), font: "HelveticaNeue-Bold", size: 24, color: C.white)
    drawText(ctx, "@twn39  ·  bitsbyteslab.com", at: CGPoint(x: xCard.minX + 28, y: bRect.maxY + 126), font: "HelveticaNeue", size: 15, color: C.xMuted)
    drawText(ctx, "Indie developer crafting C++/Rust libraries & native Swift/Metal Apple apps.", at: CGPoint(x: xCard.minX + 28, y: bRect.maxY + 158), font: "HelveticaNeue", size: 16, color: C.white)

    // Tweet row with 40px circular avatar
    ctx.setStrokeColor(C.xBorder.cgColor); ctx.setLineWidth(1)
    ctx.move(to: CGPoint(x: xCard.minX, y: bRect.maxY + 180)); ctx.addLine(to: CGPoint(x: xCard.maxX, y: bRect.maxY + 180)); ctx.strokePath()
    drawCircleAvatar(ctx, img: avatarImg, rect: CGRect(x: xCard.minX + 28, y: bRect.maxY + 196, width: 40, height: 40))
    drawText(ctx, "bitsbyteslab", at: CGPoint(x: xCard.minX + 80, y: bRect.maxY + 214), font: "HelveticaNeue-Bold", size: 15, color: C.white)
    drawText(ctx, "@twn39 · 2h", at: CGPoint(x: xCard.minX + 182, y: bRect.maxY + 214), font: "HelveticaNeue", size: 14, color: C.xMuted)
    drawText(ctx, "Shipped our new architectural 'B' monogram in native Swift CoreGraphics.", at: CGPoint(x: xCard.minX + 80, y: bRect.maxY + 236), font: "HelveticaNeue", size: 15, color: RGBA(hex: 0xE2E8F0))
    ctx.restoreGState()
    ctx.setStrokeColor(C.xBorder.cgColor); ctx.setLineWidth(1.5); ctx.addPath(xClip); ctx.strokePath()

    // --- PANEL 02: Xiaohongshu (小红书) Mobile Feed Mockup ---
    let p2 = CGRect(x: grid.minX + colW, y: grid.minY, width: colW, height: rowH)
    ctx.setFillColor(C.xhsBg.cgColor); ctx.fill(p2)
    drawText(ctx, "02 / XIAOHONGSHU (小红书) 3:4 FEED & AVATAR", at: CGPoint(x: p2.minX + 32, y: p2.minY + 38), font: "Menlo-Bold", size: 12.5, color: C.muted, tracking: 1.5)

    // Left: Featured 3:4 Engineering Note Card
    let noteCard = CGRect(x: p2.minX + 150, y: p2.minY + 72, width: 390, height: 590)
    drawCardShadow(ctx, rect: noteCard, radius: 16, blur: 32, alpha: 0.14)
    ctx.saveGState()
    let nClip = CGPath(roundedRect: noteCard, cornerWidth: 16, cornerHeight: 16, transform: nil)
    ctx.addPath(nClip); ctx.clip()
    ctx.setFillColor(C.surface.cgColor); ctx.fill(noteCard)
    drawFlippedImage(ctx, xhsCoverImg, in: CGRect(x: noteCard.minX, y: noteCard.minY, width: 390, height: 520))
    drawText(ctx, "独立开发者的技术蓝图：原生 Swift 架构", at: CGPoint(x: noteCard.minX + 16, y: noteCard.minY + 548), font: "PingFangSC-Semibold", size: 16, color: C.text)
    drawCircleAvatar(ctx, img: avatarImg, rect: CGRect(x: noteCard.minX + 16, y: noteCard.minY + 558, width: 22, height: 22))
    drawText(ctx, "bitsbyteslab", at: CGPoint(x: noteCard.minX + 46, y: noteCard.minY + 575), font: "HelveticaNeue-Medium", size: 13, color: C.muted)
    drawText(ctx, "♡ 1.2k", at: CGPoint(x: noteCard.maxX - 66, y: noteCard.minY + 575), font: "HelveticaNeue", size: 13, color: C.muted)
    ctx.restoreGState()

    // Right: Neutral warm-gray neighbor feed cards (showing contrast pop) + profile badge
    let profCard = CGRect(x: noteCard.maxX + 44, y: p2.minY + 72, width: 410, height: 196)
    drawCardShadow(ctx, rect: profCard, radius: 16, blur: 24, alpha: 0.10)
    ctx.setFillColor(C.surface.cgColor); ctx.addPath(CGPath(roundedRect: profCard, cornerWidth: 16, cornerHeight: 16, transform: nil)); ctx.fillPath()
    drawCircleAvatar(ctx, img: avatarImg, rect: CGRect(x: profCard.minX + 26, y: profCard.minY + 28, width: 88, height: 88))
    drawText(ctx, "bitsbyteslab", at: CGPoint(x: profCard.minX + 132, y: profCard.minY + 62), font: "HelveticaNeue-Bold", size: 22, color: C.text)
    drawText(ctx, "小红书号：bitsbyteslab", at: CGPoint(x: profCard.minX + 132, y: profCard.minY + 88), font: "PingFangSC-Regular", size: 13, color: C.muted)
    drawText(ctx, "独立开发 · 开源底层库 · Apple 原生应用", at: CGPoint(x: profCard.minX + 26, y: profCard.minY + 146), font: "PingFangSC-Regular", size: 14, color: C.text)
    drawText(ctx, "bitsbyteslab.com", at: CGPoint(x: profCard.minX + 26, y: profCard.minY + 172), font: "Menlo-Bold", size: 13, color: C.cobalt)

    // Neighbor card mock (showing deep dark blueprint card popping against light feed)
    let sibCard = CGRect(x: noteCard.maxX + 44, y: profCard.maxY + 28, width: 410, height: 366)
    ctx.setFillColor(RGBA(hex: 0xEAECEF).cgColor); ctx.addPath(CGPath(roundedRect: sibCard, cornerWidth: 16, cornerHeight: 16, transform: nil)); ctx.fillPath()
    drawText(ctx, "HIGH CONTRAST IN LIGHT FEED", at: CGPoint(x: sibCard.minX + 28, y: sibCard.minY + 46), font: "Menlo-Bold", size: 12, color: C.muted, tracking: 1.2)
    drawText(ctx, "深空蓝图卡片在小红书浅色双列瀑布流中", at: CGPoint(x: sibCard.minX + 28, y: sibCard.minY + 90), font: "PingFangSC-Medium", size: 18, color: C.text)
    drawText(ctx, "具有极强视觉停驻力；头像 77% 圆内安全", at: CGPoint(x: sibCard.minX + 28, y: sibCard.minY + 122), font: "PingFangSC-Medium", size: 18, color: C.text)
    drawText(ctx, "留白确保 22px 卡片角标依然锐利可辨。", at: CGPoint(x: sibCard.minX + 28, y: sibCard.minY + 154), font: "PingFangSC-Medium", size: 18, color: C.text)
    let c64 = CGRect(x: sibCard.minX + 28, y: sibCard.minY + 206, width: 64, height: 64)
    let c44 = CGRect(x: sibCard.minX + 118, y: sibCard.minY + 226, width: 44, height: 44)
    let c26 = CGRect(x: sibCard.minX + 188, y: sibCard.minY + 244, width: 26, height: 26)
    drawCircleAvatar(ctx, img: avatarImg, rect: c64)
    drawCircleAvatar(ctx, img: avatarImg, rect: c44)
    drawCircleAvatar(ctx, img: avatarImg, rect: c26)
    drawCenteredText(ctx, "64px", centerX: c64.midX, baselineY: sibCard.minY + 298, font: "Menlo-Regular", size: 12, color: C.muted)
    drawCenteredText(ctx, "44px", centerX: c44.midX, baselineY: sibCard.minY + 298, font: "Menlo-Regular", size: 12, color: C.muted)
    drawCenteredText(ctx, "26px", centerX: c26.midX, baselineY: sibCard.minY + 298, font: "Menlo-Regular", size: 12, color: C.muted)

    // --- PANEL 03: Real Vector A4 PDF Document Preview ---
    let p3 = CGRect(x: grid.minX, y: grid.minY + rowH, width: colW, height: rowH)
    ctx.setFillColor(RGBA(hex: 0xE2E8F0).cgColor); ctx.fill(p3)
    drawText(ctx, "03 / VECTOR CMYK PDF SPECIFICATION (LIVE RENDER)", at: CGPoint(x: p3.minX + 32, y: p3.minY + 38), font: "Menlo-Bold", size: 12.5, color: C.muted, tracking: 1.5)

    let pdfH: CGFloat = 584
    let pdfW = pdfH * (595.28 / 841.89)
    let pdfRect = CGRect(x: p3.minX + 120, y: p3.minY + 72, width: pdfW, height: pdfH)
    drawCardShadow(ctx, rect: pdfRect, radius: 4, blur: 36, alpha: 0.22)
    drawPDFPage(ctx, url: pdfSpecURL, in: pdfRect)

    // Callout specs on right of PDF sheet
    let cx = pdfRect.maxX + 48
    drawText(ctx, "DELIVERED PRINT FILES", at: CGPoint(x: cx, y: p3.minY + 116), font: "Menlo-Bold", size: 13, color: C.cobalt, tracking: 1.4)
    let pdfNotes = [
        "bitsbyteslab-brand-print-spec.pdf",
        "bitsbyteslab-logo-cmyk-vector.pdf",
        "bitsbyteslab-logo-mono-100k-vector.pdf",
        "",
        "• Native CGColorSpace.genericCMYK",
        "• Cobalt PMS 2728 C / C82 M48 Y0 K0",
        "• Rich Black 290% (< 300% ISO limit)",
        "• 100% K Single-Plate Foil & Deboss",
        "• 1:1 Scale Proof (24 / 16 / 12 / 8 mm)"
    ]
    var ny = p3.minY + 154
    for (i, line) in pdfNotes.enumerated() {
        drawText(ctx, line, at: CGPoint(x: cx, y: ny), font: i < 3 ? "Menlo-Bold" : "HelveticaNeue", size: i < 3 ? 14 : 15.5, color: i < 3 ? C.text : C.muted)
        ny += i < 3 ? 28 : 30
    }

    // --- PANEL 04: Physical Packaging Box (Silver Foil) + Cotton Card (Blind Deboss) ---
    let p4 = CGRect(x: grid.minX + colW, y: grid.minY + rowH, width: colW, height: rowH)
    ctx.setFillColor(RGBA(hex: 0xDDE3EC).cgColor); ctx.fill(p4)
    drawText(ctx, "04 / PACKAGING (MATTE FOIL) & COTTON CARD (BLIND DEBOSS)", at: CGPoint(x: p4.minX + 32, y: p4.minY + 38), font: "Menlo-Bold", size: 12.5, color: C.muted, tracking: 1.5)

    let (baseP, upperP) = variantDPaths()
    let cs = CGColorSpace(name: CGColorSpace.sRGB)!

    // Matte obsidian hardware packaging box with single-pass matte silver foil Variant D
    let boxRect = CGRect(x: p4.minX + 74, y: p4.minY + 96, width: 470, height: 520)
    drawCardShadow(ctx, rect: boxRect, radius: 14, blur: 48, alpha: 0.40)
    ctx.saveGState()
    let boxClip = CGPath(roundedRect: boxRect, cornerWidth: 14, cornerHeight: 14, transform: nil)
    ctx.addPath(boxClip); ctx.clip()
    let boxGrad = CGGradient(colorsSpace: cs, colors: [RGBA(hex: 0x1A202C).cgColor, RGBA(hex: 0x0B0F17).cgColor] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(boxGrad, start: CGPoint(x: boxRect.minX, y: boxRect.minY), end: CGPoint(x: boxRect.maxX, y: boxRect.maxY), options: [])

    // Subtle box lid seam line
    ctx.setStrokeColor(RGBA(hex: 0xFFFFFF, alpha: 0.08).cgColor); ctx.setLineWidth(1.5)
    ctx.move(to: CGPoint(x: boxRect.minX, y: boxRect.minY + 86)); ctx.addLine(to: CGPoint(x: boxRect.maxX, y: boxRect.minY + 86)); ctx.strokePath()

    // Single-pass metallic silver foil Variant D with crisp specular bevel rim
    ctx.saveGState()
    ctx.translateBy(x: boxRect.midX - 108, y: boxRect.midY - 122)
    ctx.scaleBy(x: 216.0 / 64.0, y: 216.0 / 64.0)
    ctx.saveGState()
    ctx.addPath(baseP); ctx.addPath(upperP); ctx.clip()
    let foil = CGGradient(colorsSpace: cs, colors: [RGBA(hex: 0xF1F5F9).cgColor, RGBA(hex: 0x94A3B8).cgColor, RGBA(hex: 0xE2E8F0).cgColor] as CFArray, locations: [0, 0.52, 1])!
    ctx.drawLinearGradient(foil, start: CGPoint(x: 10, y: 10), end: CGPoint(x: 56, y: 56), options: [])
    ctx.restoreGState()
    ctx.setStrokeColor(RGBA(hex: 0xFFFFFF, alpha: 0.35).cgColor); ctx.setLineWidth(0.35)
    ctx.addPath(baseP); ctx.addPath(upperP); ctx.strokePath()
    ctx.restoreGState()

    drawCenteredText(ctx, "bitsbyteslab", centerX: boxRect.midX, baselineY: boxRect.maxY - 52, font: "HelveticaNeue-Medium", size: 22, color: RGBA(hex: 0xCBD5E1, alpha: 0.85), tracking: 0.5)
    drawText(ctx, "SINGLE-PASS MATTE SILVER FOIL", at: CGPoint(x: boxRect.minX + 24, y: boxRect.minY + 52), font: "Menlo-Regular", size: 11, color: RGBA(hex: 0x94A3B8, alpha: 0.65), tracking: 1.4)
    ctx.restoreGState()

    // Luxury 600gsm cotton business card with tactile Blind Deboss
    let cardRect = CGRect(x: boxRect.maxX + 44, y: p4.minY + 132, width: 470, height: 280)
    drawCardShadow(ctx, rect: cardRect, radius: 10, blur: 34, alpha: 0.18)
    ctx.saveGState()
    let cClip = CGPath(roundedRect: cardRect, cornerWidth: 10, cornerHeight: 10, transform: nil)
    ctx.addPath(cClip); ctx.clip()
    let cotton = CGGradient(colorsSpace: cs, colors: [RGBA(hex: 0xFAF9F6).cgColor, RGBA(hex: 0xF1EFEA).cgColor] as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(cotton, start: CGPoint(x: cardRect.minX, y: cardRect.minY), end: CGPoint(x: cardRect.maxX, y: cardRect.maxY), options: [])

    let dScale: CGFloat = 138.0 / 64.0
    let dx = cardRect.minX + 44, dy = cardRect.midY - 69
    for (ox, oy, col) in [
        (1.8, 2.0, RGBA(hex: 0xFFFFFF, alpha: 0.95)),
        (-1.6, -1.8, RGBA(hex: 0x8C857B, alpha: 0.58)),
        (0.0, 0.0, RGBA(hex: 0xE7E3DA, alpha: 1.0))
    ] as [(CGFloat, CGFloat, RGBA)] {
        ctx.saveGState()
        ctx.translateBy(x: dx + ox, y: dy + oy); ctx.scaleBy(x: dScale, y: dScale)
        ctx.setFillColor(col.cgColor); ctx.addPath(baseP); ctx.addPath(upperP); ctx.fillPath()
        ctx.restoreGState()
    }
    drawText(ctx, "TANG WEINAN", at: CGPoint(x: cardRect.minX + 206, y: cardRect.minY + 114), font: "Menlo-Bold", size: 15, color: C.text, tracking: 1.8)
    drawText(ctx, "Independent Engineer", at: CGPoint(x: cardRect.minX + 206, y: cardRect.minY + 140), font: "HelveticaNeue", size: 14, color: C.muted)
    drawText(ctx, "bitsbyteslab.com", at: CGPoint(x: cardRect.minX + 206, y: cardRect.minY + 188), font: "Menlo-Bold", size: 13.5, color: C.cobalt)
    drawText(ctx, "600GSM COTTON · BLIND DEBOSS", at: CGPoint(x: cardRect.minX + 24, y: cardRect.maxY - 20), font: "Menlo-Regular", size: 10, color: C.muted, tracking: 1.2)
    ctx.restoreGState()

    // Die-cut vinyl sticker preview beneath cotton card
    let stBox = CGRect(x: boxRect.maxX + 44, y: cardRect.maxY + 34, width: 470, height: 170)
    ctx.setFillColor(RGBA(hex: 0xECEFF4).cgColor); ctx.addPath(CGPath(roundedRect: stBox, cornerWidth: 10, cornerHeight: 10, transform: nil)); ctx.fillPath()
    drawText(ctx, "DIE-CUT LAPTOP STICKER (3MM BLEED)", at: CGPoint(x: stBox.minX + 22, y: stBox.minY + 30), font: "Menlo-Bold", size: 11, color: C.muted, tracking: 1.2)
    let stIcon = CGRect(x: stBox.minX + 32, y: stBox.minY + 48, width: 102, height: 102)
    drawCircleAvatar(ctx, img: avatarImg, rect: stIcon, borderColor: C.surface, borderW: 6)
    drawText(ctx, "• Single-plate 100% K avoids misregistration", at: CGPoint(x: stBox.minX + 154, y: stBox.minY + 84), font: "HelveticaNeue", size: 12.5, color: C.text)
    drawText(ctx, "• L-channel >= 0.43mm at 8mm physical scale", at: CGPoint(x: stBox.minX + 154, y: stBox.minY + 110), font: "HelveticaNeue", size: 12.5, color: C.text)
    drawText(ctx, "• CutContour spot line with Overprint enabled", at: CGPoint(x: stBox.minX + 154, y: stBox.minY + 136), font: "HelveticaNeue", size: 12.5, color: C.text)

    // Frame dividers
    ctx.setStrokeColor(C.edge.cgColor); ctx.setLineWidth(2); ctx.stroke(grid)
    ctx.move(to: CGPoint(x: grid.midX, y: grid.minY)); ctx.addLine(to: CGPoint(x: grid.midX, y: grid.maxY))
    ctx.move(to: CGPoint(x: grid.minX, y: grid.midY)); ctx.addLine(to: CGPoint(x: grid.maxX, y: grid.midY))
    ctx.strokePath()

    let outDir = cwd.appendingPathComponent("assets/mockups", isDirectory: true)
    try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
    let out = outDir.appendingPathComponent("multi-medium-showcase.png")
    try savePNG(ctx, to: out)
    print("Generated multi-medium mockup showcase at \(out.path)")
}

try main()
