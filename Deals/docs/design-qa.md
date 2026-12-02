# Design QA — 京多优惠 UIKit + SnapKit

## Evidence

- Visual source: the verified H5 prototype at `http://127.0.0.1:4173/` and `h5-prototype/design-qa.md`.
- Native implementation: `Deals.xcodeproj`, UIKit, SnapKit 5.7.1, iOS Simulator 26.1.
- Native captures:
  - `docs/screenshots/uikit-home.png`
  - `docs/screenshots/uikit-profile.png`
  - `docs/screenshots/uikit-detail.png`
- Compared states: home, selected bottom-navigation states, profile, detail, reminder success, category, search and favorites.

## Visual comparison

- **Theme:** revised to a warm ivory diffusion background, white cards, deep ink typography, champagne-gold actions and restrained red urgency states. Near-black is now reserved for photography overlays and compact high-contrast actions.
- **Home:** preserved the brand header, editorial title, horizontal category rail, dominant 344pt hero, supporting horizontal deal rail and floating pill navigation.
- **Navigation:** all labels remain visible inside a light translucent glass rail; a spring-driven glass lens slides between destinations.
- **Profile:** uses a neutral blank avatar, consolidated identity/statistics/benefit card, and a five-row service menu without duplicating bottom-navigation destinations.
- **Detail:** preserved image-first composition, price hierarchy, rule rows and the fixed save/reminder footer; no purchase or external-jump action exists.
- **Assets:** retained product imagery while intentionally replacing the fabricated member portrait with a neutral empty avatar state.

## Iteration history

### Iteration 1

- [P1] Standard equal-width tab buttons wrapped the active label vertically.
  - Fixed with a custom SnapKit bar using a 94pt expanding active item and 48pt inactive items.
- [P1] Decorative hero overlays intercepted the primary card tap.
  - Disabled overlay hit testing and verified native detail navigation.
- [P1] The persistent root navigation covered the detail action footer.
  - Added route-aware bar dismissal and restoration.
- [P2] Reminder success needed an explicit state.
  - Added selected button styling, an accessible success toast and VoiceOver announcement.

### Iteration 2

- [P1] Full-screen black surfaces reduced product warmth and made category controls feel heavy.
  - Replaced the global dark surface with a warm ivory diffusion background, white cards and deep ink copy.
- [P1] Plain UIButton configuration allowed category titles to inherit the system blue tint.
  - Set explicit configuration foreground colors for selected and unselected category chips.
- [P2] Profile service rows duplicated primary navigation and combined separate legal destinations.
  - Removed the duplicate favorites row and added distinct feedback, user-agreement and privacy-agreement WebView entries.

## Functional verification

- All five destinations switch correctly.
- Home search entry selects the search destination.
- Hero card pushes the native detail controller; Back restores the floating navigation.
- Category filtering, search filtering, favorites persistence and swipe removal are wired.
- Favorite state is stored locally with `UserDefaults` and synchronized across screens.
- Reminder interaction changes state locally and shows success feedback.
- Feedback, user-agreement and privacy-agreement entries open HTTPS pages inside an ephemeral `WKWebView`; the current Baidu address is a development placeholder.
- App and SnapKit privacy manifests are bundled; the app manifest declares app-only UserDefaults use with approved reason `CA92.1`.
- Xcode simulator build: passed.

## Remaining P3 polish

- Replace sample prices and deadlines when the production data source is available.
- Add a licensed embedded Chinese display font after final brand typography approval.
- Replace the Baidu WebView placeholders with first-party feedback, user-agreement and privacy-policy URLs before App Store submission.

final result: passed
