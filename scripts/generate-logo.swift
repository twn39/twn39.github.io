#!/usr/bin/env swift

import Foundation
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

struct RGBA {
    let r: CGFloat
    let g: CGFloat
    let b: CGFloat
    let a: CGFloat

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

enum Palette {
    static let stageDark      = RGBA(hex: 0x05080F)
    static let obsidianBg     = RGBA(hex: 0x090D16)
    static let iconDarkTop    = RGBA(hex: 0x152036)
    static let iconDarkBottom = RGBA(hex: 0x0B1120)
    static let darkEdge       = RGBA(hex: 0x1E293B)
    static let white          = RGBA(hex: 0xFFFFFF)
    static let alabaster      = RGBA(hex: 0xF8FAFC)
    static let lightEdge      = RGBA(hex: 0xE2E8F0)
    static let slateMuted     = RGBA(hex: 0x64748B)
    static let slateText      = RGBA(hex: 0x0F172A)
    static let slateDarkMuted = RGBA(hex: 0x94A3B8)
    static let cobaltDark     = RGBA(hex: 0x3B82F6)
    static let cobaltBright   = RGBA(hex: 0x60A5FA)
    static let cobaltLight    = RGBA(hex: 0x2563EB)
}

enum MarkStyle {
    case darkAccent
    case lightAccent
    case monoLight
    case monoDark

    var primaryColor: RGBA {
        switch self {
        case .darkAccent, .monoLight: return Palette.alabaster
        case .lightAccent, .monoDark: return Palette.slateText
        }
    }

    var accentColor: RGBA {
        switch self {
        case .darkAccent:  return Palette.cobaltDark
        case .lightAccent: return Palette.cobaltLight
        case .monoLight:   return Palette.alabaster
        case .monoDark:    return Palette.slateText
        }
    }
}

// 64x64 normalized Swiss architectural grid for Variant D ("Unified b + Active Bit").
struct MonogramSpec {
    let stemRect: CGRect
    let upperBowlRect: CGRect
    let lowerBowlRect: CGRect
    let stemOuterRadius: CGFloat
    let stemInnerRadius: CGFloat
    let elbowRadius: CGFloat
    let bowlInnerRadius: CGFloat

    var markBounds: CGRect {
        let minX = stemRect.minX
        let minY = stemRect.minY
        let maxX = max(upperBowlRect.maxX, lowerBowlRect.maxX)
        let maxY = max(stemRect.maxY, lowerBowlRect.maxY)
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }

    // Standard master geometry (>= 32px): optically shifted (+0.8 X, -0.5 Y) to balance unified bottom-left mass.
    static let standard = MonogramSpec(
        stemRect: CGRect(x: 15.8, y: 11.5, width: 9.2, height: 40.0),
        upperBowlRect: CGRect(x: 28.6, y: 11.5, width: 19.8, height: 18.0),
        lowerBowlRect: CGRect(x: 15.8, y: 32.9, width: 35.2, height: 18.6),
        stemOuterRadius: 2.6,
        stemInnerRadius: 1.4,
        elbowRadius: 2.0,
        bowlInnerRadius: 1.6
    )

    // Optical-compensated micro geometry (<= 24px / favicon).
    static let micro = MonogramSpec(
        stemRect: CGRect(x: 12.6, y: 9.6, width: 10.4, height: 44.0),
        upperBowlRect: CGRect(x: 27.4, y: 9.6, width: 22.4, height: 19.6),
        lowerBowlRect: CGRect(x: 12.6, y: 33.2, width: 40.0, height: 20.4),
        stemOuterRadius: 2.8,
        stemInnerRadius: 1.4,
        elbowRadius: 2.0,
        bowlInnerRadius: 1.6
    )
}

struct MonogramGeometry {
    static let gridSize: CGFloat = 64.0

    static func asymmetricRoundedRect(
        _ rect: CGRect,
        topLeft: CGFloat,
        topRight: CGFloat,
        bottomRight: CGFloat,
        bottomLeft: CGFloat
    ) -> CGPath {
        let p = CGMutablePath()
        let minX = rect.minX, maxX = rect.maxX
        let minY = rect.minY, maxY = rect.maxY

        p.move(to: CGPoint(x: minX + topLeft, y: minY))
        p.addLine(to: CGPoint(x: maxX - topRight, y: minY))
        if topRight > 0 {
            p.addArc(
                center: CGPoint(x: maxX - topRight, y: minY + topRight),
                radius: topRight,
                startAngle: -.pi / 2,
                endAngle: 0,
                clockwise: false
            )
        }
        p.addLine(to: CGPoint(x: maxX, y: maxY - bottomRight))
        if bottomRight > 0 {
            p.addArc(
                center: CGPoint(x: maxX - bottomRight, y: maxY - bottomRight),
                radius: bottomRight,
                startAngle: 0,
                endAngle: .pi / 2,
                clockwise: false
            )
        }
        p.addLine(to: CGPoint(x: minX + bottomLeft, y: maxY))
        if bottomLeft > 0 {
            p.addArc(
                center: CGPoint(x: minX + bottomLeft, y: maxY - bottomLeft),
                radius: bottomLeft,
                startAngle: .pi / 2,
                endAngle: .pi,
                clockwise: false
            )
        }
        p.addLine(to: CGPoint(x: minX, y: minY + topLeft))
        if topLeft > 0 {
            p.addArc(
                center: CGPoint(x: minX + topLeft, y: minY + topLeft),
                radius: topLeft,
                startAngle: .pi,
                endAngle: 1.5 * .pi,
                clockwise: false
            )
        }
        p.closeSubpath()
        return p
    }

