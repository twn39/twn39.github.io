#!/usr/bin/env swift

import AppKit
import CoreGraphics
import CoreText
import Foundation

// Exact Variant D optical micro geometry (zero redundant nodes, 180-deg single arcs).
enum VariantDPath {
    static let base = "M 15.4 9.6 H 21.6 A 1.4 1.4 0 0 1 23 11 V 31.2 A 2 2 0 0 0 25 33.2 H 42.4 A 10.2 10.2 0 0 1 42.4 53.6 H 15.4 A 2.8 2.8 0 0 1 12.6 50.8 V 12.4 A 2.8 2.8 0 0 1 15.4 9.6 Z"
    static let upper = "M 29 9.6 H 40 A 9.8 9.8 0 0 1 40 29.2 H 29 A 1.6 1.6 0 0 1 27.4 27.6 V 11.2 A 1.6 1.6 0 0 1 29 9.6 Z"
}

struct BadgeTheme {
    let name: String
    let bgStart: String
    let bgEnd: String
    let leftFill: String
    let border: String
    let divider: String
    let primaryText: String
    let secondaryText: String
    let labelText: String
    let markBase: String
    let accent: String
    let accentSoftBg: String
    let accentBorder: String
    let tileTop: String
    let tileBottom: String
    let tileRim: String
    let tileRimOpacity: String

    static let dark = BadgeTheme(
        name: "dark",
        bgStart: "#111827",
        bgEnd: "#090D16",
        leftFill: "#131C2E",
        border: "#1E293B",
        divider: "#1E293B",
        primaryText: "#F8FAFC",
        secondaryText: "#94A3B8",
        labelText: "#94A3B8",
        markBase: "#F8FAFC",
        accent: "#3B82F6",
        accentSoftBg: "#172554",
        accentBorder: "#2563EB",
        tileTop: "#152036",
        tileBottom: "#0B1120",
        tileRim: "#FFFFFF",
        tileRimOpacity: "0.16"
    )

    static let light = BadgeTheme(
        name: "light",
        bgStart: "#FFFFFF",
        bgEnd: "#F8FAFC",
        leftFill: "#F1F5F9",
        border: "#CBD5E1",
        divider: "#E2E8F0",
        primaryText: "#0F172A",
        secondaryText: "#64748B",
        labelText: "#475569",
        markBase: "#0F172A",
        accent: "#2563EB",
        accentSoftBg: "#EFF6FF",
        accentBorder: "#93C5FD",
        tileTop: "#152036",
        tileBottom: "#0B1120",
        tileRim: "#0F172A",
        tileRimOpacity: "0.10"
    )
}

func fmt(_ v: CGFloat) -> String {
    let rounded = (v * 100).rounded() / 100
    if rounded == 0 { return "0" }
    let s = String(format: "%.2f", rounded)
    if s.hasSuffix(".00") { return String(s.dropLast(3)) }
    if s.hasSuffix("0") { return String(s.dropLast(1)) }
    return s
}

func fmt(_ v: Double) -> String { fmt(CGFloat(v)) }

enum TextFamily {
    case sans
    case mono

    func font(size: CGFloat, weight: NSFont.Weight) -> CTFont {
        switch self {
        case .sans:
            return NSFont.systemFont(ofSize: size, weight: weight) as CTFont
        case .mono:
            return NSFont.monospacedSystemFont(ofSize: size, weight: weight) as CTFont
        }
    }
}

struct TextRun {
    let text: String
    let family: TextFamily
    let size: CGFloat
    let weight: NSFont.Weight
    let tracking: CGFloat
    let fill: String

    init(_ text: String, family: TextFamily, size: CGFloat, weight: NSFont.Weight, tracking: CGFloat = 0, fill: String) {
        self.text = text
        self.family = family
        self.size = size
        self.weight = weight
        self.tracking = tracking
        self.fill = fill
    }
}

func measureRun(_ run: TextRun) -> CGFloat {
    let attrs: [NSAttributedString.Key: Any] = [
        .font: run.family.font(size: run.size, weight: run.weight),
        .kern: run.tracking
    ]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: run.text, attributes: attrs))
    return CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
}

