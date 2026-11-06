# Roots Classes design system

One place for type, colour, spacing, corners, shadows and motion. If you need a
value that is not here, add it here — do not put a number in a screen.

## Why it exists

Before this, the screens ignored the theme completely:

| | Before | Now |
|---|---|---|
| `Theme.of(context).textTheme` used in screens | 0 times | everywhere |
| inline `GoogleFonts.outfit(...)` calls | 577 | one-offs only |
| distinct font sizes | 33 | 7 roles |
| distinct corner radii | 17 | 4 + pill |
| distinct shadow blurs | 11 | 3 presets |
| `isDark ? x : y` colour branches | 713 | `context.palette` |

## Files

- `app_tokens.dart` — `AppSpace`, `AppRadii`, `AppShadows`, `AppMotion`,
  `AppBreakpoints`, `AppPalette`, and the `context.*` shortcuts.
- `app_theme.dart` — the light and dark `ThemeData`, both built from one type
  scale so they cannot drift apart. Also themes buttons, inputs, chips, tabs,
  sheets, dialogs, snackbars, lists, switches and checkboxes centrally.
- `category_style.dart` — how each exam stream looks (JEE, NEET, Foundation,
  Board/CUET, GATE). One definition, so a course looks the same on every screen.
- `../constants/app_colors.dart` — the raw brand palette.

## How to write a screen

```dart
import '../../core/theme/app_tokens.dart';

Text('Physics Mechanics', style: context.title)
Text('18 lectures', style: context.bodyMuted)
Text('₹2,999', style: context.subtitle.tabular)   // figures that line up

AppCard(
  onTap: _open,
  child: Column(children: [...]),
)

Container(color: context.palette.card)            // not: isDark ? a : b
SizedBox(height: AppSpace.lg)                     // not: height: 16
BorderRadius.circular(AppRadii.lg)                // not: circular(16)
boxShadow: AppShadows.card(context.isDark)
```

## The type scale

Seven roles. Everything is one of these.

| role | size / weight | use for |
|---|---|---|
| `context.display` | 32 / w800 | hero numbers, the biggest headline |
| `context.headline` | 24 / w700 | screen titles |
| `context.title` | 20 / w700 | section and card titles |
| `context.subtitle` | 17 / w600 | sub-headings, list-row titles |
| `context.body` | 15 / w400 | reading text |
| `context.bodyMuted` | 15 / w400 grey | supporting lines, descriptions |
| `context.label` | 13.5 / w600 | buttons, chips, tabs |
| `context.caption` | 11.5 / w500 grey | timestamps, counts, footnotes |

Add `.tabular` to any figure that changes — marks, ranks, prices, timers — so
the digits keep a fixed width and the number stops jiggling.

## Colour, and what each one means

- **Royal blue `#0078FF`** — trust and authority. Primary actions, selected
  state, links. Parents decide the purchase, so the app leans on blue.
- **Crimson `#FB0500`** — the brand accent. Flourishes and emphasis only.
- **Error `#DC2626`** — deliberately *not* the brand crimson. When the two are
  the same red, a validation error reads as decoration and decoration reads as
  a warning.
- **Green `#00B074`** — progress, correct answers, paid, verified.
- **Yellow `#FFCF5C`** — achievement and aspiration: ranks, toppers, streaks,
  scholarships. Keep it for things worth being proud of, or it stops meaning
  anything.

Surfaces come from `context.palette`: `background`, `surface`, `card`,
`border`, `inputFill`, `textPrimary`, `textSecondary`, `primarySoft`.

## Elevation

A card is a hairline border plus a soft two-layer shadow — a tight close shadow
that reads as contact, and a wide faint one that reads as lift. One blurry
shadow is what made the old cards look smudged.

On a dark background a shadow barely registers, so `AppShadows.card(true)`
returns nothing and the border does the work.

## Shared components

- `AppCard` — the one card. `raised: true` for a hero panel, `selected: true`
  for a chosen one.
- `AppBadge` — a small pill: "NEW", "4.8 ★", "Paid".
- `SectionHeader` — eyebrow + title + subtitle, with an optional action.
- `StatTile` — one figure with a label under it, tabular by default.
- `EmptyState` — what a screen shows when it has nothing. Use this instead of
  falling back to sample content.

## No invented data

A rule, not a preference. The app used to carry a large amount of hand-written
content that students saw as fact: named toppers with All India Ranks, faculty
with named qualifications, "98% selection rate", 94.8% attendance for every
student, three paid fee receipts for students who had paid nothing, and the
same five JEE questions for every exam. All of it is gone.

When you add a screen:

- **Unknown means hidden.** `0` and `''` from a model mean "the server did not
  tell us". Hide the chip, row or line — never print `0`, `0.0 ★`, `—` or
  `N/A`, and never substitute a plausible-looking figure.
- **No canned fallback.** If a fetch fails, show the error. A service that
  returns invented data on failure makes the app look healthy while it is
  disconnected, which is how the fake content came to be what students saw.
- **Distinguish "nothing" from "broken".** An empty list and a failed request
  are different states and should look different (`EmptyState` has `isError`).
- **Never report success for something that did not happen.** No download
  toast without a file, no "submitted" screen for a form that posts nowhere,
  no simulated playback.
- **A figure only the server can know belongs to the server.** A rank needs
  every other student's score. Attendance needs the register. The phone cannot
  compute these, so it must not display them.

## Screen sizes

`context.isPhone`, `context.isTablet`, `context.isDesktop`,
`context.isCompactPhone` (under 360pt — check this before a two-column row).

Breakpoints: tablet at 640, desktop at 1024.

## Dark mode

`themeMode` follows the phone's setting. The dark theme already existed but was
unreachable while `main.dart` pinned `ThemeMode.light`.

## Text scaling

`main.dart` clamps the system font scale to 0.9–1.3. Some cards still have a
fixed height, so an unbounded scale pushes text out of them. Removing the fixed
heights is the proper fix; until then the clamp protects the layout.