    // Monolithic 'b' anchor (left stem flowing seamlessly into lower bowl with concave elbow fillet).
    static func baseBPath(_ spec: MonogramSpec = .standard) -> CGPath {
        let x0 = spec.stemRect.minX
        let y0 = spec.stemRect.minY
        let stemX1 = spec.stemRect.maxX
        let bowlY0 = spec.lowerBowlRect.minY
        let bowlMaxX = spec.lowerBowlRect.maxX
        let y1 = spec.stemRect.maxY
        let outerR = spec.stemOuterRadius
        let innerR = spec.stemInnerRadius
        let elbowR = spec.elbowRadius
        let bowlR = spec.lowerBowlRect.height / 2.0

        let p = CGMutablePath()
        p.move(to: CGPoint(x: x0 + outerR, y: y0))
        p.addLine(to: CGPoint(x: stemX1 - innerR, y: y0))
        p.addArc(center: CGPoint(x: stemX1 - innerR, y: y0 + innerR), radius: innerR, startAngle: -.pi / 2, endAngle: 0, clockwise: false)
        p.addLine(to: CGPoint(x: stemX1, y: bowlY0 - elbowR))
        p.addArc(center: CGPoint(x: stemX1 + elbowR, y: bowlY0 - elbowR), radius: elbowR, startAngle: .pi, endAngle: .pi / 2, clockwise: true)
        p.addLine(to: CGPoint(x: bowlMaxX - bowlR, y: bowlY0))
        p.addArc(center: CGPoint(x: bowlMaxX - bowlR, y: bowlY0 + bowlR), radius: bowlR, startAngle: -.pi / 2, endAngle: .pi / 2, clockwise: false)
        p.addLine(to: CGPoint(x: x0 + outerR, y: y1))
        p.addArc(center: CGPoint(x: x0 + outerR, y: y1 - outerR), radius: outerR, startAngle: .pi / 2, endAngle: .pi, clockwise: false)
        p.addLine(to: CGPoint(x: x0, y: y0 + outerR))
        p.addArc(center: CGPoint(x: x0 + outerR, y: y0 + outerR), radius: outerR, startAngle: .pi, endAngle: 1.5 * .pi, clockwise: false)
        p.closeSubpath()
        return p
    }

    static func upperBowlPath(_ spec: MonogramSpec = .standard) -> CGPath {
        let r = spec.upperBowlRect.height / 2.0
        return asymmetricRoundedRect(
            spec.upperBowlRect,
            topLeft: spec.bowlInnerRadius,
            topRight: r,
            bottomRight: r,
            bottomLeft: spec.bowlInnerRadius
        )
    }

    // Apple-style continuous-curvature squircle path.
    static func squirclePath(in rect: CGRect, cornerRatio: CGFloat = 0.225) -> CGPath {
        let w = rect.width
        let h = rect.height
        let r = min(w, h) * cornerRatio
        let c = r * 1.28
        let k = r * 0.48
        let x0 = rect.minX, x1 = rect.maxX
        let y0 = rect.minY, y1 = rect.maxY

        let p = CGMutablePath()
        p.move(to: CGPoint(x: x0 + c, y: y0))
        p.addLine(to: CGPoint(x: x1 - c, y: y0))
        p.addCurve(
            to: CGPoint(x: x1, y: y0 + c),
            control1: CGPoint(x: x1 - k, y: y0),
            control2: CGPoint(x: x1, y: y0 + k)
        )
        p.addLine(to: CGPoint(x: x1, y: y1 - c))
        p.addCurve(
            to: CGPoint(x: x1 - c, y: y1),
            control1: CGPoint(x: x1, y: y1 - k),
            control2: CGPoint(x: x1 - k, y: y1)
        )
        p.addLine(to: CGPoint(x: x0 + c, y: y1))
        p.addCurve(
            to: CGPoint(x: x0, y: y1 - c),
            control1: CGPoint(x: x0 + k, y: y1),
            control2: CGPoint(x: x0, y: y1 - k)
        )
        p.addLine(to: CGPoint(x: x0, y: y0 + c))
        p.addCurve(
            to: CGPoint(x: x0 + c, y: y0),
            control1: CGPoint(x: x0, y: y0 + k),
            control2: CGPoint(x: x0 + k, y: y0)
        )
        p.closeSubpath()
        return p
    }
}

func makeContext(width: Int, height: Int) -> CGContext {
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
    let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
    let ctx = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: colorSpace,
        bitmapInfo: bitmapInfo
    )!
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high
    ctx.translateBy(x: 0, y: CGFloat(height))
    ctx.scaleBy(x: 1, y: -1)
    return ctx
}

func savePNG(_ ctx: CGContext, to url: URL) throws {
    guard let image = ctx.makeImage() else {
        throw NSError(domain: "LogoGen", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to make CGImage"])
    }
    guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        throw NSError(domain: "LogoGen", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to create PNG destination"])
    }
    CGImageDestinationAddImage(dest, image, nil)
    guard CGImageDestinationFinalize(dest) else {
        throw NSError(domain: "LogoGen", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to finalize PNG"])
    }
}

func drawMonogram(
    in ctx: CGContext,
    rect: CGRect,
    style: MarkStyle,
    spec: MonogramSpec = .standard,
    showGlow: Bool = false
) {
    ctx.saveGState()
    ctx.translateBy(x: rect.minX, y: rect.minY)
    ctx.scaleBy(x: rect.width / MonogramGeometry.gridSize, y: rect.height / MonogramGeometry.gridSize)

    if showGlow && style == .darkAccent {
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        let colors = [
            RGBA(hex: 0x3B82F6, alpha: 0.16).cgColor,
            RGBA(hex: 0x3B82F6, alpha: 0.0).cgColor
        ] as CFArray
        let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0])!
        let center = CGPoint(x: 37.5, y: 21.0)
        ctx.drawRadialGradient(
            gradient,
            startCenter: center,
            startRadius: 0,
            endCenter: center,
            endRadius: 28.0,
            options: [.drawsAfterEndLocation]
        )
    }

    ctx.setFillColor(style.primaryColor.cgColor)
    ctx.addPath(MonogramGeometry.baseBPath(spec))
    ctx.fillPath()

    ctx.setFillColor(style.accentColor.cgColor)
    ctx.addPath(MonogramGeometry.upperBowlPath(spec))
    ctx.fillPath()

    ctx.restoreGState()
}

func drawTightMonogram(
    in ctx: CGContext,
    origin: CGPoint,
    height: CGFloat,
    style: MarkStyle,
    spec: MonogramSpec = .standard
) -> CGFloat {
    let bounds = spec.markBounds
    let scale = height / bounds.height
    let width = bounds.width * scale

    ctx.saveGState()
    ctx.translateBy(x: origin.x - bounds.minX * scale, y: origin.y - bounds.minY * scale)
    ctx.scaleBy(x: scale, y: scale)

    ctx.setFillColor(style.primaryColor.cgColor)
    ctx.addPath(MonogramGeometry.baseBPath(spec))
    ctx.fillPath()

    ctx.setFillColor(style.accentColor.cgColor)
    ctx.addPath(MonogramGeometry.upperBowlPath(spec))
    ctx.fillPath()

    ctx.restoreGState()
    return width
}