// Converts a CoreText run into a single compact SVG <path> in Y-down coordinates for cross-OS fidelity.
func outlineRun(_ run: TextRun, x: CGFloat, baselineY: CGFloat) -> (svg: String, width: CGFloat) {
    let attrs: [NSAttributedString.Key: Any] = [
        .font: run.family.font(size: run.size, weight: run.weight),
        .kern: run.tracking
    ]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: run.text, attributes: attrs))
    let width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
    let ctRuns = CTLineGetGlyphRuns(line) as! [CTRun]

    var parts: [String] = []
    for ctRun in ctRuns {
        let count = CTRunGetGlyphCount(ctRun)
        guard count > 0 else { continue }
        let runAttrs = CTRunGetAttributes(ctRun) as NSDictionary
        let runFont = runAttrs[kCTFontAttributeName as String] as! CTFont

        var glyphs = [CGGlyph](repeating: 0, count: count)
        var positions = [CGPoint](repeating: .zero, count: count)
        CTRunGetGlyphs(ctRun, CFRange(location: 0, length: count), &glyphs)
        CTRunGetPositions(ctRun, CFRange(location: 0, length: count), &positions)

        for i in 0..<count {
            var transform = CGAffineTransform(
                a: 1, b: 0,
                c: 0, d: -1,
                tx: x + positions[i].x,
                ty: baselineY - positions[i].y
            )
            guard let cgPath = CTFontCreatePathForGlyph(runFont, glyphs[i], &transform) else { continue }
            cgPath.applyWithBlock { elementPtr in
                let el = elementPtr.pointee
                switch el.type {
                case .moveToPoint:
                    let p = el.points[0]
                    parts.append("M\(fmt(p.x)) \(fmt(p.y))")
                case .addLineToPoint:
                    let p = el.points[0]
                    parts.append("L\(fmt(p.x)) \(fmt(p.y))")
                case .addQuadCurveToPoint:
                    let p0 = el.points[0], p1 = el.points[1]
                    parts.append("Q\(fmt(p0.x)) \(fmt(p0.y)) \(fmt(p1.x)) \(fmt(p1.y))")
                case .addCurveToPoint:
                    let p0 = el.points[0], p1 = el.points[1], p2 = el.points[2]
                    parts.append("C\(fmt(p0.x)) \(fmt(p0.y)) \(fmt(p1.x)) \(fmt(p1.y)) \(fmt(p2.x)) \(fmt(p2.y))")
                case .closeSubpath:
                    parts.append("Z")
                @unknown default:
                    break
                }
            }
        }
    }

    let d = parts.joined()
    let svg = "  <path d=\"\(d)\" fill=\"\(run.fill)\"/>"
    return (svg, width)
}

func outlineRuns(_ runs: [(run: TextRun, gapBefore: CGFloat)], x: CGFloat, baselineY: CGFloat) -> (svg: String, totalWidth: CGFloat) {
    var cursor = x
    var svgs: [String] = []
    for item in runs {
        cursor += item.gapBefore
        let res = outlineRun(item.run, x: cursor, baselineY: baselineY)
        svgs.append(res.svg)
        cursor += res.width
    }
    return (svgs.joined(separator: "\n"), cursor - x)
}

// Renders the Variant D mark positioned at (x, y) with target pixel height.
func markGroup(x: Double, y: Double, height: Double, baseFill: String, accentFill: String) -> String {
    let s = height / 44.0
    let tx = x - 12.6 * s
    let ty = y - 9.6 * s
    let f = { (v: Double) in String(format: "%.3f", v) }
    return """
      <g transform="translate(\(f(tx)), \(f(ty))) scale(\(f(s)))">
        <path d="\(VariantDPath.base)" fill="\(baseFill)"/>
        <path d="\(VariantDPath.upper)" fill="\(accentFill)"/>
      </g>
    """
}

func arrowPath(x: CGFloat, yBottom: CGFloat, color: String) -> String {
    let x1 = x + 6.5, yTop = yBottom - 6.5
    return "  <path d=\"M \(fmt(x)) \(fmt(yBottom)) L \(fmt(x1)) \(fmt(yTop)) M \(fmt(x + 1.5)) \(fmt(yTop)) H \(fmt(x1)) V \(fmt(yTop + 5))\" stroke=\"\(color)\" stroke-width=\"1.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>"
}

// 1. Compact Brand Pill: [B] bitsbyteslab (116 x 28)
func makeBrandPill(_ t: BadgeTheme) -> String {
    let h = 28
    let wordmark = outlineRuns([
        (TextRun("bitsbytes", family: .sans, size: 13, weight: .bold, tracking: -0.3, fill: t.primaryText), 0),
        (TextRun("lab", family: .sans, size: 13, weight: .medium, tracking: -0.3, fill: t.secondaryText), 0),
    ], x: 28.5, baselineY: 18.5)
    let w = Int((28.5 + wordmark.totalWidth + 11.5).rounded())
    return """
    <svg xmlns="http://www.w3.org/2000/svg" width="\(w)" height="\(h)" viewBox="0 0 \(w) \(h)" fill="none" role="img" aria-label="bitsbyteslab">
      <title>bitsbyteslab</title>
      <defs>
        <linearGradient id="bg-\(t.name)" x1="0" y1="0" x2="0" y2="\(h)" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stop-color="\(t.bgStart)"/>
          <stop offset="100%" stop-color="\(t.bgEnd)"/>
        </linearGradient>
      </defs>
      <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="6" fill="url(#bg-\(t.name))" stroke="\(t.border)"/>
    \(markGroup(x: 9.5, y: 6.5, height: 15, baseFill: t.markBase, accentFill: t.accent))
    \(wordmark.svg)
    </svg>
    """
}

