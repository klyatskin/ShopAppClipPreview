# Submission Checklist

## Product Requirements

- [ ] `_XCAppClipURL=https://shop.reactivapp.com/collections/all` opens catalog flow
- [ ] `_XCAppClipURL=https://shop.reactivapp.com/product/{handle}` opens product details
- [ ] Product deep link opens details immediately and resolves correctly after feed load (no wrong fallback)
- [ ] Unknown handle gracefully falls back to catalog
- [ ] Product details support variant selection
- [ ] Add-to-cart works for selected variant
- [ ] Cart shows line items
- [ ] Cart quantity increment/decrement works
- [ ] Subtotal, total, and item count are correct

## UX and Accessibility

- [ ] Loading states are visible and understandable
- [ ] Launch screen is branded (not plain blank white) before first SwiftUI frame
- [ ] Empty states are clear and actionable
- [ ] Error states include retry and user-friendly copy
- [ ] VoiceOver labels/hints verified for key controls
- [ ] Touch targets are comfortable on iPhone simulator

## Code and Tests

- [ ] App builds for `ShopAppClip` scheme
- [ ] `ShopAppClipTests` pass
- [ ] Shared logic resides in `ShopCore` package
- [ ] No extra non-required features added

## Deliverables

- [ ] `README.md` is up to date
- [ ] `DECISION_LOG.md` is up to date
- [ ] This checklist is completed