func drawSquircleShadow(in ctx: CGContext, rect: CGRect, offset: CGSize, blur: CGFloat, color: RGBA) {
    ctx.saveGState()
    let squircle = MonogramGeometry.squirclePath(in: rect)
    ctx.setShadow(offset: offset, blur: blur, color: color.cgColor)
    ctx.setFillColor(Palette.obsidianBg.cgColor)
    ctx.addPath(squircle)
    ctx.fillPath()
    ctx.restoreGState()
}

func drawAppIcon(in ctx: CGContext, rect: CGRect, dark: Bool, fullBleedSquare: Bool = false) {
    ctx.saveGState()
    let spec: MonogramSpec = rect.width <= 28 ? .micro : .standard

    let clipPath = fullBleedSquare
        ? CGPath(rect: rect, transform: nil)
        : MonogramGeometry.squirclePath(in: rect)

    ctx.addPath(clipPath)
    ctx.clip()

    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
    if dark {
        let bgColors = [Palette.iconDarkTop.cgColor, Palette.iconDarkBottom.cgColor] as CFArray
        let grad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 1.0])!
        ctx.drawLinearGradient(
            grad,
            start: CGPoint(x: rect.midX, y: rect.minY),
            end: CGPoint(x: rect.midX, y: rect.maxY),
            options: []
        )
    } else {
        let bgColors = [Palette.white.cgColor, RGBA(hex: 0xF8FAFC).cgColor] as CFArray
        let grad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 1.0])!
        ctx.drawLinearGradient(
            grad,
            start: CGPoint(x: rect.midX, y: rect.minY),
            end: CGPoint(x: rect.midX, y: rect.maxY),
            options: []
        )
    }

    drawMonogram(in: ctx, rect: rect, style: dark ? .darkAccent : .lightAccent, spec: spec, showGlow: dark)

    if !fullBleedSquare {
        ctx.addPath(clipPath)
        ctx.setStrokeColor((dark ? RGBA(hex: 0xFFFFFF, alpha: 0.14) : RGBA(hex: 0x0F172A, alpha: 0.09)).cgColor)
        ctx.setLineWidth(max(1.0, rect.width * 0.0045))
        ctx.strokePath()
    }

    ctx.restoreGState()
}

func measureText(text: String, fontName: String, size: CGFloat, tracking: CGFloat = 0) -> (width: CGFloat, ascent: CGFloat) {
    let font = CTFontCreateWithName(fontName as CFString, size, nil)
    let attrs: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key(kCTFontAttributeName as String): font,
        NSAttributedString.Key(kCTKernAttributeName as String): tracking
    ]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attrs))
    var ascent: CGFloat = 0
    let width = CGFloat(CTLineGetTypographicBounds(line, &ascent, nil, nil))
    return (width, ascent)
}

@discardableResult
func drawText(
    in ctx: CGContext,
    text: String,
    origin: CGPoint,
    fontName: String,
    size: CGFloat,
    color: RGBA,
    tracking: CGFloat = 0
) -> CGFloat {
    let font = CTFontCreateWithName(fontName as CFString, size, nil)
    let attrs: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key(kCTFontAttributeName as String): font,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): color.cgColor,
        NSAttributedString.Key(kCTKernAttributeName as String): tracking
    ]
    let attrStr = NSAttributedString(string: text, attributes: attrs)
    let line = CTLineCreateWithAttributedString(attrStr)
    let width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))

    ctx.saveGState()
    ctx.translateBy(x: origin.x, y: origin.y)
    ctx.scaleBy(x: 1, y: -1)
    ctx.textPosition = .zero
    CTLineDraw(line, ctx)
    ctx.restoreGState()
    return width
}

func drawCenteredText(
    in ctx: CGContext,
    text: String,
    centerX: CGFloat,
    baselineY: CGFloat,
    fontName: String,
    size: CGFloat,
    color: RGBA,
    tracking: CGFloat = 0
) {
    let m = measureText(text: text, fontName: fontName, size: size, tracking: tracking)
    drawText(
        in: ctx,
        text: text,
        origin: CGPoint(x: centerX - m.width / 2.0, y: baselineY),
        fontName: fontName,
        size: size,
        color: color,
        tracking: tracking
    )
}