// 2. Homepage Split Pill: [B] homepage | bitsbyteslab.com ↗ (28px tall)
func makeHomepagePill(_ t: BadgeTheme) -> String {
    let h = 28
    let rightText = t.name == "dark" ? "#60A5FA" : "#2563EB"
    let leftLabel = outlineRun(TextRun("homepage", family: .mono, size: 11, weight: .medium, fill: t.labelText), x: 27, baselineY: 17.8)
    let splitX = Int((27 + leftLabel.width + 11).rounded())
    let rightStart = CGFloat(splitX) + 11.5
    let domain = outlineRun(TextRun("bitsbyteslab.com", family: .mono, size: 11.5, weight: .semibold, fill: rightText), x: rightStart, baselineY: 17.8)
    let arrowX = rightStart + domain.width + 7.5
    let w = Int((arrowX + 6.5 + 11.5).rounded())
    return """
    <svg xmlns="http://www.w3.org/2000/svg" width="\(w)" height="\(h)" viewBox="0 0 \(w) \(h)" fill="none" role="img" aria-label="homepage: bitsbyteslab.com">
      <title>bitsbyteslab.com — Homepage</title>
      <defs>
        <clipPath id="clip-home-\(t.name)">
          <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="6"/>
        </clipPath>
        <linearGradient id="bg-home-\(t.name)" x1="0" y1="0" x2="0" y2="\(h)" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stop-color="\(t.bgStart)"/>
          <stop offset="100%" stop-color="\(t.bgEnd)"/>
        </linearGradient>
      </defs>
      <g clip-path="url(#clip-home-\(t.name))">
        <rect width="\(w)" height="\(h)" fill="url(#bg-home-\(t.name))"/>
        <rect width="\(splitX)" height="\(h)" fill="\(t.leftFill)"/>
        <line x1="\(splitX).5" y1="0" x2="\(splitX).5" y2="\(h)" stroke="\(t.divider)"/>
      </g>
      <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="6" stroke="\(t.border)"/>
    \(markGroup(x: 9.5, y: 7, height: 14, baseFill: t.markBase, accentFill: t.accent))
    \(leftLabel.svg)
    \(domain.svg)
    \(arrowPath(x: arrowX, yBottom: 17.3, color: rightText))
    </svg>
    """
}

// 3. Built-by Attribution Split Pill: [B] built by | bitsbyteslab (28px tall)
func makeBuiltByPill(_ t: BadgeTheme) -> String {
    let h = 28
    let leftLabel = outlineRun(TextRun("built by", family: .mono, size: 11, weight: .medium, fill: t.labelText), x: 27, baselineY: 17.8)
    let splitX = Int((27 + leftLabel.width + 11).rounded())
    let rightStart = CGFloat(splitX) + 11
    let wordmark = outlineRuns([
        (TextRun("bitsbytes", family: .sans, size: 13, weight: .bold, tracking: -0.3, fill: t.primaryText), 0),
        (TextRun("lab", family: .sans, size: 13, weight: .medium, tracking: -0.3, fill: t.secondaryText), 0),
    ], x: rightStart, baselineY: 18.5)
    let w = Int((rightStart + wordmark.totalWidth + 11.5).rounded())
    return """
    <svg xmlns="http://www.w3.org/2000/svg" width="\(w)" height="\(h)" viewBox="0 0 \(w) \(h)" fill="none" role="img" aria-label="built by bitsbyteslab">
      <title>Built by bitsbyteslab</title>
      <defs>
        <clipPath id="clip-by-\(t.name)">
          <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="6"/>
        </clipPath>
        <linearGradient id="bg-by-\(t.name)" x1="0" y1="0" x2="0" y2="\(h)" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stop-color="\(t.bgStart)"/>
          <stop offset="100%" stop-color="\(t.bgEnd)"/>
        </linearGradient>
      </defs>
      <g clip-path="url(#clip-by-\(t.name))">
        <rect width="\(w)" height="\(h)" fill="url(#bg-by-\(t.name))"/>
        <rect width="\(splitX)" height="\(h)" fill="\(t.leftFill)"/>
        <line x1="\(splitX).5" y1="0" x2="\(splitX).5" y2="\(h)" stroke="\(t.divider)"/>
      </g>
      <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="6" stroke="\(t.border)"/>
    \(markGroup(x: 9.5, y: 7, height: 14, baseFill: t.markBase, accentFill: t.accent))
    \(leftLabel.svg)
    \(wordmark.svg)
    </svg>
    """
}

