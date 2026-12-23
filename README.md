# Tuku Shop

| | |
|---|---|
| Overview | Flutter e-commerce shopping app (*tuku* = "to buy" in Javanese), UI based on the [Kutuku Figma template](https://www.figma.com/design/MWXnUlavawxNQSMaYIsRRh/Kutuku----eCommerce-Mobile-App-UI-Kit-Figma-High-Quality-Template--Community-?node-id=0-1&p=f) |
| Demo | [Product film](assets/marketing/tuku-shop-video-1920x1080.mp4) (dark mode, 1080p 60 fps) · [YouTube thumbnail](assets/marketing/tuku-shop-youtube-thumbnail-1280x720.png) · [Upwork cover](assets/marketing/tuku-shop-upwork-cover-1000x750.png) |
| Last edit | 2026-10-27 |
| Author | Dam Hong Duc |

## Store links

| Platform | Link |
|---|---|
| App Store | Not published |
| Google Play | Not published |

## App IDs

| ID | Value |
|---|---|
| iOS bundle ID | `app.dd.tuku.shop` |
| Android app ID | `com.dd.tuku.shop` |
| Android namespace | `com.dd.tuku.shop` |

## Tech stack

| Category | Technology | Version |
|---|---|---|
| Framework | Flutter | 3.50.2 |
| Language | Dart | 3.14.2 |
| State management | flutter_bloc (Cubit) | 9.1.1 |
| Backend | None; feature data comes from `data/mock/` | - |
| Local DB | None | - |
| Special libraries | `system_design` + `system_design_media` (in-house design system, `mobile-system-design-kit` git submodule) | pinned by commit |

## Project architecture

| | |
|---|---|
| Architecture | Feature-first Clean Architecture + Cubit |
| Encryption | None |

```mermaid
flowchart TD
  subgraph Presentation
    MyOrderScreen --> MyOrderController
  end
  subgraph Domain
    GetMyOrderUsecase --> OrderRepository
  end
  subgraph Data
    OrderRepositoryImpl --> OrderRemoteDataSource
    OrderRemoteDataSource --> order_mock
  end
  MyOrderController --> GetMyOrderUsecase
  OrderRepository -.implemented by.-> OrderRepositoryImpl
```

### Combo commands

Dev first, then prod. `&&` stops at the first step that fails.

Backend and iOS:

```sh
make deploy-be-dev && make release-ios-dev && make deploy-be-prod && make release-ios-prod
```

Android:

```sh
make release-android-dev && make release-android-prod
```