func drawConstructionGrid(in ctx: CGContext, rect: CGRect) {
    let spec = MonogramSpec.standard
    ctx.saveGState()
    ctx.translateBy(x: rect.minX, y: rect.minY)
    let scale = rect.width / MonogramGeometry.gridSize
    ctx.scaleBy(x: scale, y: scale)

    // Fine 4-unit blueprint grid.
    ctx.setStrokeColor(RGBA(hex: 0xCBD5E1, alpha: 0.55).cgColor)
    ctx.setLineWidth(0.18)
    for step in stride(from: 4.0, through: 60.0, by: 4.0) {
        let p = CGFloat(step)
        ctx.move(to: CGPoint(x: p, y: 0))
        ctx.addLine(to: CGPoint(x: p, y: 64))
        ctx.move(to: CGPoint(x: 0, y: p))
        ctx.addLine(to: CGPoint(x: 64, y: p))
    }
    ctx.strokePath()

    // Clearspace bounding box (exact 1x = stem width = 9.2 around letter bounds).
    let b = spec.markBounds
    let pad = spec.stemRect.width
    let clearRect = CGRect(x: b.minX - pad, y: b.minY - pad, width: b.width + pad * 2, height: b.height + pad * 2)
    ctx.setStrokeColor(RGBA(hex: 0x3B82F6, alpha: 0.25).cgColor)
    ctx.setLineWidth(0.28)
    ctx.setLineDash(phase: 0, lengths: [1.2, 1.0])
    ctx.stroke(clearRect)

    // Outer squircle keyline.
    ctx.setLineDash(phase: 0, lengths: [])
    ctx.addPath(MonogramGeometry.squirclePath(in: CGRect(x: 0.5, y: 0.5, width: 63, height: 63)))
    ctx.setStrokeColor(RGBA(hex: 0x94A3B8, alpha: 0.85).cgColor)
    ctx.setLineWidth(0.32)
    ctx.strokePath()

    // Architectural datum lines (L-channel inner X guides terminate cleanly at lower bowl top).
    ctx.setStrokeColor(RGBA(hex: 0x2563EB, alpha: 0.45).cgColor)
    ctx.setLineWidth(0.24)
    ctx.setLineDash(phase: 0, lengths: [1.0, 0.8])
    for x in [spec.stemRect.minX, spec.upperBowlRect.maxX, spec.lowerBowlRect.maxX] {
        ctx.move(to: CGPoint(x: x, y: 3))
        ctx.addLine(to: CGPoint(x: x, y: 61))
    }
    for x in [spec.stemRect.maxX, spec.upperBowlRect.minX] {
        ctx.move(to: CGPoint(x: x, y: 3))
        ctx.addLine(to: CGPoint(x: x, y: spec.lowerBowlRect.minY))
    }
    for y in [spec.upperBowlRect.minY, spec.upperBowlRect.maxY, spec.lowerBowlRect.minY, spec.lowerBowlRect.maxY] {
        ctx.move(to: CGPoint(x: 3, y: y))
        ctx.addLine(to: CGPoint(x: 61, y: y))
    }
    ctx.strokePath()

    // Construction circles for semicircular right arcs.
    ctx.setLineDash(phase: 0, lengths: [])
    ctx.setStrokeColor(RGBA(hex: 0x2563EB, alpha: 0.65).cgColor)
    ctx.setLineWidth(0.28)
    let r1 = spec.upperBowlRect.height / 2.0
    let c1 = CGPoint(x: spec.upperBowlRect.maxX - r1, y: spec.upperBowlRect.midY)
    ctx.addEllipse(in: CGRect(x: c1.x - r1, y: c1.y - r1, width: r1 * 2, height: r1 * 2))

    let r2 = spec.lowerBowlRect.height / 2.0
    let c2 = CGPoint(x: spec.lowerBowlRect.maxX - r2, y: spec.lowerBowlRect.midY)
    ctx.addEllipse(in: CGRect(x: c2.x - r2, y: c2.y - r2, width: r2 * 2, height: r2 * 2))
    ctx.strokePath()

    // Translucent monogram silhouette + crisp technical outline.
    ctx.setFillColor(RGBA(hex: 0x0F172A, alpha: 0.10).cgColor)
    ctx.addPath(MonogramGeometry.baseBPath(spec))
    ctx.fillPath()

    ctx.setFillColor(RGBA(hex: 0x2563EB, alpha: 0.16).cgColor)
    ctx.addPath(MonogramGeometry.upperBowlPath(spec))
    ctx.fillPath()

    ctx.setStrokeColor(Palette.slateText.cgColor)
    ctx.setLineWidth(0.45)
    ctx.addPath(MonogramGeometry.baseBPath(spec))
    ctx.strokePath()

    ctx.setStrokeColor(Palette.cobaltLight.cgColor)
    ctx.addPath(MonogramGeometry.upperBowlPath(spec))
    ctx.strokePath()

    ctx.setFillColor(Palette.cobaltLight.cgColor)
    for center in [c1, c2] {
        ctx.fillEllipse(in: CGRect(x: center.x - 0.55, y: center.y - 0.55, width: 1.1, height: 1.1))
    }

    ctx.restoreGState()
}

func drawWordmarkLockup(in ctx: CGContext, origin: CGPoint, markHeight: CGFloat, dark: Bool) -> CGFloat {
    let scale = markHeight / 32.0
    let gapMarkText = 13.0 * scale
    let fontSize = 34.0 * scale

    let markW = drawTightMonogram(
        in: ctx,
        origin: origin,
        height: markHeight,
        style: dark ? .darkAccent : .lightAccent
    )

    let textX = origin.x + markW + gapMarkText
    let capHeight = fontSize * 0.70
    let textBaseline = origin.y + markHeight / 2.0 + capHeight / 2.0

    let primaryColor = dark ? Palette.alabaster : Palette.slateText
    let secondaryColor = dark ? Palette.slateDarkMuted : Palette.slateMuted

    let w1 = drawText(
        in: ctx,
        text: "bitsbytes",
        origin: CGPoint(x: textX, y: textBaseline),
        fontName: "HelveticaNeue-Bold",
        size: fontSize,
        color: primaryColor,
        tracking: -1.1 * scale
    )
    let w2 = drawText(
        in: ctx,
        text: "lab",
        origin: CGPoint(x: textX + w1, y: textBaseline),
        fontName: "HelveticaNeue-Medium",
        size: fontSize,
        color: secondaryColor,
        tracking: -0.9 * scale
    )
    return markW + gapMarkText + w1 + w2
}

func drawCenteredWordmarkLockup(in ctx: CGContext, container: CGRect, scale: CGFloat, dark: Bool) {
    let markH = 32.0 * scale
    let markW = markH * (MonogramSpec.standard.markBounds.width / MonogramSpec.standard.markBounds.height)
    let gapMarkText = 13.0 * scale
    let fontSize = 34.0 * scale

    let m1 = measureText(text: "bitsbytes", fontName: "HelveticaNeue-Bold", size: fontSize, tracking: -1.1 * scale)
    let m2 = measureText(text: "lab", fontName: "HelveticaNeue-Medium", size: fontSize, tracking: -0.9 * scale)
    let totalW = markW + gapMarkText + m1.width + m2.width

    let startX = container.midX - totalW / 2.0
    let markY = container.midY - markH / 2.0
    _ = drawWordmarkLockup(in: ctx, origin: CGPoint(x: startX, y: markY), markHeight: markH, dark: dark)
}

func renderIconPNG(size: Int, dark: Bool, fullBleedSquare: Bool = false, to url: URL) throws {
    let ctx = makeContext(width: size, height: size)
    drawAppIcon(
        in: ctx,
        rect: CGRect(x: 0, y: 0, width: CGFloat(size), height: CGFloat(size)),
        dark: dark,
        fullBleedSquare: fullBleedSquare
    )
    try savePNG(ctx, to: url)
}

func renderMarkPNG(size: Int, style: MarkStyle, to url: URL) throws {
    let ctx = makeContext(width: size, height: size)
    drawMonogram(in: ctx, rect: CGRect(x: 0, y: 0, width: CGFloat(size), height: CGFloat(size)), style: style)
    try savePNG(ctx, to: url)
}

