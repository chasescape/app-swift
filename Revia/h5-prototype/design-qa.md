# Message and Profile hierarchy revision

final result: passed

## Source and state

- User critique captures: 截屏2026-11-18 13.53.08.png, 13.53.36.png and 13.53.58.png, supplied in this turn. They identify title clutter and repeated icons in the previous implementation.
- Style source: `/var/folders/8f/1xwyml356h9gcfpyqks3_hn00000gn/T/codex-clipboard-5aac38e8-9fff-4c81-b503-68a86a2f9f28.png` (1200×900). This is a shopping reference, not a literal Messages/Profile layout. Adopt clear hierarchy, white rounded groups and whitespace, while retaining the user-approved purple palette and wholesale workflows.
- Implementation: http://127.0.0.1:4173/, iPhone 393×852 CSS pixels, unscaled within 1400×1200 browser. Captured screen bounds verified at x503.5/y174/393/852. Screenshots are 393×852 pixels, density 1.
- Evidence: `qa/refinement/messages.png`, `profile.png`, `preview.jpg`, and `comparison.jpg` combine the actual source and revised screens. `before-after.jpg` shows the initial screens against the hierarchy redesign; final profile additionally replaces the savings slogan with its factual label and removes the footer slogan.

## Comparison and findings

The combined source/implementation image was opened and inspected after final capture. No actionable P0/P1/P2 findings remain. This is a scoped redesign, not a pixel clone of the reference's snack catalog.

- Typography: one dominant h1 on each page; Messages uses a 28px heading, Profile a 21px identity heading, functional section headings at 13–16px. Removed English eyebrow and unnecessary marketing captions. Conversation names are more prominent than snippets.
- Layout: compact order notice, supplier photo and single-line preview in Messages. Profile orders sit in one white card, savings become a compact secondary strip, services form a 3-column group. No clipped controls or content behind the persistent tab bar.
- Tokens: soft purple #8B72E8, pale lavender and white; dark primary text. No adoption of the reference's yellow palette.
- Assets/icons: reuse existing product photographs for supplier identification. Distinct library icons for wallet/card stack, shipment box, delivery plane, completion, address pin, coupon document, mix, favorite and help. No custom SVG or generated decorative assets needed.
- Copy: precise functional labels, preserved actual local order/favorite/coupon counts; no fabricated conversations or unread indicators. Local demo behavior remains explicit in secondary copy.
- Focus: full 393×852 screen captures make the headings, icons and service group readable without a separate enlarged crop.

## Validation

- Opened supplier conversation and verified existing history.
- Opened order dynamics and confirmed existing cancelled/completed records.
- Opened the Profile pending-shipment shortcut and confirmed filtered empty state.
- Opened address and profile edit sheets; dismissed without changing stored data.
- Browser warning/error logs: none.
- TypeScript check, Vite build, Sites packaging and 28-file runtime integrity check passed.
- No new orders, real messages or external side effects created. Existing data preserved.

## Checklist

- [x] Reduce heading clutter and promotional copy.
- [x] Prioritize conversations and orders.
- [x] Replace repetitive icons with semantic library icons.
- [x] Compare source and final screens in the same image.
- [x] Preserve runtime and verify primary navigation.

Remaining gap: this iteration was visually checked on iPhone; Pixel-specific full regression was not repeated for these app-content changes.
