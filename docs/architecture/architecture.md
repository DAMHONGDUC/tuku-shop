# Architecture

Feature-based Clean Architecture: each feature owns its `domain` / `data` / `presentation` slice under [lib/src/features/](../../lib/src/features/).

## Folders

| Path | Contents |
|---|---|
| `lib/src/features/product/` | Catalog queries (category, tag, sale, keyword, sort, paging), product detail, reviews, search, app-wide favorites state |
| `lib/src/features/order/` | Orders (seeded history, place, cancel), My orders by status, order detail with timeline |
| `lib/src/features/banner/`, `category/`, `notification/` | Feature slices; `category/` owns the Categories tab, `notification/` the Notifications tab |
| `lib/src/features/profile/` | Presentation only: Profile tab (member card, order counters, favorites preview, cart row, settings, reset demo data) and edit profile |
| `lib/src/features/settings/` | Device preferences (app language, light or dark theme) |
| `lib/src/features/wishlist/` | Saved product ids (seeded on first launch) and the Favorites screen (opened from Profile) |
| `lib/src/features/cart/` | Cart lines (seeded), app-wide cart state, Cart screen (opened from every app bar) |
| `lib/src/features/checkout/` | Shipping, payment, vouchers, totals math, checkout and order-success screens |
| `lib/src/features/seller/` | The marketplace's shops and which ones the shopper follows (data + domain only); every product has a `sellerId`, and the shop page is in `product/presentation/shop_detail/` |
| `lib/src/features/chat/` | The Chat tab: one thread per shop plus Tuku Care support, stored on the device; mock replies by keyword (EN + VI) per side, unread counts, the app-wide `ChatUnreadController` badge |
| `lib/src/features/address/` | Address book (seeded) with pick mode for checkout |
| `lib/src/features/auth/` | Login screen + session; first launch saves the demo user, so the app opens signed in |
| `lib/src/features/home/` | Presentation only: composes banner, category and product-strip sections, each loading on its own |
| `lib/src/features/splash/`, `tutorial/`, `register/`, `bottom_tab/` | Screen flows |
| `lib/src/core/` | Constants (incl. `MockLatency`), enums, env, exceptions, failures, l10n, navigation (route constants in `routes/`), resources, usecase base, utils, shared widgets (`AppTopBar`, `BottomDock`, `CartActionButton`, `ProductTile`, states) |
| `lib/main_material_app.dart` | Provides app-wide Cubits (favorites, cart, notification badge, locale, theme mode) above the router, and `CartCountScope` for the app-bar cart badge |
| `lib/src/di/injector.dart` | Calls each feature's `<Feature>Di.config()` |

## Feature layers

| Layer | Contents |
|---|---|
| `domain/` | Entities, repository contract, usecases, `domain.dart` barrel |
| `data/` | Models (DTOs), mappers, mock, data sources, repository impl |
| `presentation/` | Screens, Cubit controllers/states, feature-local widgets |

## Dependency rule

```mermaid
flowchart LR
  presentation --> domain
  data --> domain
  featureA[featureA.domain] -->|shared concepts only| featureB[featureB.domain]
```

| Crossing features | Rule |
|---|---|
| Imports | Only the other feature's `domain/domain.dart` barrel; `home/` and `bottom_tab/` may also import its section widgets |
| Navigation | `AppRoute` route constants in `core/navigation/routes/`; `extra` is a plain value or an args class handled in `ExtraCodecConfig` |

## Data flow

```mermaid
sequenceDiagram
  participant UI
  participant Cubit
  participant UseCase
  participant Repo as Repository impl
  participant DS as Data source (mock)
  UI->>Cubit: user action
  Cubit->>UseCase: call
  UseCase->>Repo: via repository contract
  Repo->>DS: fetch
  DS-->>Repo: models
  Repo-->>UseCase: Either<Failure, Entity>
  UseCase-->>Cubit: Either<Failure, Entity>
  Cubit-->>UI: emit new state
```

`data/mock/*` stands in for a real API; swapping it only touches that feature's `data` layer.

## Backend DB design

| Resource | Link |
|---|---|
| DB design (Google Drive) | https://drive.google.com/file/d/1vY04Wm6R2z69D4JhJ8cdIqszU7TTXFpA/view?usp=sharing |