// 1200x630 Open Graph social card aligned with bitsbyteslab.com Blueprint UI.
func renderOGDefault(to url: URL) throws {
    let W = 1200
    let H = 630
    let ctx = makeContext(width: W, height: H)
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!

    // Deep obsidian background.
    ctx.setFillColor(Palette.obsidianBg.cgColor)
    ctx.fill(CGRect(x: 0, y: 0, width: CGFloat(W), height: CGFloat(H)))

    // Subtle radial cobalt blueprint illumination (upper right).
    let glowColors = [
        RGBA(hex: 0x3B82F6, alpha: 0.13).cgColor,
        RGBA(hex: 0x3B82F6, alpha: 0.0).cgColor
    ] as CFArray
    let glow = CGGradient(colorsSpace: colorSpace, colors: glowColors, locations: [0.0, 1.0])!
    ctx.drawRadialGradient(
        glow,
        startCenter: CGPoint(x: 880, y: 170),
        startRadius: 0,
        endCenter: CGPoint(x: 880, y: 170),
        endRadius: 520,
        options: [.drawsAfterEndLocation]
    )

    // Subtle blueprint grid lines.
    ctx.setStrokeColor(RGBA(hex: 0x60A5FA, alpha: 0.045).cgColor)
    ctx.setLineWidth(1)
    for x in stride(from: 40, through: W - 40, by: 40) {
        ctx.move(to: CGPoint(x: CGFloat(x), y: 0))
        ctx.addLine(to: CGPoint(x: CGFloat(x), y: CGFloat(H)))
    }
    for y in stride(from: 40, through: H - 40, by: 40) {
        ctx.move(to: CGPoint(x: 0, y: CGFloat(y)))
        ctx.addLine(to: CGPoint(x: CGFloat(W), y: CGFloat(y)))
    }
    ctx.strokePath()

    // Outer architectural blueprint frame.
    let frame = CGRect(x: 56, y: 52, width: CGFloat(W) - 112, height: CGFloat(H) - 104)
    ctx.setStrokeColor(Palette.darkEdge.cgColor)
    ctx.setLineWidth(1.5)
    ctx.stroke(frame)

    let topBandY = frame.minY + 78
    let botBandY = frame.maxY - 76
    ctx.move(to: CGPoint(x: frame.minX, y: topBandY))
    ctx.addLine(to: CGPoint(x: frame.maxX, y: topBandY))
    ctx.move(to: CGPoint(x: frame.minX, y: botBandY))
    ctx.addLine(to: CGPoint(x: frame.maxX, y: botBandY))
    ctx.strokePath()

    // Corner precision ticks.
    ctx.setStrokeColor(RGBA(hex: 0x60A5FA, alpha: 0.45).cgColor)
    ctx.setLineWidth(1.5)
    let tick: CGFloat = 8
    for pt in [
        CGPoint(x: frame.minX, y: frame.minY),
        CGPoint(x: frame.maxX, y: frame.minY),
        CGPoint(x: frame.minX, y: frame.maxY),
        CGPoint(x: frame.maxX, y: frame.maxY)
    ] {
        ctx.move(to: CGPoint(x: pt.x - tick, y: pt.y))
        ctx.addLine(to: CGPoint(x: pt.x + tick, y: pt.y))
        ctx.move(to: CGPoint(x: pt.x, y: pt.y - tick))
        ctx.addLine(to: CGPoint(x: pt.x, y: pt.y + tick))
    }
    ctx.strokePath()

    // Top eyebrow bar.
    drawText(
        in: ctx,
        text: "BITSBYTESLAB  ·  INDIE DEV & TECHNICAL SHARING",
        origin: CGPoint(x: frame.minX + 44, y: frame.minY + 46),
        fontName: "Menlo-Regular",
        size: 16,
        color: Palette.cobaltBright,
        tracking: 2.0
    )

    // Center hero lockup: [B] bitsbyteslab
    let contentLeft = frame.minX + 44
    _ = drawWordmarkLockup(
        in: ctx,
        origin: CGPoint(x: contentLeft, y: topBandY + 72),
        markHeight: 74,
        dark: true
    )

    // Chinese tagline + engineering stack.
    drawText(
        in: ctx,
        text: "独立开发 · 开源底层库 · 原生 App · 技术长文",
        origin: CGPoint(x: contentLeft, y: topBandY + 216),
        fontName: "PingFangSC-Medium",
        size: 32,
        color: Palette.alabaster,
        tracking: 0.6
    )

    drawText(
        in: ctx,
        text: "C++17 / Python nanobind / Rust / Swift 6 / Computational Photography",
        origin: CGPoint(x: contentLeft, y: topBandY + 268),
        fontName: "Menlo-Regular",
        size: 19,
        color: Palette.slateDarkMuted,
        tracking: 0.2
    )

    // Footer bar with canonical custom domain.
    drawText(
        in: ctx,
        text: "https://bitsbyteslab.com",
        origin: CGPoint(x: contentLeft, y: botBandY + 46),
        fontName: "Menlo-Bold",
        size: 18,
        color: Palette.alabaster,
        tracking: 0.5
    )

    let rightMeta = "@twn39  ·  zh-CN / EN  ·  llms.txt"
    let rightW = measureText(text: rightMeta, fontName: "Menlo-Regular", size: 17, tracking: 0.4).width
    drawText(
        in: ctx,
        text: rightMeta,
        origin: CGPoint(x: frame.maxX - 44 - rightW, y: botBandY + 46),
        fontName: "Menlo-Regular",
        size: 17,
        color: Palette.slateDarkMuted,
        tracking: 0.4
    )

    try savePNG(ctx, to: url)
}

