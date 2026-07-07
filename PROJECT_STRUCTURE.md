# Flutter MVVM Project Structure Guide

This project is a Flutter customer delivery app similar to the Lalamove Malaysia customer app.

The architecture used in this project is **MVVM**, not Clean Architecture.

The project should be developed step by step.
Do not create all feature folders from the beginning.
Create a feature folder only when we officially start implementing that feature.

---

## Main Rules

* Use **feature-first MVVM architecture**.
* Use **Cubit** from `flutter_bloc` as the ViewModel layer.
* Use **GoRouter** for navigation.
* Use **GetIt** for dependency injection.
* Use **Dio** for API calls.
* Use **Dartz Either** for success/failure handling.
* Use **Logger** for debugging.
* Use **SharedPreferences** only for simple non-sensitive data.
* Use secure storage for tokens and sensitive session data if added later.
* Do not use Clean Architecture folders such as `domain`, `entities`, or `usecases`.
* Do not create empty folders or files unless they are needed now.
* Do not create feature folders before the feature is requested.
* Follow lowercase `snake_case` naming for all files and folders.

---

## Base Project Structure

The project should start with this general structure:

```txt
lib/
  main.dart

  app/
    app.dart
    bootstrap.dart

    router/
      app_router.dart
      route_names.dart

    di/
      service_locator.dart

  core/
    constants/
      api_endpoints.dart
      app_constants.dart
      storage_keys.dart

    network/
      dio_client.dart
      dio_interceptor.dart
      request_handler.dart

    errors/
      failure.dart
      server_failure.dart

    storage/
      app_preferences.dart

    services/
      firebase_messaging_service.dart
      google_sign_in_service.dart
      url_launcher_service.dart

    utils/
      validators.dart
      logger.dart
      date_time_formatter.dart
      app_extensions.dart

    theme/
      app_colors.dart
      app_text_styles.dart
      app_theme.dart

    widgets/
      app_button.dart
      app_text_field.dart
      app_loading_indicator.dart
      app_error_widget.dart
      cached_image_widget.dart

  features/
```

The `features/` folder should stay empty at first unless we are currently implementing a feature.

Do not create folders such as:

```txt
auth/
booking/
orders/
profile/
payment/
notifications/
```

until they are actually needed.

---

## Feature Creation Rule

Whenever we start a new feature, create only that feature folder.

Each feature should follow this structure:

```txt
features/
  feature_name/
    data/
      datasources/
      models/
      repositories/

    presentation/
      view_models/
      views/
      widgets/
```

Do not create all files inside these folders automatically.
Create only the files needed for the current task or current screen.

---

## MVVM Mapping

This project uses MVVM as follows:

| MVVM Concept | Project Folder                                    |
| ------------ | ------------------------------------------------- |
| Model        | `data/models/`                                    |
| View         | `presentation/views/` and `presentation/widgets/` |
| ViewModel    | `presentation/view_models/`                       |
| Repository   | `data/repositories/`                              |
| Data Source  | `data/datasources/`                               |

Cubit is considered the ViewModel.

---

## data Folder Rules

The `data` folder is responsible for data handling.

It may contain:

```txt
data/
  datasources/
  models/
  repositories/
```

### datasources/

Data sources are responsible for communicating directly with external or local services.

Examples:

```txt
feature_name_remote_data_source.dart
feature_name_local_data_source.dart
```

Remote data sources should use Dio.

Local data sources should use SharedPreferences or secure storage.

Views and Cubits must not call data sources directly.

---

### models/

Models represent request and response data.

Examples:

```txt
login_request_model.dart
auth_response_model.dart
create_order_request_model.dart
price_estimate_response_model.dart
```

Models should contain:

* fields
* constructors
* `fromJson`
* `toJson`

Models should not contain UI logic.

For large features, models may be organized like this:

```txt
models/
  requests/
  responses/
```

Only create `requests/` and `responses/` when the feature has enough models to justify the separation.

---

### repositories/

Repositories are the bridge between Cubits and data sources.

Each repository should usually have:

```txt
feature_name_repository.dart
feature_name_repository_impl.dart
```

The repository abstract class defines what the feature can do.

The repository implementation calls data sources and returns:

```dart
Future<Either<Failure, T>>
```

Repositories should handle API failures through the shared request handler.

Repositories should not directly access UI code.

Repositories should not contain navigation logic.

---

## presentation Folder Rules

The `presentation` folder is responsible for UI and ViewModels.

It may contain:

```txt
presentation/
  view_models/
  views/
  widgets/
```

---

### view_models/

This is the ViewModel layer.

Cubit should be placed here.

Example:

```txt
view_models/
  login/
    login_cubit.dart
    login_state.dart
```

Cubit responsibilities:

