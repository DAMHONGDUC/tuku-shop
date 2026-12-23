# Code style rules

| Rule | Reason | Example |
|---|---|---|
| Controllers are Cubits named `<Screen>Controller`; state is a `part` file `<screen>_state.dart` | Existing pattern in every screen | `my_order_controller.dart` + `part 'my_order_state.dart'` |
| States extend `Equatable` | Correct `bloc_test` comparisons and rebuilds | `MyOrderState` |
| Spacing uses `SDSpacingConstant`; a page's sides use `SDDimension.gutter` | One spacing ladder, scaled to the screen | `SDSpacingConstant.h16` |
| Text styles use `SDTextStyle`; icons use `SDIcon` | Consistent typography and icon sizing | `SDTextStyle.body(colors)` |
| Colours are roles in `context.palette` (`AppPalette`), never `AppColors` in a screen | Light and dark stay in step | `context.palette.ink` |
| A builder, `build` or getter that gives a widget has a body with `return`, or the widget is passed itself; never `=>` | Owner's rule; `packages/mobile-system-design-kit/flutter/tool/widget_bodies.sh lib test` checks it | `builder: (context, state) { return …; }` |
| Buttons, cards, chips, fields, sheets, dialogs and notices are the kit's `SD…` widgets | One look across apps | `SDButton`, `SDSheet`, `SDNotice` |
| User-facing strings go through ARB files, read with `context.loc` | Supports `en` and `vi` | `context.loc.app_name` |
| Imports use the package form `package:tuku_shop/...` | Matches the whole codebase | `import 'package:tuku_shop/src/core/core.dart';` |
| File names are snake_case of the class | Findable by class name | `OrderRepositoryImpl` → `order_repository_impl.dart` |

## Never

| Don't | Instead |
|---|---|
| Put business logic in widgets | Move it to the Cubit or a usecase |
| Call a data source or repository from a Cubit | Call a usecase |
| Restyle or copy a kit widget | Build what the kit lacks in `lib/src/core/widgets/` from its tokens, or add it to the kit |