func renderShowcase(to url: URL) throws {
    let W = 2400
    let H = 1520
    let ctx = makeContext(width: W, height: H)

    ctx.setFillColor(Palette.alabaster.cgColor)
    ctx.fill(CGRect(x: 0, y: 0, width: CGFloat(W), height: CGFloat(H)))

    let margin: CGFloat = 64
    let headerH: CGFloat = 88
    let contentRect = CGRect(
        x: margin,
        y: margin + headerH,
        width: CGFloat(W) - margin * 2,
        height: CGFloat(H) - margin * 2 - headerH
    )

    drawText(
        in: ctx,
        text: "BITSBYTESLAB  ·  BRAND MONOGRAM SYSTEM",
        origin: CGPoint(x: margin, y: margin + 32),
        fontName: "Menlo-Bold",
        size: 18,
        color: Palette.slateText,
        tracking: 2.0
    )
    drawText(
        in: ctx,
        text: "BITSBYTESLAB.COM  /  LETTERMARK 'B'  /  64×64 SWISS GRID  /  SWIFT COREGRAPHICS",
        origin: CGPoint(x: margin, y: margin + 60),
        fontName: "Menlo-Regular",
        size: 13,
        color: Palette.slateMuted,
        tracking: 1.4
    )

    let topRowH: CGFloat = 760
    let colW = contentRect.width / 3.0
    let heroIconSize: CGFloat = 420

    // --- Panel 1: Dark Primary App Icon ---
    let p1 = CGRect(x: contentRect.minX, y: contentRect.minY, width: colW, height: topRowH)
    ctx.setFillColor(Palette.stageDark.cgColor)
    ctx.fill(p1)

    ctx.setFillColor(RGBA(hex: 0x60A5FA, alpha: 0.14).cgColor)
    for gx in stride(from: p1.minX + 28, to: p1.maxX - 16, by: 32) {
        for gy in stride(from: p1.minY + 28, to: p1.maxY - 16, by: 32) {
            ctx.fillEllipse(in: CGRect(x: gx - 1, y: gy - 1, width: 2, height: 2))
        }
    }

    drawText(
        in: ctx,
        text: "01 / DARK PRIMARY ICON",
        origin: CGPoint(x: p1.minX + 32, y: p1.minY + 42),
        fontName: "Menlo-Bold",
        size: 13,
        color: Palette.slateDarkMuted,
        tracking: 1.6
    )

    let darkIconRect = CGRect(
        x: p1.midX - heroIconSize / 2,
        y: p1.midY - heroIconSize / 2 + 12,
        width: heroIconSize,
        height: heroIconSize
    )
    drawSquircleShadow(
        in: ctx,
        rect: darkIconRect,
        offset: CGSize(width: 0, height: -26),
        blur: 72,
        color: RGBA(hex: 0x000000, alpha: 0.75)
    )
    drawAppIcon(in: ctx, rect: darkIconRect, dark: true)

    // --- Panel 2: Light Primary App Icon ---
    let p2 = CGRect(x: contentRect.minX + colW, y: contentRect.minY, width: colW, height: topRowH)
    ctx.setFillColor(Palette.white.cgColor)
    ctx.fill(p2)

    drawText(
        in: ctx,
        text: "02 / LIGHT PRIMARY ICON",
        origin: CGPoint(x: p2.minX + 32, y: p2.minY + 42),
        fontName: "Menlo-Bold",
        size: 13,
        color: Palette.slateMuted,
        tracking: 1.6
    )

    let lightIconRect = CGRect(
        x: p2.midX - heroIconSize / 2,
        y: p2.midY - heroIconSize / 2 + 12,
        width: heroIconSize,
        height: heroIconSize
    )
    drawSquircleShadow(
        in: ctx,
        rect: lightIconRect,
        offset: CGSize(width: 0, height: -20),
        blur: 52,
        color: RGBA(hex: 0x0F172A, alpha: 0.11)
    )
    drawAppIcon(in: ctx, rect: lightIconRect, dark: false)

    // --- Panel 3: Geometric Construction Grid + Clearspace ---
    let p3 = CGRect(x: contentRect.minX + colW * 2, y: contentRect.minY, width: colW, height: topRowH)
    ctx.setFillColor(Palette.alabaster.cgColor)
    ctx.fill(p3)

    drawText(
        in: ctx,
        text: "03 / CONSTRUCTION & 1X CLEARSPACE",
        origin: CGPoint(x: p3.minX + 32, y: p3.minY + 42),
        fontName: "Menlo-Bold",
        size: 13,
        color: Palette.slateMuted,
        tracking: 1.6
    )

    let gridBoxSize: CGFloat = 448
    let gridRect = CGRect(
        x: p3.midX - gridBoxSize / 2,
        y: p3.midY - gridBoxSize / 2 + 6,
        width: gridBoxSize,
        height: gridBoxSize
    )
    drawConstructionGrid(in: ctx, rect: gridRect)

    drawCenteredText(
        in: ctx,
        text: "STEM 9.2 (1X)  ·  L-GAP 3.6×3.4  ·  R 9.0 / 9.3  ·  ELBOW 2.0",
        centerX: p3.midX,
        baselineY: p3.maxY - 34,
        fontName: "Menlo-Regular",
        size: 11.5,
        color: Palette.slateMuted,
        tracking: 0.8
    )

    // --- Bottom Row ---
    let botY = contentRect.minY + topRowH
    let botH = contentRect.height - topRowH

    // Panel 4: Pure Monochrome Stress Test
    let p4 = CGRect(x: contentRect.minX, y: botY, width: colW, height: botH)
    let halfW = p4.width / 2
    ctx.setFillColor(Palette.obsidianBg.cgColor)
    ctx.fill(CGRect(x: p4.minX, y: p4.minY, width: halfW, height: p4.height))
    ctx.setFillColor(Palette.white.cgColor)
    ctx.fill(CGRect(x: p4.minX + halfW, y: p4.minY, width: halfW, height: p4.height))

    drawText(
        in: ctx,
        text: "04 / MONOCHROME",
        origin: CGPoint(x: p4.minX + 32, y: p4.minY + 40),
        fontName: "Menlo-Bold",
        size: 13,
        color: Palette.slateDarkMuted,
        tracking: 1.6
    )

    let monoSize: CGFloat = 216
    drawMonogram(
        in: ctx,
        rect: CGRect(x: p4.minX + halfW / 2 - monoSize / 2, y: p4.midY - monoSize / 2 + 12, width: monoSize, height: monoSize),
        style: .monoLight
    )
    drawMonogram(
        in: ctx,
        rect: CGRect(x: p4.minX + halfW + halfW / 2 - monoSize / 2, y: p4.midY - monoSize / 2 + 12, width: monoSize, height: monoSize),
        style: .monoDark
    )

    // Panel 5: Wordmark Lockups (Light & Dark)
    let p5 = CGRect(x: contentRect.minX + colW, y: botY, width: colW, height: botH)
    let halfH = p5.height / 2
    let p5Light = CGRect(x: p5.minX, y: p5.minY, width: p5.width, height: halfH)
    let p5Dark = CGRect(x: p5.minX, y: p5.minY + halfH, width: p5.width, height: halfH)

    ctx.setFillColor(Palette.white.cgColor)
    ctx.fill(p5Light)
    ctx.setFillColor(Palette.obsidianBg.cgColor)
    ctx.fill(p5Dark)

    drawText(
        in: ctx,
        text: "05 / LOCKUP SYSTEM",
        origin: CGPoint(x: p5.minX + 32, y: p5.minY + 40),
        fontName: "Menlo-Bold",
        size: 13,
        color: Palette.slateMuted,
        tracking: 1.6
    )

    drawCenteredWordmarkLockup(
        in: ctx,
        container: CGRect(x: p5Light.minX, y: p5Light.minY + 26, width: p5Light.width, height: p5Light.height - 26),
        scale: 1.28,
        dark: false
    )
    drawCenteredWordmarkLockup(in: ctx, container: p5Dark, scale: 1.28, dark: true)

    // Panel 6: Multi-Scale Optical Verification (auto-switches to micro spec <= 24px)
    let p6 = CGRect(x: contentRect.minX + colW * 2, y: botY, width: colW, height: botH)
    ctx.setFillColor(Palette.white.cgColor)
    ctx.fill(p6)

    drawText(
        in: ctx,
        text: "06 / OPTICAL SCALING (128 → 16 PX)",
        origin: CGPoint(x: p6.minX + 32, y: p6.minY + 40),
        fontName: "Menlo-Bold",
        size: 13,
        color: Palette.slateMuted,
        tracking: 1.6
    )

    let sizes: [CGFloat] = [128, 84, 56, 36, 24, 16]
    let spacing: CGFloat = 34
    let totalW = sizes.reduce(0, +) + CGFloat(sizes.count - 1) * spacing
    var curX = p6.midX - totalW / 2
    let baselineY = p6.midY + 64

    for s in sizes {
        let iconRect = CGRect(x: curX, y: baselineY - s, width: s, height: s)
        drawAppIcon(in: ctx, rect: iconRect, dark: true)
        drawCenteredText(
            in: ctx,
            text: "\(Int(s))",
            centerX: curX + s / 2.0,
            baselineY: baselineY + 30,
            fontName: "Menlo-Regular",
            size: 12,
            color: Palette.slateMuted
        )
        curX += s + spacing
    }

    // Crisp blueprint frame & dividers.
    ctx.setStrokeColor(Palette.lightEdge.cgColor)
    ctx.setLineWidth(2)
    ctx.stroke(contentRect)
    ctx.move(to: CGPoint(x: contentRect.minX, y: botY))
    ctx.addLine(to: CGPoint(x: contentRect.maxX, y: botY))
    for i in 1...2 {
        let x = contentRect.minX + colW * CGFloat(i)
        ctx.move(to: CGPoint(x: x, y: contentRect.minY))
        ctx.addLine(to: CGPoint(x: x, y: contentRect.maxY))
    }
    ctx.strokePath()

    try savePNG(ctx, to: url)
}

