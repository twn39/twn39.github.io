# SymMath — Symbolic Calculator

> Native Apple Computer Algebra System powered by Swift-C++ interop, SymEngine & LaTeX typesetting

- Language: en (Alternate: https://bitsbyteslab.com/apps/symmath.md)
- Canonical URL: https://bitsbyteslab.com/en/apps/symmath/
- App Store: https://apps.apple.com/us/app/symmath-symbolic-calculator/id6765642699
- Platform: iOS & macOS | Version: v1.2.3 | Bundle ID: com.curry.tang.SymMath
- Core Stack: Swift/C++ Interop · SymEngine · SwiftTexMath

---

## Overview & Capabilities

Brings exact symbolic computation to iOS and macOS via SymEngineKit—solving exact polynomial roots, partial derivatives (∂/∂x), algebraic expansions, and interactive function plots rendered in true Latin Modern LaTeX.

- Uses native Swift C++ interoperability (.interoperabilityMode(.Cxx)) over the C++ symengine CAS core
- Publication-grade live LaTeX rendering via SwiftTexMath paired with a custom mathematical ribbon keyboard
- Interactive auto-scaling function curve plotter powered by Swift Charts plus snapshot-tested UI stability

## Architecture Spec · Technical Profile

- **C++ Bridge**: Native Swift C++ Interop (.interoperabilityMode(.Cxx))
- **CAS Kernel**: SymEngineKit (Exact Symbolic Roots, Calculus & Matrices)
- **Typesetting & Plot**: SwiftTexMath (Latin Modern LaTeX) + Swift Charts

## Frequently Asked Questions

### Which platforms and CAS engine does SymMath use?

SymMath runs natively on iOS and macOS, bridging directly to the C++ SymEngine CAS core via Swift C++ interoperability (.interoperabilityMode(.Cxx)).

### What symbolic math and plotting features are included?

It handles exact radical and trigonometric simplification, partial derivatives, polynomial roots, and matrix operations alongside live Latin Modern LaTeX rendering (SwiftTexMath) and Swift Charts function plotting.

## Support & Privacy · App Store Compliance

For troubleshooting, feature requests, or privacy inquiries, please reach out via the developer GitHub profile or consult the official App Privacy label on the Apple App Store product page.
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/us/app/symmath-symbolic-calculator/id6765642699