// 4. Wide Architectural Brand & Homepage Card (448 x 68)
func makeBrandCard(_ t: BadgeTheme) -> String {
    let w = 448, h = 68
    let ctaText = t.name == "dark" ? "#60A5FA" : "#2563EB"
    let gridStroke = t.name == "dark" ? "#60A5FA" : "#2563EB"
    let gridOpacity = t.name == "dark" ? "0.06" : "0.05"
    let title = outlineRuns([
        (TextRun("bitsbytes", family: .sans, size: 17, weight: .bold, tracking: -0.4, fill: t.primaryText), 0),
        (TextRun("lab", family: .sans, size: 17, weight: .medium, tracking: -0.4, fill: t.secondaryText), 0),
    ], x: 66, baselineY: 32.5)
    let subtitle = outlineRun(TextRun("bitsbyteslab.com · Indie Dev & Open Source", family: .mono, size: 10.5, weight: .regular, fill: t.secondaryText), x: 66, baselineY: 49.8)

    let ctaLabelW = measureRun(TextRun("Visit", family: .mono, size: 11, weight: .semibold, fill: ctaText))
    let ctaInnerW = ctaLabelW + 6.5 + 6.5
    let ctaBoxW: CGFloat = 76
    let ctaBoxX: CGFloat = CGFloat(w) - 14 - ctaBoxW
    let ctaTextX = ctaBoxX + (ctaBoxW - ctaInnerW) / 2
    let ctaLabel = outlineRun(TextRun("Visit", family: .mono, size: 11, weight: .semibold, fill: ctaText), x: ctaTextX, baselineY: 37.8)

    return """
    <svg xmlns="http://www.w3.org/2000/svg" width="\(w)" height="\(h)" viewBox="0 0 \(w) \(h)" fill="none" role="img" aria-label="bitsbyteslab — bitsbyteslab.com">
      <title>bitsbyteslab — bitsbyteslab.com · Indie Dev &amp; Open Source</title>
      <defs>
        <clipPath id="clip-card-\(t.name)">
          <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="10"/>
        </clipPath>
        <linearGradient id="bg-card-\(t.name)" x1="0" y1="0" x2="\(w)" y2="\(h)" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stop-color="\(t.bgStart)"/>
          <stop offset="100%" stop-color="\(t.bgEnd)"/>
        </linearGradient>
        <linearGradient id="tile-card-\(t.name)" x1="34" y1="14" x2="34" y2="54" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stop-color="\(t.tileTop)"/>
          <stop offset="100%" stop-color="\(t.tileBottom)"/>
        </linearGradient>
        <pattern id="grid-card-\(t.name)" width="16" height="16" patternUnits="userSpaceOnUse">
          <path d="M 16 0 L 0 0 0 16" fill="none" stroke="\(gridStroke)" stroke-opacity="\(gridOpacity)" stroke-width="1"/>
        </pattern>
      </defs>
      <g clip-path="url(#clip-card-\(t.name))">
        <rect width="\(w)" height="\(h)" fill="url(#bg-card-\(t.name))"/>
        <rect width="\(w)" height="\(h)" fill="url(#grid-card-\(t.name))"/>
      </g>
      <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="10" stroke="\(t.border)"/>
      <rect x="14" y="14" width="40" height="40" rx="9.5" fill="url(#tile-card-\(t.name))"/>
      <rect x="14.5" y="14.5" width="39" height="39" rx="9" stroke="\(t.tileRim)" stroke-opacity="\(t.tileRimOpacity)"/>
    \(markGroup(x: 23.2, y: 21.6, height: 24.8, baseFill: "#F8FAFC", accentFill: "#3B82F6"))
    \(title.svg)
    \(subtitle.svg)
      <rect x="\(fmt(ctaBoxX))" y="20" width="\(fmt(ctaBoxW))" height="28" rx="6" fill="\(t.accentSoftBg)" stroke="\(t.accentBorder)" stroke-opacity="0.55"/>
    \(ctaLabel.svg)
    \(arrowPath(x: ctaTextX + ctaLabel.width + 6.5, yBottom: 37.3, color: ctaText))
    </svg>
    """
}

// Pure-vector 5-layer PhotoCleaner AppIcon (ported from PhotoCleaner/AppIcon.icon/Assets).
func photoCleanerIconDefs(prefix: String) -> String {
    """
        <linearGradient id="\(prefix)-bg" x1="14%" y1="5%" x2="88%" y2="95%">
          <stop offset="0%" stop-color="#8ADBB8"/>
          <stop offset="100%" stop-color="#26AB40"/>
        </linearGradient>
        <linearGradient id="\(prefix)-sky" x1="0%" y1="0%" x2="0%" y2="100%">
          <stop offset="0%" stop-color="#74BEE4"/>
          <stop offset="100%" stop-color="#C3EAF1"/>
        </linearGradient>
        <linearGradient id="\(prefix)-back" x1="0%" y1="0%" x2="0%" y2="100%">
          <stop offset="0%" stop-color="#419885"/>
          <stop offset="100%" stop-color="#2A726A"/>
        </linearGradient>
        <linearGradient id="\(prefix)-front" x1="0%" y1="0%" x2="0%" y2="100%">
          <stop offset="0%" stop-color="#5DC88F"/>
          <stop offset="100%" stop-color="#2F956F"/>
        </linearGradient>
    """
}

