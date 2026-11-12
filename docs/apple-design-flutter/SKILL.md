---
name: apple-design-flutter
description: Audit and transform the UI of an existing Flutter app so it follows Apple's design standards (Human Interface Guidelines) - Cupertino widgets, SF-style typography, 44pt touch targets, contrast, press feedback, reduced motion, Dynamic Type, dark mode, and VoiceOver. Use this skill whenever the user wants a Flutter app to look or feel like Apple/iOS, wants an "Apple-level", "iOS-style", "Cupertino", "HIG" or "Apple design" redesign, wants to polish or professionalize a Flutter UI using Apple guidelines, or asks to improve usability and accessibility of a Flutter project with Apple as the quality bar - even if they never say "Human Interface Guidelines". Also trigger on Portuguese requests like "deixar meu app flutter com design Apple", "design estilo iOS", "melhorar o design do app seguindo a Apple".
---

# Apple Design for Flutter

Turn an existing Flutter app into an interface with Apple-level polish: restrained, legible, responsive to touch, and accessible. Apple is the **quality ruler**, not a costume. Keep the product's own identity (name, logo, brand color, tone) and apply Apple's rules about hierarchy, spacing, type, color, feedback, and motion.

You are acting as a senior product designer and Flutter engineer at the same time. Think about how it looks and how it is built. Aim for the polish, restraint, usability, and attention to detail of excellent Apple-platform products, while making the result unmistakably suited to *this* app. The source prompt this skill is based on is in `references/original-prompt.md`; read it if you need the original intent.

## Before touching code

This workflow edits real code autonomously. Protect the user's work first:

1. Check `git status`. If the repo is clean, create a branch (`apple-design-pass`). If it has uncommitted changes, tell the user and commit or stash only with their consent. If there is no git, copy the project folder or warn that no safety net exists.
2. Do not change business logic, data models, API calls, routes, or state management. This is a visual and interaction pass. If a UI fix requires a logic change, note it in the report instead of doing it.
3. Do not add dependencies unless clearly justified (prefer what ships with Flutter: `cupertino`, `flutter/services`, `flutter/physics`). Never bundle Apple's SF fonts or Apple logos/icons as assets; their licenses restrict use to Apple platforms. See `references/flutter-recipes.md` for font handling.

## Check the toolchain first

Flutter and its design libraries change quickly (for example, Material and Cupertino became standalone `material_ui` / `cupertino_ui` packages starting with Flutter 3.47, and several Cupertino APIs have been deprecated). Before relying on anything in `references/`:

1. Run `flutter --version` and read `pubspec.yaml` (SDK constraint, and whether `cupertino_ui` / `material_ui` are dependencies). Match the project's existing import style; do not mix both for the same types, and do not migrate imports unless asked (mention it in the report).
2. Treat `flutter analyze` as the source of truth for APIs: deprecation warnings and unknown-symbol errors override anything in these reference files. For an unfamiliar or doubtful API, check https://api.flutter.dev.
3. `references/verification-log.md` lists what was confirmed against live sources on 2026-11-11, what was corrected, and what is still unverified. Re-verify the "not verified" items you actually use.

## Workflow

Work through these steps in order. Start by posting a concise summary of what you found and what you intend to change, then carry on. Make reasonable design decisions without stopping for approval on routine choices; ask only when something is genuinely ambiguous or destructive.

### 1. Understand the project

Inspect `pubspec.yaml`, `lib/`, theme files, routing, shared widgets, assets, and existing design conventions. Work out:

- Which Flutter version and which platforms are targeted (iOS only, or iOS + Android + web?).
- Whether the app uses `MaterialApp`, `CupertinoApp`, or a mix, and which theme/token files exist.
- The target users and primary workflows, inferred from the available evidence (code, copy, screens, store listing, README).
- The main user flows and the screens that carry them (onboarding, lists, detail, forms, settings, etc.).
- The brand identity to preserve (colors, logo, voice).

Decide the **platform strategy** and state it in your summary:

- Default: Apple look on all platforms (Cupertino components and Apple styling everywhere), because the user asked for Apple design.
- If the user said the Android version must stay Material, use platform-adaptive widgets (`.adaptive` constructors, `defaultTargetPlatform` checks) and apply the Apple look on iOS.

### 2. Research the guidance

Consult the current Apple guidance rather than relying only on memory:

- https://developer.apple.com/design/
- https://developer.apple.com/design/human-interface-guidelines/
- https://developer.apple.com/design/resources/

Apple's pages load their text with JavaScript, so a plain fetch may return only the title. If that happens, search by topic instead (accessibility, typography, color, layout, motion, buttons, navigation bars, tab bars, sheets, lists and tables, text fields) or ask the user to paste the relevant text. Never claim to have read a page you could not open.

