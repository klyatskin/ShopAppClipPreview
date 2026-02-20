# Shop App Clip Take-Home

SwiftUI App Clip implementation for product preview, deep-link routing, variant selection, and cart management.

## Setup

1. Open `ShopAppClipPreview.xcodeproj` in Xcode.
2. Select the `ShopAppClip` scheme/target.
3. Ensure signing team is set for your machine.

## Required Environment Variables

Set `_XCAppClipURL` in the `ShopAppClip` run scheme to validate deep links:

- Catalog: `https://shop.reactivapp.com/collections/all`
- Product: `https://shop.reactivapp.com/product/{product-handle}`

Example handles from the live feed (see `ProductRepository.defaultFeedURL`):
- `unisex-hoodie`
- `reactiv-hoodie`
- `unisex-heavy-blend-full-zip-hooded-sweatshirt-black`

## How To Run

1. Choose an iPhone simulator.
2. Run the `ShopAppClip` scheme.
3. For deep-link verification, run multiple times with different `_XCAppClipURL` values.
4. You can also validate link continuation via `onContinueUserActivity`.

## Quick Verification (Simulator)

1. Set `_XCAppClipURL=https://shop.reactivapp.com/collections/all` and run.
Expected: catalog loads with products, or an error state with retry.
2. Set `_XCAppClipURL=https://shop.reactivapp.com/product/unisex-hoodie` and run.
Expected: app opens product route immediately; details view shows loading state until feed resolves.
3. Set `_XCAppClipURL=https://shop.reactivapp.com/product/non-existent-handle` and run.
Expected: fallback to catalog with user-friendly message.
4. Add variants to cart, increase/decrease quantity, and verify subtotal/total/item count.
5. Turn on VoiceOver and verify labels/hints for cart and quantity controls.

## Architecture

```mermaid
flowchart TD
    A["ShopAppClipApp"] --> B["AppCoordinator (@StateObject)"]
    B --> C["CatalogView"]
    C --> D["ProductDetailsView"]
    C --> E["CartView (sheet)"]

    B --> F["ProductRepository"]
    F --> G["ProductAPIClient (URLSession)"]
    F --> H["Domain Models (Product, Variant, CartItem)"]

    B --> I["Route Parser (AppRoute.from URL)"]
    I --> C
    I --> D
```

### State Management

- Single source of truth: `AppCoordinator`
- Coordinator owns product loading state, navigation path, cart dictionary, and UI banner messages
- Feature view models are thin adapters over coordinator actions/state

## Notable Tradeoffs and Assumptions

- The product feed decoder is defensive and tolerant to schema shape differences.
- Cart persistence is session-only (in-memory) by requirement choice.
- No third-party dependencies were added.
- `total` currently equals `subtotal` (no shipping/tax requirements in assignment).
- Core domain/routing/state logic is extracted into local Swift package `ShopCore` and linked by both app and test targets.
- Deep links are resolved using a pending-route mechanism in coordinator to avoid race conditions while products are loading.
- Launch experience uses a custom launch storyboard (`LaunchScreen.storyboard`) to avoid blank white initial frame.

## Requirement Verification Table

| Assignment Requirement | Implemented In | Verification Method |
|---|---|---|
| App Clip target included | Existing `ShopAppClip` target | Inspect target list in Xcode |
| SwiftUI implementation | `ShopAppClip` | Code inspection |
| `/collections/all` route | `ShopCore/Sources/ShopCore/App/Route.swift` | Launch with `_XCAppClipURL` |
| `/product/{handle}` route | `ShopCore/Sources/ShopCore/App/Route.swift` | Launch with `_XCAppClipURL` |
| `onContinueUserActivity` handling | `ShopAppClip/ShopAppClipApp.swift` | Trigger browsing activity |
| Product catalog | `ShopAppClip/Features/Catalog/CatalogView.swift` | Manual UI check |
| Product details navigation | `ShopAppClip/Features/Catalog/CatalogView.swift` | Tap product |
| Product details + variant selection | `ShopAppClip/Features/ProductDetails/ProductDetailsView.swift` | Manual UI check |
| Add selected variant to cart | `ShopCore/Sources/ShopCore/App/AppCoordinator.swift` | Manual + unit tests |
| Cart line items | `ShopAppClip/Features/Cart/CartView.swift` | Manual UI check |
| Increase quantity | `ShopAppClip/Features/Cart/CartView.swift` | Manual + unit tests |
| Subtotal/total/item count | `ShopCore/Sources/ShopCore/App/AppCoordinator.swift` | Manual + unit tests |
| Loading/empty/error states | Catalog + details views + `AsyncStateView` | Manual with retry/error scenarios |
| Accessibility basics | Controls with labels/hints + touch-friendly controls | VoiceOver/manual pass |
| Predictable state management | Centralized coordinator + typed state enums | Code inspection |
| Robust URL routing | `AppRoute` parser + coordinator route fallback | Unit tests/manual |
| Modular/testable code | Domain/Infrastructure/Features split | Code inspection |
| README deliverables | This file | Checklist review |
| Decision log deliverable | `DECISION_LOG.md` | Checklist review |
| No extra feature scope creep | Only required flows + quality states | Scope review |

## Running Tests

Select the `ShopAppClipPreview` scheme in Xcode and run Product → Test (⌘U).

Test files:
- `ShopAppClipTests/RouteParserTests.swift`
- `ShopAppClipTests/ProductRepositoryTests.swift`
- `ShopAppClipTests/CartAndRouteResolutionTests.swift`
- `ShopAppClipTests/ShopAppClipTests.swift`

## Final Pre-Submission Checklist

Use `SUBMISSION_CHECKLIST.md`.