func photoCleanerIconGroup(x: Double, y: Double, size: Double, radius: Double, prefix: String, theme: BadgeTheme) -> String {
    let s = size / 1024.0
    let f = { (v: Double) in String(format: "%.4f", v) }
    let rimColor = theme.name == "dark" ? "#FFFFFF" : "#0F172A"
    let rimOpacity = theme.name == "dark" ? "0.20" : "0.09"
    return """
      <g>
        <rect x="\(f(x))" y="\(f(y))" width="\(f(size))" height="\(f(size))" rx="\(f(radius))" fill="url(#\(prefix)-bg)"/>
        <g transform="translate(\(f(x)), \(f(y))) scale(\(f(s)))">
          <g transform="translate(458 514) rotate(-11.5)">
            <rect x="-242" y="-284" width="484" height="568" rx="92" fill="#EAF8F4" fill-opacity="0.78"/>
          </g>
          <g transform="translate(578 502) rotate(4)">
            <rect x="-258" y="-298" width="516" height="596" rx="96" fill="#FFFFFF"/>
            <rect x="-206" y="-250" width="412" height="428" rx="54" fill="url(#\(prefix)-sky)"/>
            <path d="M -206 -2 C -72 -58, 78 20, 206 88 L 206 124 A 54 54 0 0 1 152 178 L -152 178 A 54 54 0 0 1 -206 124 Z" fill="url(#\(prefix)-back)"/>
            <path d="M -206 112 C -64 94, 84 -18, 206 -54 L 206 124 A 54 54 0 0 1 152 178 L -152 178 A 54 54 0 0 1 -206 124 Z" fill="url(#\(prefix)-front)"/>
          </g>
        </g>
        <rect x="\(f(x + 0.35))" y="\(f(y + 0.35))" width="\(f(size - 0.7))" height="\(f(size - 0.7))" rx="\(f(max(1.0, radius - 0.35)))" stroke="\(rimColor)" stroke-opacity="\(rimOpacity)" stroke-width="0.7"/>
      </g>
    """
}

// 5. PhotoCleaner Inline App Store Pill: [Icon] PhotoCleaner | iOS · App Store ↗ (28px tall)
func makePhotoCleanerPill(_ t: BadgeTheme) -> String {
    let h = 28
    let ctaColor = t.name == "dark" ? "#34D399" : "#059669"
    let rightTint = t.name == "dark" ? "#0B1E19" : "#F3FBF7"
    let prefix = "pc-pill-\(t.name)"

    let appName = outlineRun(TextRun("PhotoCleaner", family: .sans, size: 12.5, weight: .bold, tracking: -0.25, fill: t.primaryText), x: 30.5, baselineY: 18.4)
    let splitX = Int((30.5 + appName.width + 11).rounded())
    let rightStart = CGFloat(splitX) + 11
    let ctaText = outlineRuns([
        (TextRun("iOS", family: .mono, size: 10.5, weight: .medium, fill: t.secondaryText), 0),
        (TextRun("·", family: .mono, size: 10.5, weight: .medium, fill: t.secondaryText), 4),
        (TextRun("App Store", family: .mono, size: 11, weight: .semibold, fill: ctaColor), 4.5),
    ], x: rightStart, baselineY: 17.8)
    let arrowX = rightStart + ctaText.totalWidth + 7
    let w = Int((arrowX + 6.5 + 11.5).rounded())

    return """
    <svg xmlns="http://www.w3.org/2000/svg" width="\(w)" height="\(h)" viewBox="0 0 \(w) \(h)" fill="none" role="img" aria-label="Download PhotoCleaner for iOS on the App Store">
      <title>PhotoCleaner — Download for iOS on the App Store</title>
      <defs>
        <clipPath id="clip-\(prefix)">
          <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="6"/>
        </clipPath>
        <linearGradient id="bg-\(prefix)" x1="0" y1="0" x2="0" y2="\(h)" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stop-color="\(t.bgStart)"/>
          <stop offset="100%" stop-color="\(t.bgEnd)"/>
        </linearGradient>
    \(photoCleanerIconDefs(prefix: prefix))
      </defs>
      <g clip-path="url(#clip-\(prefix))">
        <rect width="\(w)" height="\(h)" fill="\(rightTint)"/>
        <rect width="\(splitX)" height="\(h)" fill="url(#bg-\(prefix))"/>
        <line x1="\(splitX).5" y1="0" x2="\(splitX).5" y2="\(h)" stroke="\(t.divider)"/>
      </g>
      <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="6" stroke="\(t.border)"/>
    \(photoCleanerIconGroup(x: 7, y: 5, size: 18, radius: 4.5, prefix: prefix, theme: t))
    \(appName.svg)
    \(ctaText.svg)
    \(arrowPath(x: arrowX, yBottom: 17.3, color: ctaColor))
    </svg>
    """
}

