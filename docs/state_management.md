# State Management

Deevotics One uses Provider with `ChangeNotifier` view models. The view model owns screen data and operation state. Views render that state and delegate feature operations. Keep transient widget state, such as focus or purely visual expansion, local to the widget when appropriate.

- Resolve the view model at its provider boundary and start the initial load once. Use `watch` or `select` for reactive reads and `read` for callbacks.
- Represent loading, data, empty, and failure states according to the view model's existing pattern. Clear loading state on success and failure and notify listeners after state changes.
- Match `Either<Failure, T>` results when used by the feature. Route failures through the established user feedback and preserve retry behavior.
- Reset paging when filters change. Keep active filters when refreshing after a mutation and guard against stale responses when requests overlap.
- Keep controller, listener, and provider ownership clear so disposable resources are released once.

See [dependency injection](dependency_injection.md), [patterns](patterns.md), and [testing](testing.md).
