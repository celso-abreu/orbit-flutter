# Apple HIG: concrete numbers and rules

Baseline values to apply. Verify against https://developer.apple.com/design/human-interface-guidelines/ when you can, because Apple revises these. Units are points (pt), which map 1:1 to Flutter logical pixels.

Status tags: items marked **[read]** were read directly on Apple's HIG pages (Accessibility, Typography, Layout, Buttons, Tab bars, Lists and tables) on 2026-11-11. Items marked **[unconfirmed]** come from the source blog post or general practice and were not found on an Apple page I could read. Untagged items are conventions; see `verification-log.md`.

## Contents
- Accessibility basics
- Touch and layout
- Typography
- Color
- Buttons and actions
- Navigation and containers
- Feedback and motion
- Content and copy

## Accessibility basics

- Text contrast **[read, Accessibility page]**: at least 4.5:1 for text up to 17 pt (any weight); 3:1 is accepted for text at 18 pt and above and for bold text. When unsure, use 4.5:1 for everything.
- Higher target **[seen in Apple's Dark Mode page via search excerpt, not read in full]**: for custom foreground/background colors strive for 7:1, especially for small text, in all appearances. System-defined colors help reach good ratios.
- Non-text elements (custom checkboxes, selection states, control boundaries): 3:1 minimum is Apple's App Store Connect accessibility guidance **[seen via search]**; the HIG Accessibility page gives no number for icons or controls **[read]**.
- Test Dark Mode combined with Increase Contrast and Reduce Transparency, separately and together; Increase Contrast in Dark Mode can reduce contrast between dark text and a dark background.
- Note: the blog post this skill came from said 7:1 applies to "dark mode small text". The Accessibility page does not mention 7:1 at all; the 7:1 target appears on the Dark Mode page and applies to custom colors in all appearances. Do not present 7:1 as a hard Apple requirement.
- Never rely on color alone to convey meaning (add icon, label, or shape).
- Support larger text sizes (Dynamic Type) **[read]**: accommodate larger sizes, avoid truncating text, and test with the Larger Accessibility Text Sizes.
- Support bold text, increased contrast, reduce motion, and VoiceOver. **[read]** If your colors do not meet the minimum by default, provide a higher-contrast scheme when Increase Contrast is on.
- Every interactive element needs a meaningful accessible label.

## Touch and layout

- Touch target size, iOS/iPadOS **[read, Accessibility page]**: default control size 44 x 44 pt; absolute minimum 28 x 28 pt. Design for 44; the visible element can be smaller if the tappable area is padded to 44.
- Space between targets **[read, Accessibility page]**: about 12 pt of padding around elements that have a bezel/border, about 24 pt around elements without one. (An earlier version of this file said 8 pt; that was wrong.)
- Use a 4/8 pt spacing grid (convention).
- Standard horizontal screen margin: 16 pt is common practice **[unconfirmed]**; the Layout page says to respect system-defined safe areas, margins, and guides and gives no iOS margin number **[read]**.
- Respect safe areas **[read, Layout page]**: the part of the window not covered by hardware or by another view such as a toolbar, tab bar, or status bar (status bar, notch/Dynamic Island, home indicator). Content may scroll under translucent bars; controls never sit under them.
- Prefer continuous ("squircle") corners for cards and buttons; typical radii: 10 to 14 pt for controls, 16 to 24 pt for cards and sheets.

## Typography

SF Pro is the system font on Apple platforms. Body text sits around 17 pt and nothing readable should be below 11 pt.

| Style | Size / weight (default) | Leading |
|---|---|---|
| Large Title | 34 regular | 41 |
| Title 1 | 28 regular | 34 |
| Title 2 | 22 regular | 28 |
| Title 3 | 20 regular | 25 |
| Headline | 17 semibold | 22 |
| Body | 17 regular | 22 |
| Callout | 16 regular | 21 |
| Subhead | 15 regular | 20 |
| Footnote | 13 regular | 18 |
| Caption 1 | 12 regular | 16 |
| Caption 2 | 11 regular | 13 |

All sizes and leading values above **[read, Typography page]**; default body is 17 pt and the minimum is 11 pt. The page also has full tables for xSmall through xxxLarge and AX1 to AX5. Sizes are at the default "Large" Dynamic Type setting and scale up or down with the user's setting; accessibility sizes go much larger (Body reaches 28 pt at the first accessibility size). Emphasized weights exist (for example bold for titles) when hierarchy needs it.

- Build hierarchy from size and weight; limit the app to this scale (do not invent many in-between sizes).
- Titles use tight tracking at large sizes; body uses default tracking.
- Line length for reading text: avoid very long lines; keep comfortable measure.

## Color

- Use semantic colors that adapt to light and dark: primary label, secondary label, tertiary label, system background, secondary system background, grouped background, separator, and one tint color for interactive elements.
- Apple's neutral hierarchy: primary text near-black (light) or near-white (dark); secondary text at reduced opacity, still meeting contrast.
- One accent (tint) color for tappable elements. Use the brand color for this.
- Avoid pure gray body text that fails 4.5:1.
- Dark mode is a first-class design, not an inversion: use elevated dark surfaces, not pure black everywhere, and re-check contrast.
- Use destructive red only for destructive actions.

## Buttons and actions

- Prominent buttons **[read, Buttons page]**: keep them to one or two per view. Everything else is secondary (tinted, plain text, or bordered); Apple's page does not publish a table of filled/tinted/plain styles, it describes style by size, color, and shape **[read]**.
- Labels **[read, Buttons page]**: Apple says to "consider" starting the label with a verb (example: "Add to Cart"). Treat it as a strong default, not an absolute rule.
- Custom buttons **[read]**: always include a press state. Hit region at least 44 x 44 pt.
- Destructive actions **[read]**: use the destructive role (system red); never give a destructive action the primary role.
- Primary action placement: bottom of the content or in the trailing navigation bar position; destructive actions are separated and confirmed.
- Disabled state must be visibly distinct but still legible (convention; Apple's page has no universal state table).
- Use action sheets for choices related to a tapped item, alerts only for important, short decisions.

## Navigation and containers

- Hierarchical navigation: navigation bar with title, back button on the leading edge, swipe-from-left-edge to go back must work.
- Large title at the top of top-level screens that collapses to a standard title on scroll.
- Top-level sections of the app: a tab bar at the bottom **[read, Tab bars page]**. Apple gives no fixed maximum for iOS: use the appropriate number and note that fewer tabs are easier to navigate; "five or fewer" is the default list for a customizable tab bar on iPadOS. Practical default: 3 to 5 tabs (convention).
- Tab labels and icons **[read]**: include a label, one word when possible; icon above the label in compact widths, side by side in regular widths; prefer filled symbols. (Apple uses SF Symbols; in Flutter use `CupertinoIcons` or the project's own icon set, see guardrails.)
- iOS 26 tab bar **[read]**: floats over the content at the bottom with a Liquid Glass background that lets content show through; can minimize when an accessory is attached; supports a dedicated search tab. Flutter's `CupertinoTabBar` follows the pre-iOS 26 look unless the project builds the new one itself.
- Modal tasks: sheets (swipe to dismiss) with a clear Cancel/Done pair.
- Lists **[read, Lists and tables page]**: the grouped style uses headers, footers, and extra space to separate groups. Use a disclosure indicator (chevron) to go to the next level of the hierarchy; the info button is for item details, not navigation. The page publishes NO minimum row height and NO rule on separator position **[read]**: rows of at least 44 pt follow from the 44 pt hit-region rule (inference), and separator insets are convention (start after the leading icon or text).
- Settings-style screens: grouped lists with section headers and footers.
- Search: a search field integrated into the navigation bar or list, not a custom box.

## Feedback and motion

- Everything touchable reacts immediately on press (opacity change, highlight, or slight scale), not only on release.
- Haptics **[read, Accessibility page]**: pair haptics with audio cues so people who cannot perceive sound still get the signal. Beyond that, use light haptics for meaningful moments (selection changes, toggles, confirmations), sparingly (convention; Apple's Playing haptics page was not read).
- Motion must be purposeful: show relationships, confirm actions, orient the user. Remove decorative animation.
- Prefer spring-like, interruptible animations to fixed-duration ones for gestures; short durations (roughly 200 to 350 ms) for simple transitions.
- Honor "Reduce Motion" **[read, Accessibility page]**: reduce automatic and repetitive animations, including zoom, scale, and peripheral movement; use fades instead of translations; avoid animating blur.
- Translucent materials (blur) are for bars and overlays only; provide a solid fallback when contrast would suffer.
- iOS 26 Liquid Glass **[read, Layout page, partial]**: Apple recommends Liquid Glass to give controls their distinct appearance, rather than putting a solid or semitransparent background beneath controls. The Materials page (restrictions, contrast, corner concentricity) was not read.

## Content and copy

- Short, clear, sentence-case labels. Title Case only where the platform convention uses it (not for body copy).
- Avoid jargon and exclamation marks.
- Design empty states (what is this, what to do next), loading states (skeletons or activity indicator), and error states (what happened, how to fix it).