// 6. PhotoCleaner Wide App Store Card (448 x 68) — Restrained Blueprint Style
func makePhotoCleanerCard(_ t: BadgeTheme) -> String {
    let w = 448, h = 68
    let ctaText = t.name == "dark" ? "#34D399" : "#059669"
    let ctaBg = t.name == "dark" ? "#064E3B" : "#ECFDF5"
    let ctaBorder = t.name == "dark" ? "#10B981" : "#6EE7B7"
    let gridStroke = t.name == "dark" ? "#34D399" : "#059669"
    let gridOpacity = t.name == "dark" ? "0.05" : "0.045"
    let subtitleColor = t.name == "dark" ? "#A3B3C6" : "#64748B"
    let prefix = "pc-card-\(t.name)"

    let title = outlineRuns([
        (TextRun("PhotoCleaner", family: .sans, size: 16.5, weight: .bold, tracking: -0.35, fill: t.primaryText), 0),
        (TextRun("·", family: .mono, size: 10.5, weight: .medium, fill: t.secondaryText), 7),
        (TextRun("by bitsbyteslab", family: .mono, size: 10, weight: .medium, fill: t.secondaryText), 6),
    ], x: 66, baselineY: 32)
    let subtitle = outlineRun(TextRun("Offline iOS Photo Cleaner & 4K Slimmer", family: .mono, size: 10.2, weight: .regular, fill: subtitleColor), x: 66, baselineY: 49.8)

    let ctaLabelW = measureRun(TextRun("App Store", family: .mono, size: 11, weight: .semibold, fill: ctaText))
    let ctaInnerW = ctaLabelW + 6.5 + 6.5
    let ctaBoxW: CGFloat = 98
    let ctaBoxX: CGFloat = CGFloat(w) - 14 - ctaBoxW
    let ctaTextX = ctaBoxX + (ctaBoxW - ctaInnerW) / 2
    let ctaLabel = outlineRun(TextRun("App Store", family: .mono, size: 11, weight: .semibold, fill: ctaText), x: ctaTextX, baselineY: 37.8)

    return """
    <svg xmlns="http://www.w3.org/2000/svg" width="\(w)" height="\(h)" viewBox="0 0 \(w) \(h)" fill="none" role="img" aria-label="Download PhotoCleaner for iOS on the App Store — by bitsbyteslab">
      <title>PhotoCleaner — Offline iOS Photo Cleaner &amp; 4K Slimmer · App Store</title>
      <defs>
        <clipPath id="clip-\(prefix)">
          <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="10"/>
        </clipPath>
        <linearGradient id="bg-\(prefix)" x1="0" y1="0" x2="\(w)" y2="\(h)" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stop-color="\(t.bgStart)"/>
          <stop offset="100%" stop-color="\(t.bgEnd)"/>
        </linearGradient>
        <pattern id="grid-\(prefix)" width="16" height="16" patternUnits="userSpaceOnUse">
          <path d="M 16 0 L 0 0 0 16" fill="none" stroke="\(gridStroke)" stroke-opacity="\(gridOpacity)" stroke-width="1"/>
        </pattern>
    \(photoCleanerIconDefs(prefix: prefix))
      </defs>
      <g clip-path="url(#clip-\(prefix))">
        <rect width="\(w)" height="\(h)" fill="url(#bg-\(prefix))"/>
        <rect width="\(w)" height="\(h)" fill="url(#grid-\(prefix))"/>
      </g>
      <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="10" stroke="\(t.border)"/>
    \(photoCleanerIconGroup(x: 14, y: 14, size: 40, radius: 9.5, prefix: prefix, theme: t))
    \(title.svg)
    \(subtitle.svg)
      <rect x="\(fmt(ctaBoxX))" y="20" width="\(fmt(ctaBoxW))" height="28" rx="6" fill="\(ctaBg)" fill-opacity="\(t.name == "dark" ? "0.52" : "1")" stroke="\(ctaBorder)" stroke-opacity="0.58"/>
    \(ctaLabel.svg)
    \(arrowPath(x: ctaTextX + ctaLabel.width + 6.5, yBottom: 37.3, color: ctaText))
    </svg>
    """
}

// Pure-vector Espresso AppIcon (obsidian squircle + 45-deg violet-coral-amber optical orb).
func espressoIconDefs(prefix: String) -> String {
    """
        <linearGradient id="\(prefix)-orb" x1="15%" y1="85%" x2="85%" y2="15%">
          <stop offset="0%" stop-color="#6F35AA"/>
          <stop offset="30%" stop-color="#7635A6"/>
          <stop offset="48%" stop-color="#96418D"/>
          <stop offset="60%" stop-color="#C76468"/>
          <stop offset="74%" stop-color="#F09B39"/>
          <stop offset="90%" stop-color="#FECE15"/>
          <stop offset="100%" stop-color="#FFD70B"/>
        </linearGradient>
    """
}