* call repository methods
* emit loading, success, and failure states
* hold screen state when needed
* prepare data for the View
* handle simple validation when appropriate

Cubit should not:

* call Dio directly
* know API endpoints
* manually build API headers
* save tokens directly if this can be handled by a local data source
* contain large UI code
* contain complex navigation logic

---

### views/

Views are full screens or pages.

Example:

```txt
views/
  login_view.dart
  order_summary_view.dart
```

Views should:

* display UI
* use BlocBuilder, BlocListener, or BlocConsumer
* show loading states
* show error messages
* navigate based on Cubit states when needed

Views should not:

* call APIs directly
* directly access repositories
* directly save tokens
* contain business logic

---

### widgets/

Widgets are reusable UI parts inside one feature.

Example:

```txt
widgets/
  login_form.dart
  password_text_field.dart
  vehicle_card.dart
```

If a widget is used only inside one feature, keep it inside that feature.

If a widget is reused by many features, move it to:

```txt
core/widgets/
```

---

## Core Folder Rules

The `core/` folder contains shared code used by many features.

Core may contain:

```txt
core/
  constants/
  network/
  errors/
  storage/
  services/
  utils/
  theme/
  widgets/
```

Do not put feature-specific code inside `core`.

Bad examples:

```txt
core/models/auth_response_model.dart
core/cubits/booking_cubit.dart
core/repositories/order_repository.dart
```

Good examples:

```txt
core/network/dio_client.dart
core/errors/failure.dart
core/widgets/app_button.dart
core/theme/app_theme.dart
```

---

## App Folder Rules

The `app/` folder contains app-level configuration.

It may contain:

```txt
app/
  app.dart
  bootstrap.dart
  router/
  di/
```

### app.dart

Contains the main app widget, usually `MaterialApp.router`.

### bootstrap.dart

Handles app initialization before running the app.

Examples:

* Firebase initialization
* dependency injection setup
* preferences initialization
* logger setup

### router/

Contains GoRouter configuration.

Use:

```txt
app_router.dart
route_names.dart
```

Do not hardcode route strings inside views.

Bad:

```dart
context.go('/login');
```

Good:

```dart
context.goNamed(RouteNames.login);
```

### di/

Contains GetIt dependency injection setup.

Use:

```txt
service_locator.dart
```

Register:

* DioClient
* repositories
* data sources
* services
* Cubits if needed

---

## Dependency Injection Rules

Do not call `getIt` inside repository methods.

Bad:

```dart
getIt.get<DioClient>().post(...)
```

Good:

```dart
class FeatureRepositoryImpl implements FeatureRepository {
  final FeatureRemoteDataSource remoteDataSource;

  FeatureRepositoryImpl({
    required this.remoteDataSource,
  });
}
```

Dependencies should be passed through constructors.

Register dependencies in:

```txt
app/di/service_locator.dart
```

---

## Network Rules

All API endpoints should be stored in:

```txt
core/constants/api_endpoints.dart
```

All Dio setup should be stored in:

```txt
core/network/dio_client.dart
```

All Dio interceptors should be stored in:

```txt
core/network/dio_interceptor.dart
```

All shared request handling should be stored in:

```txt
core/network/request_handler.dart
```

All failure classes should be stored in:

```txt
core/errors/
```

Do not repeat try/catch logic in every repository method.

Use a shared request handler when possible.

---

## Storage Rules

Use SharedPreferences only for simple non-sensitive data such as:

* onboarding seen
* language
* theme
* simple app preferences

Do not store sensitive tokens in SharedPreferences if secure storage is available.

Sensitive data includes:

* auth token
* refresh token
* private user/session data

---

## Naming Rules

Use lowercase `snake_case` for folders and files.

Good:

```txt
login_view.dart
auth_repository_impl.dart
reset_password_request_model.dart
```

Bad:

```txt
LoginView.dart
AuthRepoImpl.dart
ResetPasswordModel.dart
Data/
Presentation/
Repos/
```

Use clear full names.

Good:

```txt
repository
repositories
view_models
```

Avoid vague names.

Bad:

```txt
repo
repos
manager
```

---

## Cursor Development Workflow

When implementing a new screen or feature:

1. Do not guess all app features in advance.
2. Wait until the feature or screen is requested.
3. Analyze the provided Figma screen or prompt.
4. Identify the needed feature name.
5. Create only the required folder and files for that feature.
6. Follow MVVM structure.
7. Keep UI in `views/` and `widgets/`.
8. Keep Cubit logic in `view_models/`.
9. Keep API/data logic in `data/`.
10. Reuse shared widgets and services from `core/` when appropriate.

---

## Important Rule

This project should stay practical and simple.

Do not over-engineer.

Do not create unnecessary layers.

Do not create all features at once.

Do not create unused files.

Start with the current screen or feature only, then expand step by step.
