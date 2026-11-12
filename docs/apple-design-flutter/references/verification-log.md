# Verification log

Snapshot of 2026-11-11. Three kinds of evidence were used:

- **Agent read**: a browser-capable agent opened Apple's HIG Accessibility, Typography, and Layout pages and Flutter's `MediaQueryData` page and reported exact values.
- **Search**: Flutter docs/API pages and Apple pages seen through search excerpts (partial reads).
- **Memory**: everything else.

The project's own `flutter analyze` and api.flutter.dev always win over this file.

## Confirmed by reading the page

| Claim | Where |
|---|---|
| Default control size 44 x 44 pt, absolute minimum 28 x 28 pt (iOS/iPadOS) | HIG Accessibility |
| Spacing between targets: about 12 pt with a bezel/border, about 24 pt without | HIG Accessibility |
| Text contrast: 4.5:1 up to 17 pt (any weight); 3:1 for 18 pt and above and for bold text | HIG Accessibility |
| Provide a higher-contrast scheme when Increase Contrast is on and defaults do not meet minimums | HIG Accessibility |
| Reduce Motion: reduce automatic/repeating animation, zoom, scale, peripheral movement; use fades instead of translations; avoid animating blur | HIG Accessibility |
| Pair haptics with audio cues for people who cannot perceive sound | HIG Accessibility |
| Dynamic Type: accommodate larger sizes, avoid truncation, test Larger Accessibility Text Sizes | HIG Typography |
| Default text size 17 pt, minimum 11 pt | HIG Typography |
| Full text style table with sizes and leading at Large: 34/41, 28/34, 22/28, 20/25, 17/22 (Headline semibold), 17/22, 16/21, 15/20, 13/18, 12/16, 11/13. Full tables for xSmall to xxxLarge and AX1 to AX5 exist | HIG Typography |
| Safe area definition; respect system-defined safe areas, margins, guides | HIG Layout |
| Liquid Glass recommended for control appearance instead of solid or semitransparent backgrounds under controls | HIG Layout (partial) |
| `textScaleFactor` deprecated (after Flutter 3.12) in favor of `textScaler`; `platformBrightness` exists | api.flutter.dev MediaQueryData |
| `MediaQueryData` has no Reduce Transparency property | api.flutter.dev MediaQueryData |

## Confirmed by reading the page, round 2 (Buttons, Tab bars, Lists and tables)

| Claim | Where |
|---|---|
| "Keep the number of prominent buttons to one or two per view" | HIG Buttons |
| Label: "consider starting the label with a verb" (example "Add to Cart"); a soft recommendation | HIG Buttons |
| Custom buttons: always include a press state | HIG Buttons |
| Destructive role: system red; do not give a destructive action the primary role | HIG Buttons |
| Button hit region at least 44 x 44 pt (60 x 60 on visionOS) | HIG Buttons |
| Tab bars: no universal maximum; fewer tabs are easier; "five or fewer" is the default list for a customizable tab bar on iPadOS | HIG Tab bars |
| Tab bars: include a label (one word if possible); icon above label in compact views, beside it in regular views; prefer filled symbols | HIG Tab bars |
| iOS 26 tab bar: floats over content with a Liquid Glass background; minimizes with an attached accessory; dedicated search tab | HIG Tab bars |
| Lists: `grouped` style has headers, footers, extra space between groups; disclosure indicator for hierarchy, info button for details | HIG Lists and tables |

## Confirmed through search (partial reads)

| Claim | Source |
|---|---|
| `CupertinoButton` default minimum size is 44 pt; `pressedOpacity` default 0.4; `minSize` deprecated (after 3.28) in favor of `minimumSize` | api.flutter.dev |
| `showCupertinoSheet` and `CupertinoSheetRoute`; `pageBuilder` deprecated for `scrollableBuilder`; `popSheet`, `useNestedNavigation`, `enableDrag` | api.flutter.dev, docs.flutter.dev |
| `RoundedSuperellipseBorder` exists | api.flutter.dev |
| `MediaQuery.disableAnimationsOf`, `highContrastOf`, `boldTextOf`, `textScalerOf` exist | api.flutter.dev, community docs |
| `material_ui` / `cupertino_ui` standalone packages 1.0 starting with Flutter 3.47; old imports still compile for now | docs.flutter.dev, flutter.dev blog |
| 4.5:1 minimum and 7:1 target for custom colors, especially small text, in all appearances; test Dark Mode with Increase Contrast and Reduce Transparency | HIG Dark Mode page excerpt, App Store Connect accessibility help |
| 3:1 for non-text contrast | App Store Connect accessibility help |
| No official Liquid Glass widgets in Flutter as of mid-2026 (issue #170310 open) | GitHub |

## Corrections made because of verification

- 7:1 contrast was presented as "dark mode small text" in the blog post. The Accessibility page does not mention 7:1; the Dark Mode page gives 7:1 as a target for custom colors. Presented as a target, not a requirement.
- Spacing between targets was "about 8 pt" in an earlier draft. Apple says about 12 pt (bordered) and 24 pt (no border).
- 44 pt was presented as "the minimum". Apple lists 44 pt as the default control size and 28 pt as the absolute minimum. The skill still designs for 44.
- Contrast was simplified to "4.5:1 for everything". Apple's Accessibility table allows 3:1 for 18 pt+ and bold text. The skill keeps 4.5:1 as the safe default.
- Footnote leading is now confirmed (18).
- "3 to 5 tabs" was presented as an Apple rule. Apple sets no fixed maximum for iOS; "five or fewer" refers to the default list of a customizable tab bar on iPadOS. Now stated as a convention.
- "Labels start with a verb" is softer than the blog post suggested: Apple says "consider".
- "Rows at least 44 pt" and "separator position" are NOT published on the Lists and tables page. The 44 pt row is an inference from the button hit-region rule. The page also does not name plain or inset grouped styles.
- Reduce Transparency: no Flutter flag exists (confirmed). Apple's Accessibility page does not mention it, but Apple's Dark Mode and App Store Connect pages do.
- Earlier drafts did not mention the deprecated `minSize` / `pageBuilder`, or the Material/Cupertino package split.

## Still unverified

Apple pages not yet read: Navigation bars, Sidebars, Materials (Liquid Glass restrictions, contrast, corner concentricity), Sheets, Action sheets, Alerts, Text fields, Search fields, Motion, Playing haptics, Color, Dark Mode (full), VoiceOver, What's new in iOS 26 (Lote 1 report could not reach Navigation bars, Sidebars, or Materials; Lotes 2, 3, 4 not run yet). So these remain **unconfirmed**: 16 pt margins, corner radius ranges, motion durations, sheet behavior details, large-title and back-button behavior, everything about sidebars, Liquid Glass restrictions, and component changes specific to iOS 26 other than the tab bar. Also not published on pages read: button style names (filled/tinted/plain), list row height, separator position, `plain`/`inset grouped` list style names.

Flutter items not yet read on their own pages: `CupertinoListTile.notched`, `CupertinoListSection.insetGrouped`, `CupertinoFormSection.insetGrouped`, `CupertinoFormRow`, `CupertinoSlidingSegmentedControl`, `CupertinoSearchTextField`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, the platform-dispatcher test values for text scale and brightness, and the Flutter version in which each API appeared or was deprecated. Two list pages failed to load ("Failed to fetch content").

Other: `highContrast` being iOS-only is unconfirmed (the `MediaQueryData` page does not say so; a third-party skill claimed it). Third-party Liquid Glass packages were not code-reviewed. Haptic and animation-duration guidance is convention.
