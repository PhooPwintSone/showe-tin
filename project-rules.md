# Project Rules - Blog App (Flutter)

This document defines the coding standards, architecture, conventions, and development guidelines for this codebase. All contributions must adhere to these rules.

## Table of Contents

- [1. Tech Stack & Dependencies](#1-tech-stack--dependencies)
- [2. Project Configuration](#2-project-configuration)
- [3. Directory Structure & File Organization](#3-directory-structure--file-organization)
- [4. Architectural Patterns](#4-architectural-patterns)
- [5. Naming Conventions](#5-naming-conventions)
- [6. State Management Rules](#6-state-management-rules)
- [7. Error Handling Rules](#7-error-handling-rules)
- [8. Dependency Injection Rules](#8-dependency-injection-rules)
- [9. Data Layer Rules](#9-data-layer-rules)
- [10. Domain Layer Rules](#10-domain-layer-rules)
- [11. Presentation Layer Rules](#11-presentation-layer-rules)
- [12. UI & Theming Rules](#12-ui--theming-rules)
- [13. Code Style, Formatting & Linting](#13-code-style-formatting--linting)
- [14. Development Workflow](#14-development-workflow)
- [15. Critical Constraints & Gotchas](#15-critical-constraints--gotchas)

---

## 1. Tech Stack & Dependencies

### Core Framework
- **Flutter** - Cross-platform UI framework
- **Dart SDK**: `^3.12.1` (strictly required)

### State Management
- **flutter_bloc** (`^9.1.1`) - BLoC/Cubit pattern for state management

### Dependency Injection
- **get_it** (`^9.2.1`) - Service locator pattern

### Backend & Data
- **supabase_flutter** (`^2.17.2`) - Supabase (Auth, PostgreSQL, Storage)
- **hive_ce** (`^2.8.2`) & **hive_ce_flutter** (`^2.1.0`) - Local offline caching
- **fpdart** (`^1.2.0`) - Functional programming (Either for error handling)
- **internet_connection_checker_plus** (`^3.1.2`) - Network connectivity detection
- **path_provider** (`^2.1.0`) - File system paths

### UI & Utilities
- **cupertino_icons** (`^1.0.8`) - iOS-style icons
- **dotted_border** (`^2.1.0`) - Dashed/dotted border UI
- **image_picker** (`^1.2.3`) - Camera/gallery image selection
- **uuid** (`^4.6.0`) - Unique ID generation
- **intl** (`^0.20.3`) - Date/time formatting

### Development
- **flutter_lints** (`^6.0.0`) - Recommended Flutter linting rules

---

## 2. Project Configuration

### Linting Configuration
- **File**: `analysis_options.yaml`
- **Base**: Extends `package:flutter_lints/flutter.yaml`
- **Rule**: No custom lint overrides enabled. Adhere to default Flutter lints.
- **Enforcement**: Run `flutter analyze` before committing. All warnings must be addressed unless explicitly justified.

### Code Generation
- **NO code generation tools** are configured (no `build_runner`, `freezed`, `json_serializable`).
- **DO NOT** generate or commit `.g.dart`, `.freezed.dart`, or similar generated files.
- All serialization must be written manually (`fromJson`/`toJson`).

### Secrets
- Supabase credentials must live in `lib/core/secrets/supabase_secrets.dart` via `SupabaseSecrets` class.
- **NEVER** hardcode API keys, URLs, or secrets in source files.
- Use the existing secrets abstraction.

---

## 3. Directory Structure & File Organization

The project follows a **feature-first** structure with Clean Architecture layers.

```text
lib/
├── bloc/                              # TOP-LEVEL AUTH BLoC (Presentation State)
│   ├── auth_bloc.dart                 # Auth BLoC orchestration
│   ├── auth_event.dart                # Auth events (part of auth_bloc)
│   └── auth_state.dart                # Auth states (part of auth_bloc)
│
├── core/                              # SHARED CROSS-CUTTING CONCERNS
│   ├── common/
│   │   ├── cubits/
│   │   │   └── app_user/              # Global app user session state
│   │   │       ├── app_user_cubit.dart
│   │   │       └── app_user_state.dart
│   │   ├── entities/
│   │   │   └── user.dart              # Shared domain User entity
│   │   ├── network/
│   │   │   ├── connection_checker.dart        # Network checker contract
│   │   │   └── connection_checker_impl.dart   # Network checker implementation
│   │   ├── responsive/
│   │   │   └── constrained_scaffold.dart      # Constrained responsive scaffold
│   │   └── widgets/
│   │       ├── loader.dart                    # Reusable loading indicator
│   │       └── responsive_image_sizer.dart    # Responsive image wrapper
│   │
│   ├── error/
│   │   ├── exception.dart             # Data-layer exceptions (ServerException)
│   │   └── failures.dart              # Domain-layer failure class
│   │
│   ├── secrets/
│   │   └── supabase_secrets.dart      # Supabase credentials (abstraction)
│   │
│   ├── theme/
│   │   ├── app_pallete.dart           # Color palette constants
│   │   └── app_theme.dart             # App theme configuration
│   │
│   ├── usecase/
│   │   └── usecase.dart               # Base Usecase contract + NoParam
│   │
│   └── utils/                         # Helper/utility functions (if any)
│
├── features/                          # FEATURE MODULES
│   ├── auth/                          # AUTHENTICATION FEATURE
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── auth_remote_datasource.dart      # Remote datasource contract
│   │   │   │   └── auth_remote_datasource_impl.dart # Remote datasource impl
│   │   │   ├── models/
│   │   │   │   └── user_model.dart                 # Auth data model
│   │   │   └── repositories/
│   │   │       └── auth_repo_impl.dart             # Repository implementation
│   │   │
│   │   ├── domain/
│   │   │   ├── repository/
│   │   │   │   └── auth_repo.dart                  # Repository contract (interface)
│   │   │   └── usecases/
│   │   │       ├── current_user.dart               # Get current user
│   │   │       ├── user_sign_in.dart               # Sign in
│   │   │       ├── user_sign_out.dart              # Sign out
│   │   │       └── user_sign_up.dart               # Sign up
│   │   │
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── signin_page.dart                # Sign in screen
│   │       │   └── signup_page.dart                # Sign up screen
│   │       └── widgets/
│   │           ├── auth_gradient_btn.dart          # Gradient auth button
│   │           └── auth_textfield.dart             # Auth input field
│   │
│   └── blog/                          # BLOG FEATURE (Posts, Reactions)
│       ├── data/
│       │   ├── datasources/
│       │   │   ├── blog_local_datasource.dart           # Local (Hive) contract
│       │   │   ├── blog_local_datasource_impl.dart      # Local (Hive) impl
│       │   │   ├── blog_remote_datasources.dart         # Remote (Supabase) contract
│       │   │   └── blog_remote_datasources_impl.dart    # Remote (Supabase) impl
│       │   ├── models/
│       │   │   ├── blog_model.dart                      # Blog data model
│       │   │   └── reaction_model.dart                  # Reaction data model
│       │   └── repositories/
│       │       └── blog_repo_impl.dart                  # Repository implementation
│       │
│       ├── domain/
│       │   ├── entities/
│       │   │   └── blog.dart                            # Blog domain entity
│       │   ├── repository/
│       │   │   └── blog_repo.dart                       # Repository contract
│       │   └── usecases/
│       │       ├── delete_blog.dart                     # Delete blog
│       │       ├── edit_blog.dart                       # Edit blog
│       │       ├── get_all_blogs.dart                   # Get all blogs (paginated)
│       │       ├── get_user_blogs.dart                  # Get user's blogs
│       │       ├── update_reaction.dart                 # Update reaction
│       │       └── upload_blog_usecase.dart             # Upload blog
│       │
│       └── presentation/
│           ├── bloc/
│           │   ├── blog_bloc.dart                       # Blog BLoC
│           │   ├── blog_event.dart                      # Blog events
│           │   └── blog_state.dart                      # Blog states
│           ├── pages/
│           │   ├── add_blog_page.dart                   # Add new blog
│           │   ├── blog_page.dart                       # Blog list/home
│           │   ├── blog_view_page.dart                  # View single blog
│           │   └── profile_page.dart                    # User profile
│           └── widgets/                                 # Blog-specific UI components
│
├── init_dependencies.dart           # Dependency injection bootstrap & registration
└── main.dart                         # Application entry point
```

### Directory Rules

1. **`lib/bloc/`** - Presentation state for auth only. This is the canonical location for `AuthBloc`. Do NOT move it into `features/auth/presentation/bloc/` unless refactoring the entire convention.
2. **`lib/core/`** - Truly shared, cross-feature code only. If code is used by a single feature, keep it in that feature.
3. **`lib/core/common/`** - Reusable app-wide primitives: shared entities, widgets, cubits, responsive utilities, network helpers.
4. **`lib/core/error/`** - Error/failure abstractions used across all layers.
5. **`lib/core/usecase/`** - Base contracts for domain use cases.
6. **`lib/core/theme/`** - Global theming (colors, theme data). No feature-specific theme here.
7. **`features/*/data/`** - Implements domain contracts. Contains datasources, models, repositories. Depends on external libs (Supabase, Hive), may throw `ServerException`.
8. **`features/*/domain/`** - Pure business logic. No Flutter, no external data source imports. Only Dart types, entities, repository contracts, use cases.
9. **`features/*/presentation/`** - UI layer. Widgets, pages, BLoCs/Cubits. Depends on domain (use cases), never directly on data layer implementations.
10. **One class per file** (strongly preferred). Exceptions only for tightly coupled small types (events/states with `part`/`part of` are co-located logically).

---

## 4. Architectural Patterns

This codebase follows **Clean Architecture** with three layers: **Domain (innermost)**, **Data (middle)**, **Presentation (outermost)**.

### Layer Dependencies (Unidirectional)

```
Presentation → Domain → (no inward deps)
                ↑
              Data implements Domain contracts
```

- **Presentation** depends on **Domain** (use cases, entities)
- **Data** depends on **Domain** (implements repository interfaces), and on external sources (Supabase, Hive)
- **Domain** depends on **nothing** outside `core/error`, `core/usecase`, and Dart core

### 4.1 Repository Pattern

- **Contract**: Define `abstract interface class` in `domain/repository/` (e.g., `AuthRepo`, `BlogRepo`)
- **Implementation**: Create `*RepoImpl` in `data/repositories/` implementing the contract
- **Responsibility**: Orchestrate data sources, check connectivity, map exceptions to `Failures` (via `Either`), decide remote vs local strategy
- **Rule**: Repositories never expose data models to presentation; map to domain entities

### 4.2 Use Case Pattern

- **Base Contract**: `Usecase<SuccessType, Param>` in `core/usecase/usecase.dart`
  ```dart
  abstract interface class Usecase<SuccessType, Param> {
    Future<Either<Failures, SuccessType>> call(Param param);
  }
  class NoParam {}
  ```
- **Implementation**: One use case per business action (single responsibility)
- **Naming**: VerbNoun (e.g., `UserSignUp`, `GetAllBlogs`, `UpdateReaction`, `DeleteBlog`)
- **Location**: `features/*/domain/usecases/`
- **Rule**: Use cases are callable via `call()` and return `Future<Either<Failures, Success>>`

### 4.3 Data Source Pattern

- **Contracts**: `abstract interface class` in `data/datasources/` (e.g., `AuthRemoteDatasource`, `BlogRemoteDatasources`, `BlogLocalDatasource`)
- **Implementations**: `*Impl` suffix (e.g., `AuthRemoteDatasourceImpl`, `BlogRemoteDatasourcesImpl`, `BlogLocalDatasourceImpl`)
- **Separation**: Remote (network/external) vs Local (cache/storage) are separate data sources
- **Rule**: Data sources throw `ServerException` on failures; repositories catch and convert to `Failures`

### 4.4 Offline-First Strategy (Blog Feature)

- **Dual sources**: `BlogRemoteDatasources` (Supabase) + `BlogLocalDatasource` (Hive CE, box `'blogs'`)
- **Coordination**: Handled in `BlogRepoImpl` using `ConnectionChecker`
- **Rule**: When modifying blog data flow, preserve remote+local split and respect DI wiring

---

## 5. Naming Conventions

All names must follow these conventions strictly.

| Element | Convention | Examples |
|---|---|---|
| **Files** | `snake_case.dart` | `auth_remote_datasource.dart`, `app_user_cubit.dart`, `constrained_scaffold.dart` |
| **Classes** | `PascalCase` | `AuthBloc`, `AppUserCubit`, `AuthRepoImpl`, `BlogModel`, `Loader` |
| **Abstract Interfaces** | `PascalCase` (no `I` prefix) | `AuthRepo`, `Usecase`, `AuthRemoteDatasource`, `BlogRepo`, `ConnectionChecker` |
| **Implementations** | `ClassNameImpl` | `AuthRepoImpl`, `AuthRemoteDatasourceImpl`, `BlogRemoteDatasourcesImpl`, `BlogLocalDatasourceImpl`, `ConnectionCheckerImpl` |
| **Methods/Functions** | `camelCase` | `signUpWithEmailPassword`, `uploadBlog`, `getAllBlogs`, `_onAuthSignUp` |
| **Variables/Fields** | `camelCase` | `userId`, `blogData`, `serviceLocator`, `currentState` |
| **Private Members** | `_camelCase` (leading underscore) | `_userSignUp`, `_currentPage`, `_isFetching`, `_initAuth` |
| **Getters/Setters** | `camelCase` | `currentUserSession` |
| **Constants (static)** | `camelCase` or follow class style | `AppPallete.gradient1`, `AppTheme.lightThemeMode` |
| **BLoC Events** | `PascalCase` (feature-prefixed) | `AuthSignUp`, `AuthSignIn`, `AuthIsUserLoggedIn`, `AuthSignOut`, `BlogUpload`, `BlogGetAllBlogs`, `BlogDeletEvent`, `BlogEditEvent`, `BlogLoadMoreBlogs`, `BlogGetUserBlogs`, `BlogUpdateReaction` |
| **BLoC States** | `PascalCase` (state-suffixed) | `AuthInitial`, `AuthLoading`, `AuthSuccess`, `AuthFailure`, `BlogInitial`, `BlogLoading`, `BlogDisplaySuccess`, `BlogUploadSuccess`, `BlogFailure`, `AppUserInitial`, `AppUserLoggedIn` |
| **Params/DTOs** | `PascalCase` + `Param`/`Params` | `UserSignUpParam`, `UserSignInParam`, `GetAllBlogsParams`, `DeleteBlogParams`, `EditBlogParams`, `UpdateReactionParams`, `UploadBlogParamas` *(see gotcha below)* |
| **Hive Box Names** | Lowercase string literal | `'blogs'` |
| **Assets/Images** | `snake_case` (if added) | `profile_avatar.png` |

### Naming Consistency Rules

- **Prefer clarity over brevity**. Names must describe intent.
- **Avoid abbreviations** unless extremely common (e.g., `id`, `url`, `UI` not in code).
- **Event names** should be in past/imperative form describing user/action: `BlogUpload`, `BlogDeleteEvent`, `BlogEditEvent`.
- **State names** should describe UI state: `Loading`, `Success`, `Failure`, `Initial`, `DisplaySuccess`.

### Known Naming Inconsistencies (Preserve Carefully)

The following exist in the codebase and should **NOT** be "fixed" in isolation without updating all call sites:

1. `singUpWithEmailPassword`, `singninWithEmailPassword` (datasource) - "sing"/"singnin" vs "sign"/"signin"
2. `signUpwithEmailPassword`, `signInwithPassword` (repository) - lowercase 'w' in 'with'
3. `UploadBlogParamas` (params class) - misspelled "Params"

If refactoring any of these, update the interface, implementation, use cases, and all call sites atomically in the same change.

---

## 6. State Management Rules

Use **flutter_bloc** with BLoC for complex flows, Cubit for simple state.

### 6.1 BLoC Rules

- **Location**:
  - `AuthBloc`: `lib/bloc/` (canonical, do not relocate)
  - `BlogBloc`: `features/blog/presentation/bloc/`
- **Structure**: Events and States in separate files (`blog_event.dart`, `blog_state.dart`) with `part`/`part of` linking to bloc file (as currently implemented).
- **Event base class**: Always define a base `AuthEvent` / `BlogEvent` (abstract or sealed where appropriate).
- **State base class**: Define base state (`AuthState`, `BlogState`).
- **Loading behavior**: AuthBloc emits `AuthLoading()` on every `AuthEvent` (global loading). Preserve this behavior if modifying AuthBloc. BlogBloc emits loading selectively per event.
- **Handler naming**: Private handlers prefixed `_on` (e.g., `_onAuthSignUp`, `_ongetAllBlogs`, `_onDeleteBlog`, `_onLoadMoreBlogs`).
- **Emit pattern**: Use `Emitter<State>`; never call `setState` in BLoCs.
- **Side effects**: Keep BLoCs side-effect free except state emission and delegating to use cases. Coordinate cross-state (e.g., AuthBloc updating `AppUserCubit`) via injected dependencies.
- **Pagination**: For paginated lists, track `_currentPage`, `_isFetching`, and `hasReachedMax`. Page size is 10 (must match remote datasource). Guards: return early if fetching or reached max or wrong state.
- **Optimistic updates**: Only when safe and revertible. Current delete in BlogBloc updates list in current state (acceptable pattern here).

### 6.2 Cubit Rules

- **Location**: Shared cubits in `core/common/cubits/`, feature cubits in `features/*/presentation/cubit/` (if created).
- **Current**: `AppUserCubit` (`core/common/cubits/app_user/`) manages global authenticated user (`AppUserInitial` | `AppUserLoggedIn`).
- **Responsibility**: Simple state transitions (no complex event streams). Prefer Cubit over BLoC for atomic state changes.
- **Sync rule**: `AuthBloc` is responsible for syncing auth results to `AppUserCubit` via `_emitAuthSuccess` and clearing on sign out.

### 6.3 Provider Usage (main.dart)

- Use `MultiBlocProvider` at root to provide global state (`AuthBloc`, `AppUserCubit`, `BlogBloc`).
- **Critical**: `AuthBloc` is currently provided twice (lines creating same GetIt instance twice). This is redundant but functionally correct. If cleaning up, remove duplicate provider—do not create separate instances.
- **Initialization event**: On `AuthBloc` creation, dispatch `AuthIsUserLoggedIn()` to restore session state.
- **Routing**: Use `BlocSelector<AppUserCubit, AppUserState, bool>` to derive auth state for navigation (selector checks `state is AppUserLoggedIn`).

---

## 7. Error Handling Rules

All business operations must use **functional error handling** with `fpdart.Either`.

### 7.1 Failure & Exception Definitions

- **Failures** (`core/error/failures.dart`): Base class
  ```dart
  class Failures {
    final String message;
    Failures([this.message = 'An unexpected error occurs']);
  }
  ```
- **ServerException** (`core/error/exception.dart`): Data-layer exception
  ```dart
  class ServerException implements Exception {
    final String message;
    const ServerException({required this.message});
  }
  ```
- **Rule**: Keep failures simple and user-facing (string message). Extend `Failures` only if you need typed failure categories (not currently used).

### 7.2 Either Pattern

- **Return type**: `Future<Either<Failures, SuccessType>>` for all use cases and repository methods that can fail.
- **Data layer**: Catch exceptions and wrap as `ServerException(message: e.toString())` or let propagate to repository. Repository catches and maps to `Left(Failures(message: ...))`.
- **Consumption**: Always use `.fold((failure) => ..., (success) => ...)` in BLoCs/Cubits/UI. Never access left/right directly without fold.
- **Left = Failure** (error path), **Right = Success** (happy path).

### 7.3 Mapping Rules

- **Datasource → Repository**: Datasources throw `ServerException`. Repositories catch and return `Left(Failures(e.message))`.
- **Repository → UseCase**: Pass through `Either` (no additional mapping unless transforming).
- **UseCase → Presentation**: Pass through `Either`.

---

## 8. Dependency Injection Rules

Use **GetIt** service locator (`serviceLocator = GetIt.instance`).

### 8.1 Registration Strategy

| Type | Registration | Rationale |
|---|---|---|
| **SupabaseClient, Hive Box('blogs')** | `registerLazySingleton<T>()` | Long-lived, app-wide singletons |
| **AppUserCubit, AuthBloc, BlogBloc** | `registerLazySingleton<T>()` | Global state holders, live for app lifetime |
| **Datasources (remote/local)** | `registerFactory<T>()` | Stateless, can be recreated if needed |
| **Repositories** | `registerFactory<T>()` | Stateless orchestrators |
| **Use Cases** | `registerFactory<T>()` | Stateless, cheap to instantiate |
| **Core services (InternetConnection, ConnectionChecker)** | `registerFactory<T>()` | Transient utilities |

### 8.2 Initialization Order (MANDATORY)

`initDependencies()` in `init_dependencies.dart` must follow this exact order:

1. **Supabase.initialize()** (FIRST) — with `url` and `publishableKey` from `SupabaseSecrets`
2. **Hive.initFlutter()** → **Hive.openBox('blogs')** → register `Box` as `LazySingleton<Box>`
3. **Register core services**: `SupabaseClient` (`supabase.client`), `InternetConnection()`, `ConnectionCheckerImpl` (depends on `InternetConnection`)
4. **Register features**: `_initAuth()` then `_initBlog()` (order: auth before blog is not strictly required but current convention)

**Rule**: Never reorder steps 1–3. Hive box must be opened and registered before blog dependencies that need it.

### 8.3 Feature Registration Rules

- **Auth** (`_initAuth()`): Register datasource → repository → use cases (4: UserSignUp, UserSignIn, UserSignOut, CurrentUser) → `AppUserCubit` (lazy singleton) → `AuthBloc` (lazy singleton, depends on all above)
- **Blog** (`_initBlog()`): Use cascade `..registerFactory` for readability. Register remote datasource → local datasource → repository (depends on both + connection checker) → all use cases (UploadBlog, GetAllBlogs, DeleteBlog, EditBlog, UpdateReaction, GetUserBlogs) → `BlogBloc` (lazy singleton)

### 8.4 Access Rules

- Always retrieve via `serviceLocator<T>()` or `serviceLocator<Type>()`
- Prefer typed access: `serviceLocator<BlogRepo>()` over untyped where clarity helps
- In BLoCs/widgets, inject via constructor (never access serviceLocator directly inside UI build methods except in exceptional DI wiring locations)

---

## 9. Data Layer Rules

### 9.1 Data Sources

- **Interface**: `abstract interface class` in `data/datasources/`
- **Implementation**: `*Impl` suffix, implements interface
- **Error handling**: Catch and rethrow as `ServerException(message: e.toString())`. Do NOT swallow exceptions.
- **Supabase usage**: Use `supabaseClient` injected via constructor
- **Platform handling**: For file uploads (images), handle `kIsWeb` vs mobile (as in `uploadBlogImage` - web uses `readAsBytes()` + `uploadBinary`, mobile uses `File(image.path)` + `upload`)
- **Query patterns**: Use Supabase query builder (`.from()`, `.select()`, `.insert()`, `.update()`, `.delete()`, `.eq()`, `.range()`, `.order()`)
- **Image storage**: Blog images stored in bucket `'blog_images'`. Public URL via `getPublicUrl()`. On delete, extract `imagePath = imageUrl.split('/').last` and call `storage.from('blog_images').remove([imagePath])`.

### 9.2 Models

- **Location**: `features/*/data/models/`
- **Responsibility**: Map between external API/DB format and domain. Include `fromJson(Map<String, dynamic>)`, `toJson()` (manual, no codegen)
- **Naming**: `*Model` suffix (e.g., `UserModel`, `BlogModel`, `ReactionModel`)
- **Immutability**: Use `final` fields. Provide `copyWith(...)` for updates.
- **Null safety**: Handle nullable DB fields explicitly. Parse types safely.
- **Mapping to domain**: Models should be convertible to domain entities (either via `toEntity()` method or by repository mapping). Current codebase maps in repository/usage as needed.

### 9.3 Repository Implementations

- **Constructor injection**: Accept datasources and `ConnectionChecker` via constructor
- **Logic**: Coordinate remote/local, apply business rules, connectivity checks
- **Error mapping**: `try/catch`, return `Left(Failures(e.message))` on any `ServerException` or unexpected error
- **Offline-first**: For blog, prefer local when offline? (Check `ConnectionChecker`). Follow existing implementation pattern in `BlogRepoImpl`.
- **No UI logic**: Repositories must be pure data orchestration.

---

## 10. Domain Layer Rules

Domain layer is **pure Dart** - NO Flutter imports, NO external data sources (Supabase, Hive, etc.).

### 10.1 Entities

- **Location**: `features/*/domain/entities/` or shared in `core/common/entities/`
- **Shared**: `User` entity lives in `core/common/entities/user.dart` (used by auth domain)
- **Immutability**: `final` fields, simple data classes
- **Rule**: Entities represent core business objects, independent of API/DB schema

### 10.2 Repository Contracts

- **Location**: `features/*/domain/repository/`
- **Type**: `abstract interface class`
- **Return types**: Always `Future<Either<Failures, T>>` for operations that can fail
- **Method naming**: Use domain language (e.g., `signInwithPassword`, `currentUser`, `getAllBlogs`, `uploadBlog`)
- **Rule**: Contracts define what, not how.

### 10.3 Use Cases

- **Location**: `features/*/domain/usecases/`
- **Base**: Implement `Usecase<SuccessType, Param>`
- **Params class**: For parameterized use cases, define inner/standalone `Param` class with required fields (e.g., `UserSignUpParam`, `GetAllBlogsParams`)
- **NoParam**: Use `NoParam()` for zero-arg operations (`CurrentUser`, `UserSignOut`)
- **Constructor**: Inject repository via constructor (depend on abstraction)
- **Execution**: Implement `call(Param param)` returning `Future<Either<Failures, SuccessType>>`
- **Rule**: One use case = one business operation. Keep thin (delegate to repository).

---

## 11. Presentation Layer Rules

### 11.1 Widgets

- **StatelessWidget preferred** when no local mutable state. Use `StatefulWidget` only for local UI state (e.g., password visibility toggle, form focus, animations).
- **Constructor**: Always call `super.key`. Use `const` constructors where possible.
- **Build method**: Keep build methods small and readable. Extract complex widgets into smaller private/stateless widgets.
- **Imports**: Import Flutter/material, theme, feature widgets. Never import data/datasource implementations directly.
- **Separation**: Pages in `pages/`, reusable feature widgets in `widgets/`.

### 11.2 Pages

- **Location**: `features/*/presentation/pages/`
- **Naming**: `*Page` suffix (e.g., `SigninPage`, `SignupPage`, `BlogPage`, `AddBlogPage`, `BlogViewPage`, `ProfilePage`)
- **Responsibility**: Screen-level composition, BLoC/Cubit listeners/selectors, navigation
- **State access**: Use `BlocBuilder`, `BlocListener`, `BlocConsumer`, or `BlocSelector` as appropriate. Prefer `BlocSelector` for derived values (as in `MyApp` routing).

### 11.3 Forms & Validation

- **AuthTextfield**: Stateful widget managing password visibility locally (`isObscure`). Validation returns `" ${hintText} is missing !"` if empty. Uses `obscuringCharacter: "*"`. Preserve this validation pattern for auth forms.
- **Form handling**: Use `Form` widget with `GlobalKey<FormState>` for form-level validation where multiple fields exist.

### 11.4 Responsive Design

- **`ConstrainedScaffold`** (`core/common/responsive/constrained_scaffold.dart`): Centered content with `maxWidth: 750` by default. Use for layouts that should be constrained on large screens (web/tablet).
- **`ResponsiveImageSizer`**: Mobile (<600px width): fixed height `SizedBox`, else `AspectRatio(16/9)`. Use for image display.
- **`MediaQuery`**: Use for ad-hoc responsive breakpoints when needed.

---

## 12. UI & Theming Rules

### 12.1 Theme

- **Centralized**: All theming in `core/theme/`
- **`AppPallete`** (`app_pallete.dart`): Color constants only. Use `static const Color`. Document intent with comments (as present).
- **`AppTheme`** (`app_theme.dart`): ThemeData configuration. Exports `lightThemeMode`. Global input decoration, app bar, chip themes defined here.
- **Usage**: Never hardcode colors in widgets. Always reference `AppPallete.*`.

### 12.2 Common Widgets

- **`Loader`**: Use for loading states. Styled with `AppPallete.gradient1` and track `AppPallete.borderColor`, strokeWidth 3.5.
- **`ResponsiveImageSizer`**, **`ConstrainedScaffold`**: Reuse over duplicating responsive logic.

### 12.3 Button Styling

- **`AuthGradientBtn`**: Gradient container wrapping `ElevatedButton`. Gradient uses `gradient1`, `gradient2`, `gradient3` (linear, bottomLeft → topRight). Button has transparent background, no elevation/shadow, fixed size 480x55. Preserve this styling for auth CTAs.

---

## 13. Code Style, Formatting & Linting

### 13.1 General Style

- **Const correctness**: Use `const` for constructors, literals, and widgets where possible.
- **Immutability**: Prefer `final` for fields/variables. Use `const` collections where immutable.
- **Trailing commas**: Follow Dart style (recommended by flutter_lints) for better diffs.
- **Comments**: Write comments only when explaining non-obvious business logic or complex algorithms. Avoid obvious comments.
- **Line length**: Follow flutter_lints defaults.
- **Cascade notation**: Use `..` for chained registrations/methods (as in `_initBlog()`).

### 13.2 Formatting

- **Formatter**: `dart format` (Dart's built-in formatter)
- **Commands**:
  - Format: `dart format .`
  - Check: `dart format --set-exit-if-changed .`
- **Rule**: All code must be formatted with `dart format` before commit.

### 13.3 Linting

- **Linter**: `flutter analyze` using `analysis_options.yaml` (flutter_lints v6.0.0)
- **Rule**: Zero analyzer errors/warnings in committed code. If a lint must be suppressed, use targeted suppression (`// ignore: lint_name` on line, or `// ignore_for_file: lint_name` in file) with justification in rare cases.
- **Prefer fixing** over ignoring.

### 13.4 Imports

- **Order**: Dart core → Flutter → Package imports → Project imports (relative or package). Group logically with blank lines.
- **Project imports**: Use package-style imports (`package:blog_app/...`) consistently (as in codebase).
- **Unused imports**: Remove unused imports (flagged by linter).

---

## 14. Development Workflow

### 14.1 Setup & Running

```bash
# Install dependencies
flutter pub get

# Run static analysis
flutter analyze

# Format code
dart format .

# Run all tests
flutter test

# Run single test
flutter test test/<path_to_test>.dart

# Run app (debug)
flutter run
```

### 14.2 Testing Rules

- **Location**: `test/` directory
- **Framework**: `flutter_test`
- **Scope**: Unit and widget tests. Integration tests require emulator/device + external services (Supabase/Hive state) — treat as heavier.
- **Coverage**: Write tests for new business logic (use cases, repositories logic, BLoCs). UI tests for critical flows.
- **No custom test config**: No test scripts/fixtures in `pubspec.yaml`.

### 14.3 Git & Commits

- **Small, focused commits**: One logical change per commit
- **Verify before commit**: Run `flutter analyze` and `dart format .` (and tests if affected)
- **Preserve conventions**: Do not refactor unrelated code (e.g., fix typos) unless necessary and atomic

---

## 15. Critical Constraints & Gotchas

These must be respected to avoid breaking changes.

| Constraint | Location | Rule |
|---|---|---|
| **Duplicate AuthBloc provider** | `main.dart` (two providers for same GetIt instance) | Do NOT create two different instances. If refactoring, consolidate to single provider. Preserve behavior. |
| **AuthBloc location** | `lib/bloc/` | Canonical location. Do NOT move to `features/auth/presentation/bloc/` without updating entire project convention. |
| **DI initialization order** | `init_dependencies.dart` | Supabase → Hive → Core services → Features. Never reorder steps 1–3. Hive box `'blogs'` must be registered before blog feature init. |
| **No code generation** | Entire project | No `build_runner`. All `fromJson`/`toJson` manual. No `.g.dart` files. |
| **Secrets abstraction** | `core/secrets/` | Use `SupabaseSecrets` only. Never inline credentials. |
| **Offline-first coupling** | Blog feature | BlogRepoImpl coordinates remote+local + `ConnectionChecker`. Preserve this split when modifying blog data flow. |
| **Naming typos (preserve)** | Auth datasource/repo/params | `singUpWithEmailPassword`, `singninWithEmailPassword`, `signUpwithEmailPassword`, `signInwithPassword`, `UploadBlogParamas` — do not "fix" in isolation. Atomic refactor only if touching broadly. |
| **Pagination coupling** | `BlogBloc` + remote | Page size = 10. `hasReachedMax = newBlogs.length < 10`. Update both if changing limit. |
| **Auth state sync** | `AuthBloc` ↔ `AppUserCubit` | AuthBloc updates `AppUserCubit` on success and clears on sign out. UI routing depends on `AppUserCubit`. Preserve this contract. |
| **Global loading on auth events** | `AuthBloc` | Emits `AuthLoading()` for every `AuthEvent`. Do not change this behavior without understanding all consumers. |

---

**End of Project Rules**