func svgRoundedRectPath(
    x: Double, y: Double, w: Double, h: Double,
    tl: Double, tr: Double, br: Double, bl: Double
) -> String {
    let f = { (v: Double) -> String in
        let rounded = (v * 100).rounded() / 100
        return rounded.truncatingRemainder(dividingBy: 1) == 0 ? "\(Int(rounded))" : "\(rounded)"
    }
    let x1 = x + w
    let y1 = y + h
    let rightCap: [String] = abs((y + tr) - (y1 - br)) < 0.001
        ? ["A \(f(tr)) \(f(tr)) 0 0 1 \(f(x1 - br)) \(f(y1))"]
        : [
            "A \(f(tr)) \(f(tr)) 0 0 1 \(f(x1)) \(f(y + tr))",
            "V \(f(y1 - br))",
            "A \(f(br)) \(f(br)) 0 0 1 \(f(x1 - br)) \(f(y1))"
          ]
    return (
        ["M \(f(x + tl)) \(f(y))", "H \(f(x1 - tr))"]
        + rightCap
        + [
            "H \(f(x + bl))",
            "A \(f(bl)) \(f(bl)) 0 0 1 \(f(x)) \(f(y1 - bl))",
            "V \(f(y + tl))",
            "A \(f(tl)) \(f(tl)) 0 0 1 \(f(x + tl)) \(f(y))",
            "Z"
        ]
    ).joined(separator: " ")
}

func svgUnifiedBasePath(for spec: MonogramSpec) -> String {
    let f = { (v: Double) -> String in
        let rounded = (v * 100).rounded() / 100
        return rounded.truncatingRemainder(dividingBy: 1) == 0 ? "\(Int(rounded))" : "\(rounded)"
    }
    let x0 = Double(spec.stemRect.minX)
    let y0 = Double(spec.stemRect.minY)
    let stemX1 = Double(spec.stemRect.maxX)
    let bowlY0 = Double(spec.lowerBowlRect.minY)
    let bowlMaxX = Double(spec.lowerBowlRect.maxX)
    let y1 = Double(spec.stemRect.maxY)
    let outerR = Double(spec.stemOuterRadius)
    let innerR = Double(spec.stemInnerRadius)
    let elbowR = Double(spec.elbowRadius)
    let bowlR = Double(spec.lowerBowlRect.height / 2.0)

    return [
        "M \(f(x0 + outerR)) \(f(y0))",
        "H \(f(stemX1 - innerR))",
        "A \(f(innerR)) \(f(innerR)) 0 0 1 \(f(stemX1)) \(f(y0 + innerR))",
        "V \(f(bowlY0 - elbowR))",
        "A \(f(elbowR)) \(f(elbowR)) 0 0 0 \(f(stemX1 + elbowR)) \(f(bowlY0))",
        "H \(f(bowlMaxX - bowlR))",
        "A \(f(bowlR)) \(f(bowlR)) 0 0 1 \(f(bowlMaxX - bowlR)) \(f(y1))",
        "H \(f(x0 + outerR))",
        "A \(f(outerR)) \(f(outerR)) 0 0 1 \(f(x0)) \(f(y1 - outerR))",
        "V \(f(y0 + outerR))",
        "A \(f(outerR)) \(f(outerR)) 0 0 1 \(f(x0 + outerR)) \(f(y0))",
        "Z"
    ].joined(separator: " ")
}

func svgPaths(for spec: MonogramSpec) -> (base: String, upper: String) {
    let u = spec.upperBowlRect
    let baseD = svgUnifiedBasePath(for: spec)
    let upperD = svgRoundedRectPath(
        x: Double(u.minX), y: Double(u.minY), w: Double(u.width), h: Double(u.height),
        tl: Double(spec.bowlInnerRadius), tr: Double(u.height / 2.0),
        br: Double(u.height / 2.0), bl: Double(spec.bowlInnerRadius)
    )
    return (baseD, upperD)
}