func espressoIconGroup(x: Double, y: Double, size: Double, radius: Double, prefix: String, theme: BadgeTheme) -> String {
    let f = { (v: Double) in String(format: "%.4f", v) }
    let cx = x + size / 2.0
    let cy = y + size / 2.0
    let r = size * 0.305
    let rimColor = theme.name == "dark" ? "#FFFFFF" : "#0F172A"
    let rimOpacity = theme.name == "dark" ? "0.22" : "0.12"
    return """
      <g>
        <rect x="\(f(x))" y="\(f(y))" width="\(f(size))" height="\(f(size))" rx="\(f(radius))" fill="#050507"/>
        <circle cx="\(f(cx))" cy="\(f(cy))" r="\(f(r))" fill="url(#\(prefix)-orb)"/>
        <rect x="\(f(x + 0.35))" y="\(f(y + 0.35))" width="\(f(size - 0.7))" height="\(f(size - 0.7))" rx="\(f(max(1.0, radius - 0.35)))" stroke="\(rimColor)" stroke-opacity="\(rimOpacity)" stroke-width="0.7"/>
      </g>
    """
}

// 7. Espresso Inline App Store Pill: [Orb] Espresso | iOS · App Store ↗ (28px tall)
func makeEspressoPill(_ t: BadgeTheme) -> String {
    let h = 28
    let ctaColor = t.name == "dark" ? "#FBBF24" : "#B45309"
    let rightTint = t.name == "dark" ? "#1C160C" : "#FEFBF3"
    let prefix = "esp-pill-\(t.name)"

    let appName = outlineRun(TextRun("Espresso", family: .sans, size: 12.5, weight: .bold, tracking: -0.25, fill: t.primaryText), x: 30.5, baselineY: 18.4)
    let splitX = Int((30.5 + appName.width + 11).rounded())
    let rightStart = CGFloat(splitX) + 11
    let ctaText = outlineRuns([
        (TextRun("iOS", family: .mono, size: 10.5, weight: .medium, fill: t.secondaryText), 0),
        (TextRun("·", family: .mono, size: 10.5, weight: .medium, fill: t.secondaryText), 4),
        (TextRun("App Store", family: .mono, size: 11, weight: .semibold, fill: ctaColor), 4.5),
    ], x: rightStart, baselineY: 17.8)
    let arrowX = rightStart + ctaText.totalWidth + 7
    let w = Int((arrowX + 6.5 + 11.5).rounded())

    return """
    <svg xmlns="http://www.w3.org/2000/svg" width="\(w)" height="\(h)" viewBox="0 0 \(w) \(h)" fill="none" role="img" aria-label="Download Espresso for iOS on the App Store">
      <title>Espresso — Download True Color Film Camera for iOS on the App Store</title>
      <defs>
        <clipPath id="clip-\(prefix)">
          <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="6"/>
        </clipPath>
        <linearGradient id="bg-\(prefix)" x1="0" y1="0" x2="0" y2="\(h)" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stop-color="\(t.bgStart)"/>
          <stop offset="100%" stop-color="\(t.bgEnd)"/>
        </linearGradient>
    \(espressoIconDefs(prefix: prefix))
      </defs>
      <g clip-path="url(#clip-\(prefix))">
        <rect width="\(w)" height="\(h)" fill="\(rightTint)"/>
        <rect width="\(splitX)" height="\(h)" fill="url(#bg-\(prefix))"/>
        <line x1="\(splitX).5" y1="0" x2="\(splitX).5" y2="\(h)" stroke="\(t.divider)"/>
      </g>
      <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="6" stroke="\(t.border)"/>
    \(espressoIconGroup(x: 7, y: 5, size: 18, radius: 4.5, prefix: prefix, theme: t))
    \(appName.svg)
    \(ctaText.svg)
    \(arrowPath(x: arrowX, yBottom: 17.3, color: ctaColor))
    </svg>
    """
}

