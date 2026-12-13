# Design System

Use the theme under `apps/smartcutapp/lib/core/theme/`. Start with `appTheme`, `AppColors`, `AppTextStyle`, and `AppSize` for component styling and layout. The app theme supplies Inter for widget text. For custom text painting, set `AppTextStyle.fontFamily`.

Look in `lib/shared/presentation/widgets/` for reusable building blocks. Use `TextFormFieldWidget` for text and numeric input, `AutoCompleteWidget` for searchable choices, `DataTableWidget` for tabular UI where it fits, and `DialogHeaderWidget` in dialogs. Pass validation and selection callbacks through wrappers. Use existing enum extensions for status labels and colors.

`BasePage` supplies the title and navigation controls for shell screens. Use `BaseStatefulScreen`, `ScreenType`, and the responsive helpers where appropriate. Check that forms, tables, and dialogs fit the relevant window sizes and text scales. Use the existing loading, empty, and error treatments so each screen communicates its current state. See [accessibility](accessibility.md).
