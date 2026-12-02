# Design QA — Profile Information Deduplication

## Comparison target

- Source visual truth: `.codex-audit/profile-dedup/reference-duplicate.png`
- Implementation screenshot: `.codex-audit/profile-dedup/profile-final.png`
- Combined evidence: `.codex-audit/profile-dedup/qa-comparison.png`
- State: signed-in student profile at the top of the page
- Viewport: iPhone 16e simulator, 390 x 844 logical pixels
- Pixel dimensions: source crop 411 x 394; implementation 1170 x 2532 at 3x, normalized to 390 x 844 on the comparison board

## Full-view comparison evidence

The profile now assigns one role to each region: the avatar card contains identity only; the white learning card contains weekly duration, goal progress, completed practice, accuracy, and active days; the pale-blue feedback card contains guidance and follow-up signals. Removing the identity-card metric row shortens the page and allows the settings section to enter the first viewport.

## Focused comparison evidence

The provided crop and the full implementation are shown together. All changed labels, dividers, chips, card boundaries, and typography remain readable, so an additional crop was unnecessary.

## Required fidelity surfaces

- Typography: primary values remain dark and prominent; supporting copy remains muted without clipping.
- Spacing/layout: the removed metric row eliminates a divider and roughly one row of vertical height while preserving comfortable card padding.
- Colors/tokens: the existing navy, cobalt, white, pale-blue, green, and gray tokens are unchanged.
- Image quality: the mascot avatar remains sharp and correctly clipped.
- Copy/content: duplicated grade, streak, and pending-review summary was removed from the identity card. The redundant `本周` chip is replaced by the useful goal label `目标 6h`.
- Interaction/accessibility: profile editing, settings, reminders, and parent mode remain available. Flutter static analysis and all eight widget tests pass.

## Findings

No actionable P0, P1, or P2 issues remain. Information ownership is clear and no major metric is repeated across adjacent cards.

## Comparison history

### Pass 1

- Finding: identity metrics repeated grade, streak, and pending-review content already present nearby; the `本周` pill repeated the section title.
- Fix: removed the entire identity metric strip and changed the pill to `目标 6h`.
- Post-fix evidence: `.codex-audit/profile-dedup/profile-final.png` and `.codex-audit/profile-dedup/qa-comparison.png`.

final result: passed
