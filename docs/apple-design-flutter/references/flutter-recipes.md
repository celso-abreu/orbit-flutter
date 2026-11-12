# Flutter recipes for Apple-style UI

**Read first: imports and versions.** Since Flutter 3.47, Material and Cupertino also ship as standalone packages, `material_ui` and `cupertino_ui` (version 1.0), and the copies inside the SDK are on a deprecation path. Old imports (`package:flutter/cupertino.dart`) still compile for now. Check `pubspec.yaml` and use whichever the project already uses; do not mix the two import styles for the same types (values from one cannot be assigned to parameters of the other). Migrating imports is a separate task: follow https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui and mention it in the report instead of doing it silently. Class and widget names are the same in both. Wherever this file says `package:flutter/cupertino.dart`, read it as "or `package:cupertino_ui/cupertino_ui.dart`".

**The analyzer beats this file.** If `flutter analyze` reports a deprecation or an unknown symbol, trust the analyzer and the docs at https://api.flutter.dev over this text. See `verification-log.md` for what was confirmed and what was not.

Patterns to apply while implementing. Check the project's Flutter version first: some APIs below were added in recent releases. If an API is missing, use the fallback noted.

## Contents
- App shell and theming
- Typography and fonts
- Semantic colors and dark mode
- Navigation, lists, sheets, alerts
- Buttons and press feedback
- Touch targets
- Text scaling (Dynamic Type)
- Reduce motion and springs
- Haptics
- Translucency
- Semantics (VoiceOver)
- Safe areas and scrolling
- Verification commands

## App shell and theming

- iOS-only or "Apple look everywhere": prefer `CupertinoApp` with a `CupertinoThemeData`. If the project depends on Material widgets (dialogs, text fields, `Scaffold`), keep `MaterialApp` and set `theme: ThemeData(cupertinoOverrideTheme: ..., splashFactory: NoSplash.splashFactory, useMaterial3: true)`, then replace Material components screen by screen. Mixing is fine during migration; keep the result visually consistent.
- Wrap the Cupertino-styled subtree so `CupertinoTheme.of(context)` resolves correctly.
- Put tokens in one file (type scale, spacing, radii, semantic colors) and read from it everywhere. No raw hex values or magic numbers in screens.
- Platform-adaptive widgets (`Switch.adaptive`, `Slider.adaptive`, `CircularProgressIndicator.adaptive`, `showAdaptiveDialog`) help when Android must stay Material.

## Typography and fonts

- On iOS the system font is SF automatically when you do not set a `fontFamily`: use `CupertinoTheme.of(context).textTheme` (`textStyle`, `navTitleTextStyle`, `navLargeTitleTextStyle`, etc.) and override size/weight to match the scale in `hig-numbers.md`.
- Do NOT bundle SF Pro in the project; its license restricts use to Apple platforms. On Android and web, use the platform default, or a free font with a similar feel (for example Inter) added through `pubspec.yaml` or `google_fonts` if the project already uses it.
- Create a `TextStyle` per Apple text style (largeTitle, title1... caption2) in the tokens file. Use only those styles.
- Never hardcode `height`/`fontSize` combinations that break at larger text sizes; prefer relative line height.

## Semantic colors and dark mode