func generateSVGsAndManifest(assetsDir: URL, publicDir: URL) throws {
    let std = svgPaths(for: .standard)
    let micro = svgPaths(for: .micro)

    let darkBadgeSVG = """
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" fill="none">
      <defs>
        <linearGradient id="bg" x1="32" y1="0" x2="32" y2="64" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stop-color="#152036"/>
          <stop offset="100%" stop-color="#0B1120"/>
        </linearGradient>
      </defs>
      <rect width="64" height="64" rx="14.5" fill="url(#bg)"/>
      <rect x="0.75" y="0.75" width="62.5" height="62.5" rx="13.75" stroke="#FFFFFF" stroke-opacity="0.14" stroke-width="1.5"/>
      <path d="\(std.base)" fill="#F8FAFC"/>
      <path d="\(std.upper)" fill="#3B82F6"/>
    </svg>
    """

    let lightBadgeSVG = """
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" fill="none">
      <rect width="64" height="64" rx="14.5" fill="#FFFFFF"/>
      <rect x="0.75" y="0.75" width="62.5" height="62.5" rx="13.75" stroke="#0F172A" stroke-opacity="0.09" stroke-width="1.5"/>
      <path d="\(std.base)" fill="#0F172A"/>
      <path d="\(std.upper)" fill="#2563EB"/>
    </svg>
    """

    let markOnlySVG = """
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="14 10 38 44" fill="none">
      <path d="\(std.base)" fill="currentColor"/>
      <path d="\(std.upper)" fill="#3B82F6"/>
    </svg>
    """

    // Optical-compensated favicon SVG for razor clarity at 16px-32px browser tabs.
    let faviconSVG = """
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" fill="none">
      <defs>
        <linearGradient id="bg" x1="32" y1="0" x2="32" y2="64" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stop-color="#152036"/>
          <stop offset="100%" stop-color="#0B1120"/>
        </linearGradient>
      </defs>
      <rect width="64" height="64" rx="14.5" fill="url(#bg)"/>
      <rect x="0.75" y="0.75" width="62.5" height="62.5" rx="13.75" stroke="#FFFFFF" stroke-opacity="0.14" stroke-width="1.5"/>
      <path d="\(micro.base)" fill="#F8FAFC"/>
      <path d="\(micro.upper)" fill="#3B82F6"/>
    </svg>
    """

    let manifestJSON = """
    {
      "name": "bitsbyteslab",
      "short_name": "bitsbyteslab",
      "start_url": "/",
      "display": "standalone",
      "background_color": "#090d16",
      "theme_color": "#090d16",
      "icons": [
        {
          "src": "/icon-192.png",
          "sizes": "192x192",
          "type": "image/png"
        },
        {
          "src": "/icon-512.png",
          "sizes": "512x512",
          "type": "image/png"
        }
      ]
    }
    """

    let lockupLightSVG = """
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 280 56" fill="none">
      <g transform="translate(-8.8, -3.5) scale(1)">
        <path d="\(std.base)" fill="#0F172A"/>
        <path d="\(std.upper)" fill="#2563EB"/>
      </g>
      <text x="56" y="39" font-family="Inter, -apple-system, BlinkMacSystemFont, 'Helvetica Neue', sans-serif" font-size="33" letter-spacing="-1.0"><tspan font-weight="700" fill="#0F172A">bitsbytes</tspan><tspan font-weight="500" fill="#64748B">lab</tspan></text>
    </svg>
    """

    let lockupDarkSVG = """
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 280 56" fill="none">
      <g transform="translate(-8.8, -3.5) scale(1)">
        <path d="\(std.base)" fill="#F8FAFC"/>
        <path d="\(std.upper)" fill="#3B82F6"/>
      </g>
      <text x="56" y="39" font-family="Inter, -apple-system, BlinkMacSystemFont, 'Helvetica Neue', sans-serif" font-size="33" letter-spacing="-1.0"><tspan font-weight="700" fill="#F8FAFC">bitsbytes</tspan><tspan font-weight="500" fill="#94A3B8">lab</tspan></text>
    </svg>
    """

    try darkBadgeSVG.write(to: assetsDir.appendingPathComponent("logo-icon-dark.svg"), atomically: true, encoding: .utf8)
    try lightBadgeSVG.write(to: assetsDir.appendingPathComponent("logo-icon-light.svg"), atomically: true, encoding: .utf8)
    try markOnlySVG.write(to: assetsDir.appendingPathComponent("logo-mark.svg"), atomically: true, encoding: .utf8)
    try lockupLightSVG.write(to: assetsDir.appendingPathComponent("logo-lockup-light.svg"), atomically: true, encoding: .utf8)
    try lockupDarkSVG.write(to: assetsDir.appendingPathComponent("logo-lockup-dark.svg"), atomically: true, encoding: .utf8)
    try faviconSVG.write(to: publicDir.appendingPathComponent("favicon.svg"), atomically: true, encoding: .utf8)
    try manifestJSON.write(to: publicDir.appendingPathComponent("site.webmanifest"), atomically: true, encoding: .utf8)
}

func main() throws {
    let cwd = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    let assetsDir = cwd.appendingPathComponent("assets/logo", isDirectory: true)
    let publicDir = cwd.appendingPathComponent("public", isDirectory: true)
    try FileManager.default.createDirectory(at: assetsDir, withIntermediateDirectories: true)

    // Master brand assets in assets/logo/
    try renderIconPNG(size: 1024, dark: true, to: assetsDir.appendingPathComponent("logo-icon-dark-1024.png"))
    try renderIconPNG(size: 1024, dark: false, to: assetsDir.appendingPathComponent("logo-icon-light-1024.png"))
    try renderMarkPNG(size: 1024, style: .darkAccent, to: assetsDir.appendingPathComponent("logo-mark-dark-1024.png"))
    try renderMarkPNG(size: 1024, style: .lightAccent, to: assetsDir.appendingPathComponent("logo-mark-light-1024.png"))
    try renderShowcase(to: assetsDir.appendingPathComponent("logo-showcase.png"))

    // Production web & Apple icon matrix + OG card in public/
    try renderIconPNG(size: 180, dark: true, fullBleedSquare: true, to: publicDir.appendingPathComponent("apple-touch-icon.png"))
    try renderIconPNG(size: 192, dark: true, to: publicDir.appendingPathComponent("icon-192.png"))
    try renderIconPNG(size: 512, dark: true, to: publicDir.appendingPathComponent("icon-512.png"))
    try renderOGDefault(to: publicDir.appendingPathComponent("og-default.png"))
    try generateSVGsAndManifest(assetsDir: assetsDir, publicDir: publicDir)

    print("Generated bitsbyteslab brand assets in \(assetsDir.path) and \(publicDir.path)")
}

try main()
