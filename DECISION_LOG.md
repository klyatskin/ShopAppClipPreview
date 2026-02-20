# Decision Log

## 1) How AI Was Used

AI assistance was used to:
- Translate assignment requirements into a concrete architecture and implementation checklist
- Scaffold SwiftUI/domain/infrastructure files consistently
- Draft route parsing, repository fallback parsing, and cart state logic
- Draft documentation artifacts and requirement traceability table
- Draft unit test cases for route parsing, repository decoding, cart math, and deep-link route resolution
- Propose UI polish options for launch/deep-link transitions

All AI-generated code and document changes were manually reviewed, edited where needed, and validated through local build/test/manual QA.

## 2) What Was Changed or Rejected

Implemented:
- Single-source-of-truth `AppCoordinator`
- Deep-link handling via `_XCAppClipURL` and `onContinueUserActivity`
- Deep-link race fix using pending-route + in-flight product load coordination in `AppCoordinator`
- Immediate product-route navigation with details-level loading state for smoother deep-link UX
- Custom launch screen storyboard for branded startup and removal of blank initial frame
- Product catalog, product details, variant selection, add-to-cart, and cart management
- Loading/empty/error UX states and retry behavior
- Accessibility labels/hints and touch-friendly quantity controls
- Defensive JSON parsing due to uncertain feed schema shape

Rejected/avoided:
- Third-party networking or image libraries (not necessary for this scope)
- Persistent cart storage (explicitly scoped to in-memory session state)
- Extra features outside assignment (favorites, checkout flow, filtering, etc.)

## 3) Key Technical Tradeoffs

1. Central coordinator vs distributed per-screen state
- Chosen: central coordinator for predictable app-level routing + cart + feed state.
- Tradeoff: broader coordinator responsibility, mitigated with thin feature view models.

2. Defensive JSON parsing vs strict Codable schema
- Chosen: defensive parsing using `JSONSerialization` for schema tolerance.
- Tradeoff: less compile-time schema guarantees, but better resilience when feed shape varies.

3. Session-only cart vs persistence
- Chosen: in-memory only for App Clip simplicity and fast iteration.
- Tradeoff: cart resets between launches.

4. SwiftUI-native stack and async/await only
- Chosen: no external dependencies to keep review and setup simple.
- Tradeoff: fewer advanced abstractions than a larger app architecture.

## 4) Verification

- Unit tests passed in `ShopAppClipTests` (route parsing, repository parsing/fallback, cart math, deep-link resolution).
  - To run: open `ShopAppClipPreview.xcodeproj` → select the `ShopAppClipPreview` scheme → Product → Test (⌘U).
- Manual QA executed using `SUBMISSION_CHECKLIST.md` covering deep links, catalog/details/cart flows, error/loading/empty states, and accessibility checks.

## 5) What I Would Improve With More Time

- Add broader UI automation coverage for end-to-end deep-link and cart flows
- Add richer image loading placeholders and cache strategy
- Add targeted UI tests for deep-link startup flows
- Add better HTML-to-plain-text handling for product descriptions
- Expand accessibility pass (rotor ordering, more semantic grouping, full Dynamic Type QA)
- Add telemetry hooks (load time, route resolution failure, cart interaction funnel)