- Use `CupertinoColors` dynamic colors where they fit: `CupertinoColors.label`, `secondaryLabel`, `tertiaryLabel`, `separator`, `systemBackground`, `secondarySystemBackground`, `systemGroupedBackground`, `systemBlue`, `systemRed`.
- Resolve dynamic colors with `CupertinoDynamicColor.resolve(color, context)` (or `.resolveFrom(context)`) wherever a plain `Color` is required.
- For brand colors, define a `CupertinoDynamicColor.withBrightness(color: lightValue, darkColor: darkValue)` so the accent keeps contrast in both modes.
- Dark mode: follow `MediaQuery.platformBrightnessOf(context)` (or the app's own setting). Test both modes for every changed screen.
- High contrast: `MediaQuery.highContrastOf(context)` is available; `MediaQueryData` documents it only as the platform's request for high contrast; a third-party source says it is iOS-only (always false on Android), which is unconfirmed, so do not rely on it for Android. When true, strengthen separators and text colors (Apple: provide a higher-contrast scheme when Increase Contrast is on). `MediaQueryData` has no Reduce Transparency property (confirmed against its docs on 2026-11-11; its accessibility fields are `accessibleNavigation`, `invertColors`, `highContrast`, `onOffSwitchLabels`, `disableAnimations`, `boldText`), so treat high contrast as the signal to use opaque bars, or offer an in-app setting.

## Navigation, lists, sheets, alerts

- Pages: `CupertinoPageScaffold` + `CupertinoNavigationBar` for standard bars; `CupertinoSliverNavigationBar` inside a `CustomScrollView` for large titles that collapse on scroll.
- Routes: `CupertinoPageRoute` (or `MaterialPageRoute` with `CupertinoPageTransitionsTheme` on iOS) so swipe-back works. Do not disable the back gesture.
- Tabs: `CupertinoTabScaffold` + `CupertinoTabBar` (Apple sets no fixed maximum; 3 to 5 is a practical default; one-word label + icon). Keep each tab's navigation stack alive with `CupertinoTabView` or the project's router equivalent.
- Lists: `CupertinoListSection.insetGrouped` with `CupertinoListTile` (or `CupertinoListTile.notched`); use `trailing: const CupertinoListTileChevron()` for drill-down rows. Rows stay at least 44 pt high (inferred from the 44 pt hit-region rule; Apple publishes no row-height number).
- Search: `CupertinoSearchTextField`, or the sliver navigation bar's `bottom` / search integration.
- Forms: `CupertinoTextField`, `CupertinoFormSection.insetGrouped` + `CupertinoFormRow`.
- Pickers and segments: `CupertinoSlidingSegmentedControl`, `CupertinoPicker`, `CupertinoDatePicker`; `CupertinoSwitch` and `CupertinoSlider` for toggles and ranges.
- Choices tied to an item: `showCupertinoModalPopup` with `CupertinoActionSheet` (include a cancel action). Short critical decisions: `showCupertinoDialog` with `CupertinoAlertDialog`; mark destructive actions with `isDestructiveAction: true`.
- Modal sheets: use `showCupertinoSheet(context: context, scrollableBuilder: (context, scrollController) => ...)`, which pushes a `CupertinoSheetRoute` (drag down or `CupertinoSheetRoute.popSheet(context)` to dismiss; `useNestedNavigation: true` for in-sheet navigation; `enableDrag: false` to block dragging). `pageBuilder` is deprecated in favor of `scrollableBuilder`, and attach the given `scrollController` to the sheet's scrollable. On older Flutter versions without it, use `showCupertinoModalPopup` or `showModalBottomSheet` with rounded top corners, a grabber, and swipe-to-dismiss.
- Loading: `CupertinoActivityIndicator` for short waits, skeleton placeholders for content lists.
- Remove: Material `Drawer`, `FloatingActionButton`, and bottom `NavigationBar` when replacing them with tab bar and in-bar actions fits the product.

## Buttons and press feedback

- Prefer `CupertinoButton` (and `CupertinoButton.filled` for the single primary action). Its default minimum size is 44 pt (`kMinInteractiveDimensionCupertino`) and default `pressedOpacity` is 0.4, so do not shrink it. Use `minimumSize: Size(44, 44)` if you must set a size: the `minSize` parameter is deprecated (since Flutter 3.28) and passing both fails an assert. `sizeStyle` (`CupertinoButtonSize.small/medium/large`) controls the visual size.
- Custom tappable widgets: give immediate pressed feedback on `onTapDown`/`onTapCancel`/`onTapUp` (opacity to about 0.6 for text-like controls, or scale to about 0.97 for cards/buttons). Do not wait for release.
- Replace Material ink ripples for the Apple look: `splashFactory: NoSplash.splashFactory`, `highlightColor` subtle, or use `CupertinoButton` / `GestureDetector` with the feedback above.
- One or two filled buttons per screen. Secondary actions: `CupertinoButton` plain/tinted or text style. Labels start with a verb.
- Disabled: `onPressed: null` on `CupertinoButton` (renders dimmed), keep the label readable.

## Touch targets

- Wrap small icons or text links in `ConstrainedBox(constraints: const BoxConstraints(minWidth: 44, minHeight: 44))` with centered content, or `SizedBox(width: 44, height: 44)`.
- For visually small controls inside lists, make the whole row tappable.
- Use `HitTestBehavior.opaque` on `GestureDetector` when the padded area must receive taps.
- Apple's spacing between targets: about 12 pt of padding for elements with a bezel/border, about 24 pt for elements without one; 44 x 44 pt is the default control size and 28 x 28 pt the absolute minimum (HIG Accessibility page).

## Text scaling (Dynamic Type)

- Respect system text size: do not override `MediaQuery.textScaler` to fixed values, and avoid `textScaleFactor: 1.0` clamps unless needed. If you must cap extreme scaling for a specific compact widget, clamp (for example `TextScaler.linear(1.0)` to a maximum like 1.5) only there and still allow reflow.
- Never put text in fixed-height containers. Use `minHeight`, `IntrinsicHeight`, `Flexible`/`Expanded`, `Wrap`, and allow multiple lines.
- Test at scale 1.0, 1.5, and the largest accessibility size. Rows that break should stack vertically at large sizes (check `MediaQuery.textScalerOf(context).scale(17) > 24` or similar to switch layout).
- Respect bold text: `MediaQuery.boldTextOf(context)`.

## Reduce motion and springs

- Check `MediaQuery.disableAnimationsOf(context)` (reduce motion; the dedicated `...Of` accessors rebuild less than `MediaQuery.of(context).disableAnimations`). When true (per Apple's Accessibility page): drop zoom, scale, parallax, and peripheral movement; use fades instead of translations; do not animate blur; stop automatic and repeating animations; set durations to `Duration.zero` for decorative effects.
- Create a small helper (for example `Motion.duration(context, base)` and `Motion.curve`) so every animation passes through one place that honors reduce motion.
- Simple transitions: 200 to 350 ms with `Curves.easeOutCubic` / `Curves.easeInOut`.
- Gesture-driven and interruptible motion: `AnimationController.animateWith(SpringSimulation(...))` using `SpringDescription.withDampingRatio(mass: 1, stiffness: 300, ratio: 0.85)` or similar, carrying the gesture's velocity into the spring so interruption feels natural.
- Scrolling: `BouncingScrollPhysics` on iOS look (default on iOS, set explicitly if the app forces Android-style clamping).
- Avoid long, looping, or purely decorative animations. Remove them or gate them behind reduce motion.

## Haptics

- `import 'package:flutter/services.dart';`
- `HapticFeedback.selectionClick()` for picker/segment/tab selection changes.
- `HapticFeedback.lightImpact()` for confirmations such as completing an action; `mediumImpact()` sparingly.
- Do not fire haptics on every tap or on scroll. Centralize in one helper so they can be disabled.
- Apple's Accessibility page recommends pairing haptics with audio cues for people who cannot perceive sound. Convention (not from Apple's page): never make a haptic the only signal for something important.

## Translucency

- Bars and overlays can use a blurred material: `ClipRect` + `BackdropFilter(filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20))` over a semi-transparent color. `CupertinoNavigationBar` and `CupertinoTabBar` already do this when their background has alpha below 1.
- Keep text on translucent surfaces readable; if contrast cannot be guaranteed, or high contrast is on (`MediaQuery.highContrastOf`), fall back to an opaque background.
- Use sparingly; `BackdropFilter` costs performance on long lists and large areas. Do not stack many blurred layers.
- Liquid Glass (iOS 26 design language): as of mid-2026, Flutter's own Cupertino widgets are still modeled on the pre-iOS 26 look and there is no official Liquid Glass widget set (tracked in flutter/flutter issue #170310, still open when last checked; community expectation is that work may follow the Material/Cupertino decoupling, but that is not an announced plan). Options, in order: (1) keep the classic Cupertino look, which is consistent and fully supported; (2) approximate glass with blur, a subtle border, and a highlight, and say clearly that it is an approximation; (3) only if the user explicitly wants real glass on iOS 26, consider a third-party package that embeds native SwiftUI/UIKit controls through platform views (several exist on pub.dev, iOS-only, requiring Xcode 26). Vet any such package yourself (publisher, maintenance, platform support, license) and never add one without telling the user.
- Squircle corners: `RoundedSuperellipseBorder` (in `package:flutter/painting.dart`, used via `ShapeDecoration(shape: RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(20)))`) draws the iOS-style continuous corner; fall back to `RoundedRectangleBorder` on Flutter versions that lack it.

## Semantics (VoiceOver)

- Wrap icon-only buttons with `Semantics(label: '...', button: true, child: ...)` or use `tooltip`/`semanticLabel` parameters (`Icon(semanticLabel: ...)`, `IconButton(tooltip: ...)`).
- Mark decorative images/icons with `excludeFromSemantics: true` (or `ExcludeSemantics`).
- Group a row's text into one semantic node with `MergeSemantics` so VoiceOver reads it as one item.
- Headings: `Semantics(header: true, ...)`.
- State must be exposed: `selected`, `toggled`, `enabled`, `value`.
- Do not convey information by color alone; add text, icon, or shape.

## Safe areas and scrolling

- Use `SafeArea` (or `CupertinoPageScaffold`, which handles top and bottom insets) so controls avoid the notch/Dynamic Island and home indicator. Let scrollable content extend behind translucent bars and add padding via `MediaQuery.paddingOf(context)`.
- Respect the keyboard: `MediaQuery.viewInsetsOf(context).bottom`, `resizeToAvoidBottomInset`, and `Scrollable.ensureVisible` for focused fields.
- Prefer `SliverList`/`ListView.builder` for long lists.

## Verification commands

```bash
flutter analyze
flutter test
flutter run -d <ios-simulator-or-device>
```

Useful checks while running:

- Simulator: Settings > Accessibility > Display & Text Size > Larger Text, Bold Text, Increase Contrast, Reduce Motion; and appearance Light/Dark.
- Flutter DevTools: Widget inspector for overflow and the "Show guidelines" toggle; `debugPaintSizeEnabled` to verify target sizes.
- Add a few widget tests for text scale and brightness (the test-value APIs on the platform dispatcher have changed over time, so let the analyzer guide you) to guard against regressions where reasonable.
- `await tester.pump()` plus `meetsGuideline(androidTapTargetGuideline)` / `iOSTapTargetGuideline` and `labeledTapTargetGuideline` from `flutter_test` to automate tap-target and label checks.