// 8. Espresso Wide App Store Card (448 x 68) — Restrained Blueprint Style
func makeEspressoCard(_ t: BadgeTheme) -> String {
    let w = 448, h = 68
    let ctaText = t.name == "dark" ? "#FBBF24" : "#B45309"
    let ctaBg = t.name == "dark" ? "#451A03" : "#FFFBEB"
    let ctaBorder = t.name == "dark" ? "#D97706" : "#FCD34D"
    let gridStroke = t.name == "dark" ? "#FBBF24" : "#D97706"
    let gridOpacity = t.name == "dark" ? "0.045" : "0.045"
    let subtitleColor = t.name == "dark" ? "#A3B3C6" : "#64748B"
    let prefix = "esp-card-\(t.name)"

    let title = outlineRuns([
        (TextRun("Espresso", family: .sans, size: 16.5, weight: .bold, tracking: -0.35, fill: t.primaryText), 0),
        (TextRun("·", family: .mono, size: 10.5, weight: .medium, fill: t.secondaryText), 7),
        (TextRun("by bitsbyteslab", family: .mono, size: 10, weight: .medium, fill: t.secondaryText), 6),
    ], x: 66, baselineY: 32)
    let subtitle = outlineRun(TextRun("iOS Metal 3D LUT Film Camera & Bayer RAW", family: .mono, size: 10, weight: .regular, fill: subtitleColor), x: 66, baselineY: 49.8)

    let ctaLabelW = measureRun(TextRun("App Store", family: .mono, size: 11, weight: .semibold, fill: ctaText))
    let ctaInnerW = ctaLabelW + 6.5 + 6.5
    let ctaBoxW: CGFloat = 98
    let ctaBoxX: CGFloat = CGFloat(w) - 14 - ctaBoxW
    let ctaTextX = ctaBoxX + (ctaBoxW - ctaInnerW) / 2
    let ctaLabel = outlineRun(TextRun("App Store", family: .mono, size: 11, weight: .semibold, fill: ctaText), x: ctaTextX, baselineY: 37.8)

    return """
    <svg xmlns="http://www.w3.org/2000/svg" width="\(w)" height="\(h)" viewBox="0 0 \(w) \(h)" fill="none" role="img" aria-label="Download Espresso for iOS on the App Store — by bitsbyteslab">
      <title>Espresso — iOS Metal 3D LUT Film Camera &amp; Bayer RAW · App Store</title>
      <defs>
        <clipPath id="clip-\(prefix)">
          <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="10"/>
        </clipPath>
        <linearGradient id="bg-\(prefix)" x1="0" y1="0" x2="\(w)" y2="\(h)" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stop-color="\(t.bgStart)"/>
          <stop offset="100%" stop-color="\(t.bgEnd)"/>
        </linearGradient>
        <pattern id="grid-\(prefix)" width="16" height="16" patternUnits="userSpaceOnUse">
          <path d="M 16 0 L 0 0 0 16" fill="none" stroke="\(gridStroke)" stroke-opacity="\(gridOpacity)" stroke-width="1"/>
        </pattern>
    \(espressoIconDefs(prefix: prefix))
      </defs>
      <g clip-path="url(#clip-\(prefix))">
        <rect width="\(w)" height="\(h)" fill="url(#bg-\(prefix))"/>
        <rect width="\(w)" height="\(h)" fill="url(#grid-\(prefix))"/>
      </g>
      <rect x="0.5" y="0.5" width="\(w - 1)" height="\(h - 1)" rx="10" stroke="\(t.border)"/>
    \(espressoIconGroup(x: 14, y: 14, size: 40, radius: 9.5, prefix: prefix, theme: t))
    \(title.svg)
    \(subtitle.svg)
      <rect x="\(fmt(ctaBoxX))" y="20" width="\(fmt(ctaBoxW))" height="28" rx="6" fill="\(ctaBg)" fill-opacity="\(t.name == "dark" ? "0.52" : "1")" stroke="\(ctaBorder)" stroke-opacity="0.58"/>
    \(ctaLabel.svg)
    \(arrowPath(x: ctaTextX + ctaLabel.width + 6.5, yBottom: 37.3, color: ctaText))
    </svg>
    """
}

func main() throws {
    let cwd = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
    let outDir = cwd.appendingPathComponent("public/badges", isDirectory: true)
    try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

    for theme in [BadgeTheme.dark, BadgeTheme.light] {
        try makeBrandPill(theme).write(to: outDir.appendingPathComponent("brand-\(theme.name).svg"), atomically: true, encoding: .utf8)
        try makeHomepagePill(theme).write(to: outDir.appendingPathComponent("homepage-\(theme.name).svg"), atomically: true, encoding: .utf8)
        try makeBuiltByPill(theme).write(to: outDir.appendingPathComponent("by-\(theme.name).svg"), atomically: true, encoding: .utf8)
        try makeBrandCard(theme).write(to: outDir.appendingPathComponent("card-\(theme.name).svg"), atomically: true, encoding: .utf8)
        try makePhotoCleanerPill(theme).write(to: outDir.appendingPathComponent("photocleaner-\(theme.name).svg"), atomically: true, encoding: .utf8)
        try makePhotoCleanerCard(theme).write(to: outDir.appendingPathComponent("photocleaner-card-\(theme.name).svg"), atomically: true, encoding: .utf8)
        try makeEspressoPill(theme).write(to: outDir.appendingPathComponent("espresso-\(theme.name).svg"), atomically: true, encoding: .utf8)
        try makeEspressoCard(theme).write(to: outDir.appendingPathComponent("espresso-card-\(theme.name).svg"), atomically: true, encoding: .utf8)
    }

    print("Generated 16 outlined-vector README SVG badges in \(outDir.path)")
}

try main()
