# Revia H5 · Design QA

final result: passed

## Comparison target

This is a style adaptation for the Revia PRD, not a pixel clone of the shopping applications in the references. Preserve their large product imagery, white surfaces, round search/input/card shapes, floating bottom navigation and prominent central action. Replace green/bright orange themes with the user-specified Revia palette, and shopping-cart/size inventory controls with secondhand-item consultation and simulated purchase requests.

Source visual truth:
- `/var/folders/8f/1xwyml356h9gcfpyqks3_hn00000gn/T/codex-clipboard-74e62fc5-87e1-4248-8d45-7e4f585ea70c.png` (1200×1200).
- `/var/folders/8f/1xwyml356h9gcfpyqks3_hn00000gn/T/codex-clipboard-f9521eb8-7f0a-4f47-9c25-cce2b825cd2b.png` (735×779).
- Revia PRD section 6 controls palette, typography and brand priorities.

Implementation: `http://127.0.0.1:4173/`.
Browser viewport 1400×1200. DOM-verified device-screen CSS size 393×852 at scale 1. Screenshots 393×852 pixels, normalized 1 pixel per CSS pixel. Reference handset crops resized/contained to this size for qualitative comparison. Template-owned device chrome is intentionally retained and is not treated as app fidelity drift.

## Evidence

Full-view combined comparisons, opened and inspected together:
- `qa/home-comparison.jpg`: both supplied home references alongside `qa/home-final.png`.
- `qa/detail-comparison.jpg`: both supplied detail references alongside `qa/detail-final.png`.

Focused comparison:
- `qa/detail-focus.jpg`: title, price, seller, tags and persistent purchase-action hierarchy.

Additional rendered evidence:
- `qa/publish-final.png`, `qa/profile.png`, `qa/discover.png`, `qa/chat.png`.

## Fidelity surfaces

- Typography: native system/PingFang fallback, 32px brand mark, 22px detail title, 14px product title, 19–20px feed prices, 12–15px body; auxiliary metadata is deliberately smaller. Chinese content wraps without breaking its card; card titles clamp to two lines.
- Spacing/layout: 20px content margin, 12px masonry gap, two uneven image heights, rounded 16–22px imagery, 16px primary actions. The initial feed shows first-row prices before persistent navigation; detail content begins below its fixed header and scrolls above the footer.
- Colors/tokens: white dominant surfaces, purple primary and pale purple labels; dark actual prices, restrained coral category accent, green sale-state badge. No copied neon-green shopping theme or orange price saturation.
- Imagery: generated product photography, no illustrated/CSS asset stand-ins; headphones, camera and chair subjects have consistent studio light and soft neutral backgrounds. Reuse across secondary seed listings is acceptable for this prototype and recorded as follow-up polish.
- Copy/content: Chinese secondhand marketplace terminology, no cart or unsupported platform guarantee; purchase/transaction surfaces explicitly state local simulated transaction with no actual payment/logistics.

## Comparison history

1. P2 fixed-header overlap: the runtime `.mobile-scroll` rule took precedence over page content offsets. Fixed with scoped `.revia-app .page-scroll` offset. Subsequent detail screenshots show toolbar above product imagery with no overlap.
2. P2 phone viewport scrolled by browser focus restoration: sheet/input focus could shift the whole device screen. App layer now prevents scrolling of its fixed screen container, while MobileScroll owns actual content scrolling. Subsequent detail and profile captures retain status bar and content alignment.
3. P2 publish action under simulated keyboard: anchored action bars to `useKeyboardInsets().bottomInset` and made sheet closure dismiss keyboard. Successfully submitted an actual test product with keyboard open afterward.
4. P2 initial product price occluded by tabs: reduced hero/header spacing and adjusted product image ratios. `qa/home-final.png` and combined final home comparison show prices above the nav.
5. React missing-key warning: supplied stable keys to option lists, category filters, statistics and identity entries. Earlier console entry at 03:12:54 UTC is historical; no new errors observed during final interactions.

## Interaction checks

Browser-verified: all main tabs, product detail, favorite toggle, search “相机” returning 2 records then max price 3000 returning 1 record, publish demo-image selection and valid form submission, text message and product-card message, buyer request, switch to seller, confirm, complete, item sold state, reload persistence and reset to seed data. Build and runtime integrity checks also passed.

No real photo-library/camera permission was requested during QA; physical-device camera behavior remains unverified. Pixel device runtime is preserved but its full interaction flow was not separately tested.

## Follow-up polish / scope

- P3: replace repeated secondary seed photographs with more distinct category assets.
- P3: richer empty-state editorial copy and additional message examples.
- Native PRD capabilities intentionally simplified in this H5 (free crop, arbitrary reorder, minimum price, unread notifications, full audit timeline) are explicitly documented in README; they are not claimed as complete native-MVP features.

## Implementation checklist

- [x] Source and rendered captures inspected in combined comparison boards.
- [x] Header, keyboard and footer overlaps repaired and recaptured.
- [x] Required five fidelity surfaces reviewed.
- [x] Core browser journeys tested.
- [x] Runtime preserved; build validated.
- [x] Local preview left running; no public deployment.
