#!/usr/bin/env swift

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
    let tickColor: String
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
        tickColor: "#60A5FA",
        tileTop: "#152036",
        tileBottom: "#0B1120",
        tileRim: "#FFFFFF",
        tileRimOpacity: "0.14"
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
        tickColor: "#2563EB",
        tileTop: "#152036",
        tileBottom: "#0B1120",
        tileRim: "#0F172A",
        tileRimOpacity: "0.10"
    )
}

let sansFont = "-apple-system, BlinkMacSystemFont, 'Segoe UI', Helvetica, Arial, sans-serif"
let monoFont = "ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace"

// Renders the Variant D mark positioned at (x, y) with target pixel height.
func markGroup(x: Double, y: Double, height: Double, baseFill: String, accentFill: String) -> String {
    // Micro mark bbox: x=[12.6, 52.6] (w=40), y=[9.6, 53.6] (h=44)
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

// 1. Compact Brand Pill: [B] bitsbyteslab (116 x 28)
func makeBrandPill(_ t: BadgeTheme) -> String {
    let w = 116, h = 28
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
    \(markGroup(x: 10, y: 6.5, height: 15, baseFill: t.markBase, accentFill: t.accent))
      <text x="29" y="18.5" font-family="\(sansFont)" font-size="13" letter-spacing="-0.3" text-rendering="geometricPrecision"><tspan font-weight="700" fill="\(t.primaryText)">bitsbytes</tspan><tspan font-weight="500" fill="\(t.secondaryText)">lab</tspan></text>
    </svg>
    """
}

// 2. Homepage Split Pill: [B] homepage | bitsbyteslab.com ↗ (248 x 28)
func makeHomepagePill(_ t: BadgeTheme) -> String {
    let w = 248, h = 28, splitX = 94
    let rightText = t.name == "dark" ? "#60A5FA" : "#2563EB"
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
      <text x="27" y="18" font-family="\(monoFont)" font-size="11" font-weight="500" fill="\(t.labelText)" text-rendering="geometricPrecision">homepage</text>
      <text x="106" y="18" font-family="\(monoFont)" font-size="11.5" font-weight="600" fill="\(rightText)" text-rendering="geometricPrecision">bitsbyteslab.com</text>
      <path d="M 229.5 17.5 L 236 11 M 231 11 H 236 V 16" stroke="\(rightText)" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
    </svg>
    """
}

// 3. Built-by Attribution Split Pill: [B] built by | bitsbyteslab (186 x 28)
func makeBuiltByPill(_ t: BadgeTheme) -> String {
    let w = 186, h = 28, splitX = 88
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
      <text x="27" y="18" font-family="\(monoFont)" font-size="11" font-weight="500" fill="\(t.labelText)" text-rendering="geometricPrecision">built by</text>
      <text x="99" y="18.5" font-family="\(sansFont)" font-size="13" letter-spacing="-0.3" text-rendering="geometricPrecision"><tspan font-weight="700" fill="\(t.primaryText)">bitsbytes</tspan><tspan font-weight="500" fill="\(t.secondaryText)">lab</tspan></text>
    </svg>
    """
}

// 4. Wide Architectural Brand & Homepage Card (448 x 68) for README header / footer
func makeBrandCard(_ t: BadgeTheme) -> String {
    let w = 448, h = 68
    let ctaText = t.name == "dark" ? "#60A5FA" : "#2563EB"
    let gridStroke = t.name == "dark" ? "#60A5FA" : "#2563EB"
    let gridOpacity = t.name == "dark" ? "0.06" : "0.05"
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
      <!-- App icon tile -->
      <rect x="14" y="14" width="40" height="40" rx="9.5" fill="url(#tile-card-\(t.name))"/>
      <rect x="14.5" y="14.5" width="39" height="39" rx="9" stroke="\(t.tileRim)" stroke-opacity="\(t.tileRimOpacity)"/>
    \(markGroup(x: 23.2, y: 21.6, height: 24.8, baseFill: "#F8FAFC", accentFill: "#3B82F6"))
      <!-- Brand wordmark & homepage subtitle -->
      <text x="66" y="33" font-family="\(sansFont)" font-size="17" letter-spacing="-0.4" text-rendering="geometricPrecision"><tspan font-weight="700" fill="\(t.primaryText)">bitsbytes</tspan><tspan font-weight="500" fill="\(t.secondaryText)">lab</tspan></text>
      <text x="66" y="50" font-family="\(monoFont)" font-size="10.5" fill="\(t.secondaryText)" text-rendering="geometricPrecision">bitsbyteslab.com · Indie Dev &amp; Open Source</text>
      <!-- Right CTA Pill -->
      <rect x="360" y="20" width="74" height="28" rx="6" fill="\(t.accentSoftBg)" stroke="\(t.accentBorder)" stroke-opacity="0.55"/>
      <text x="373" y="38" font-family="\(monoFont)" font-size="11" font-weight="600" fill="\(ctaText)" text-rendering="geometricPrecision">Visit</text>
      <path d="M 413.5 37.5 L 420 31 M 415 31 H 420 V 36" stroke="\(ctaText)" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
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
    }

    print("Generated 8 README SVG badges in \(outDir.path)")
}

try main()