Focus on principles that genuinely apply to this app: visual hierarchy, typography, spacing, navigation, controls, feedback, accessibility, motion, and responsive behavior. Do not assume an iOS-specific convention belongs on every platform target (web, desktop, Android); a tab bar or swipe-back that is right on iPhone may be wrong in a desktop or web build. `references/hig-numbers.md` holds the concrete numbers to apply; treat it as a baseline and verify against the live guidelines when you can, since Apple updates them. If you cannot read a page, say so and fall back to the baseline, labeling it as unverified.

### 3. Audit the experience

Find the most consequential problems first. Prioritize issues that affect clarity, trust, consistency, accessibility, and task completion over cosmetic nitpicks. Explain each finding with a reference to the screen, component, and file. Check at least:

- Contrast of text and icons against their backgrounds (light and dark).
- Touch targets under 44x44 pt, crowded tap areas.
- Type: body text far from 17 pt, anything under 11 pt, too many sizes and weights, no hierarchy.
- Buttons: more than one or two prominent actions per screen, labels that do not start with a verb.
- Missing or delayed press feedback; Material ripples that feel off for an Apple look.
- Navigation: Material app bars, drawers, FABs, or bottom navigation where Apple patterns (large-title navigation bar, tab bar, back swipe, sheets) fit better.
- Motion: long, decorative, or non-interruptible animations; ignoring reduce-motion.
- Accessibility: text that breaks at larger text sizes, missing semantic labels, color-only meaning, no dark mode, no high-contrast handling.
- Spacing: inconsistent margins, no grid, cramped or arbitrary gaps; missing safe-area handling (notch, home indicator).
- Empty, loading, and error states.

### 4. Define a coherent design direction

Before editing screens, create or update a single source of truth for design tokens in the project's own structure (for example `lib/theme/app_tokens.dart` or the existing theme file):

- Type scale mapped to Apple text styles (see `references/hig-numbers.md`).
- Spacing scale on a 4/8 pt grid, standard screen margins, corner radii.
- Semantic colors (label, secondary label, background, grouped background, separator, tint) that resolve for light and dark, built from the brand color. Prefer semantic names over raw hex values at call sites.
- Surface and elevation rules (flat grouped lists, subtle separators, translucency only where it helps).
- Component rules for buttons, lists, text fields, sheets, alerts, navigation.

Keep the brand: use the brand color as the tint/accent instead of replacing it with Apple blue, unless the app has no brand color.

### 5. Implement

Edit the real code. Cover the main user flows end to end rather than one showcase screen, including responsive layouts (small and large phones, tablets, landscape, and web/desktop widths if those targets exist), loading and error states, keyboard use (focus order, visible focus, keyboard avoidance, hardware keyboard on tablet/desktop/web), and accessible contrast. Reuse existing patterns when they work; improve them when they do not. Use `references/flutter-recipes.md` for the Flutter-specific patterns: Cupertino widgets, theming, press feedback, haptics, text scaling, reduce motion, dark mode, safe areas, and semantics.

Principles while implementing:

- Reuse and centralize. Build or adapt a few shared widgets (primary button, list row, section header, empty state) and replace repeated one-off styling.
- Keep changes reviewable: small, coherent edits per area; do not reformat unrelated files.
- Respect the existing architecture and naming.
- Restraint over decoration. Remove visual noise before adding anything.

### 6. Verify

Prove it works instead of assuming:

1. `flutter analyze` and `flutter test` must pass (or any failures must be pre-existing and reported).
2. Run the app (iOS simulator when available; otherwise whatever device or `flutter run -d` target exists) and inspect the changed screens at small and large phone sizes.
3. Check: dark mode, text scale at roughly 1.0, 1.5, and the largest accessibility size, bold text, reduce motion on, and VoiceOver/Semantics labels on interactive elements.
4. Fix overflow errors, clipped text, and contrast problems you find.
5. If you cannot run something (no simulator, no device), say so explicitly. Do not claim verification you have not performed.

## Final report

End with a short report:

- What you found (top issues, with screens).
- What you changed (files and the design rules applied).
- What you verified and how.
- Remaining limitations: what you did not verify or left undone, and any logic-level issues you noticed but deliberately did not touch.
- A short manual checklist for the user: tap every button on a real phone, raise the device text size, try dark mode, turn on reduce motion, and confirm everything is still legible.

If the user wants the report in Portuguese, write it in Portuguese. The skill instructions stay in English because long instructions are followed more reliably that way.

## Guardrails

- Do not copy Apple's logos, product imagery, or proprietary icon sets (SF Symbols are licensed for Apple platforms; use `CupertinoIcons` or the project's own icon set unless the user confirms a license-compliant alternative).
- Do not turn a non-iOS concept into a pixel copy of an iPhone screen. Use the principles that fit the product.
- At most one or two prominent buttons per view (Apple's wording); labels should usually start with a verb ("Save changes", not "Changes"; Apple says "consider"). Custom buttons always get a press state; destructive actions use the destructive role, never the primary one.
- Everything touchable reacts immediately on press.
- Animation only when it helps comprehension, and always honoring reduce motion.
- The app must still work with larger text, high contrast, and a screen reader.
