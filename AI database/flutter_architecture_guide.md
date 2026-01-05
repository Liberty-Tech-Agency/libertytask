# Flutter Architecture Guide

## Quick Reference

### Dependencies
```yaml
dependencies:
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.6.1
  go_router: ^14.6.2
  supabase_flutter: ^2.9.0
  equatable: ^2.0.7
  dartz: ^0.10.1
  json_annotation: ^4.9.0
  copy_with_extension: ^6.0.0

dev_dependencies:
  riverpod_generator: ^2.6.1
  copy_with_extension_gen: ^6.0.0
  build_runner: ^2.4.14
  json_serializable: ^6.9.0
```

### Commands
```bash
flutter pub get                                     # Install dependencies
flutter run -d chrome --web-port=5000              # Run web app
dart run build_runner build --delete-conflicting-outputs  # Generate code
flutter analyze                                     # Static analysis
flutter test                                        # Run tests
```

## Architecture Rules

### Mandatory Patterns
- **Three layers**: Feature → Service → Repository
- **One controller per screen**: Colocated in same folder as screen
- **Database models (suffix: Db)**: Used directly in UI by default
- **UI models**: ONLY when combining multiple tables (place in `feature/models/`)
- **Services**: Orchestrate repositories, handle business logic
- **Repositories**: One per table, return `Either<Failure, T>`
- **No abstract contracts**: Use concrete classes + Riverpod providers
- **Immutable models**: All models extend Equatable
- **Real-time**: Only for critical features (e.g., notifications)
- **Error handling**: Never throw in repositories, always return Either
- **NO HARDCODED TEXT**: ALL user-facing text MUST use localization (AppLocalizations)

### File Structure Pattern
```
features/[module]/
├── models/              # UI models (ONLY if combining tables)
│   └── [name]_model.dart
├── [screen_name]/       # Each screen gets its folder
│   ├── [screen]_screen.dart
│   └── [screen]_controller.dart
└── widgets/             # Shared widgets for this feature

core/
├── models/db/           # Database models (match Supabase exactly)
├── repositories/        # CRUD operations, one per table
├── services/           # Business logic, combines repositories
└── theme/              # App-wide theme and styling
```

## Model Decision Tree

```
Need a model?
├── Single table data → Use Db model directly
└── Multiple tables combined → Create UI model in feature/models/

Where to place?
├── Database model → core/models/db/[table]_db.dart
└── UI model → features/[feature]/models/[name]_model.dart
```

## Code Templates

### Database Model (core/models/db/)
```dart
@JsonSerializable(fieldRename: FieldRename.snake)
class UserDb extends Equatable {
  final String id;
  final String email;
  final String? fullName;  // Maps to full_name in DB
  final DateTime createdAt;

  const UserDb({
    required this.id,
    required this.email,
    this.fullName,
    required this.createdAt,
  });

  factory UserDb.fromJson(Map<String, dynamic> json) => _$UserDbFromJson(json);
  Map<String, dynamic> toJson() => _$UserDbToJson(this);

  @override
  List<Object?> get props => [id, email, fullName, createdAt];
}
```

### UI Model (features/[feature]/models/)
```dart
// ONLY create when combining multiple database models
@CopyWith()
class UserSession extends Equatable {
  final UserDb user;
  final RoleDb role;
  final List<String> permissions;

  const UserSession({
    required this.user,
    required this.role,
    required this.permissions,
  });

  @override
  List<Object?> get props => [user, role, permissions];
}
```

### Repository (core/repositories/)
```dart
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(ref.watch(supabaseClientProvider));
});

class UserRepository {
  final SupabaseClient _client;
  
  UserRepository(this._client);

  Future<Either<Failure, List<UserDb>>> getUsers() async {
    try {
      final response = await _client
        .from('users')
        .select()
        .order('created_at');
      
      final users = (response as List)
        .map((json) => UserDb.fromJson(json))
        .toList();
      
      return Right(users);
    } on PostgrestException catch (e) {
      return Left(_handlePostgrestError(e));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  Failure _handlePostgrestError(PostgrestException e) {
    switch (e.code) {
      case '23505': return DuplicateFailure(e.message);
      case '23503': return ForeignKeyFailure(e.message);
      default: return ServerFailure(e.message);
    }
  }
}
```

### Service (core/services/)
```dart
final userServiceProvider = Provider<UserService>((ref) {
  return UserService(
    ref.watch(userRepositoryProvider),
    ref.watch(roleRepositoryProvider),
  );
});

class UserService {
  final UserRepository _userRepo;
  final RoleRepository _roleRepo;
  
  UserService(this._userRepo, this._roleRepo);

  // Return Db model directly for simple cases
  Future<Either<Failure, List<UserDb>>> getUsers() {
    return _userRepo.getUsers();
  }

  // Return UI model when combining data
  Future<Either<Failure, UserSession>> getUserSession(String userId) async {
    final userResult = await _userRepo.getUser(userId);
    
    return userResult.fold(
      (failure) => Left(failure),
      (user) async {
        final roleResult = await _roleRepo.getRole(user.roleId);
        return roleResult.fold(
          (failure) => Left(failure),
          (role) => Right(UserSession(
            user: user,
            role: role,
            permissions: role.permissions,
          )),
        );
      },
    );
  }
}
```

### Controller (features/[feature]/[screen]/)
```dart
@riverpod
class UsersListController extends AsyncNotifier<List<UserDb>> {
  @override
  Future<List<UserDb>> build() async {
    return _loadUsers();
  }

  Future<List<UserDb>> _loadUsers() async {
    final service = ref.read(userServiceProvider);
    final result = await service.getUsers();
    
    return result.fold(
      (failure) => throw failure,
      (users) => users,
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _loadUsers());
  }

  Future<void> deleteUser(String userId) async {
    state = const AsyncValue.loading();
    
    final service = ref.read(userServiceProvider);
    final result = await service.deleteUser(userId);
    
    result.fold(
      (failure) => state = AsyncValue.error(failure, StackTrace.current),
      (_) => refresh(), // Refresh list after deletion
    );
  }
}
```

## Quick Reference Tables

### Error Handling
| PostgreSQL Code | Failure Type | Common Cause |
|----------------|--------------|--------------|
| 23505 | DuplicateFailure | Unique constraint violation |
| 23503 | ForeignKeyFailure | Referenced record exists |
| 23514 | CheckFailure | Check constraint violation |
| P0001 | BusinessFailure | Custom business rule |
| (default) | ServerFailure | Other database errors |

### Provider Selection
| Use Case | Provider Type | Example |
|----------|--------------|---------|
| Dependencies | Provider | `supabaseClientProvider` |
| Sync state | NotifierProvider | `themeControllerProvider` |
| Async data | AsyncNotifierProvider | `usersListControllerProvider` |
| Streams | StreamProvider | `notificationsProvider` (rare) |

### Naming Conventions
| Type | Convention | Example |
|------|------------|---------|
| Database model | PascalCase + Db | `UserDb`, `RoleDb` |
| UI model | PascalCase | `UserSession`, `RoleDetail` |
| Repository | PascalCase + Repository | `UserRepository` |
| Service | PascalCase + Service | `AuthService` |
| Controller | PascalCase + Controller | `LoginController` |
| Provider | camelCase + Provider | `userServiceProvider` |
| Database fields | snake_case | `created_at`, `full_name` |
| Dart properties | camelCase | `createdAt`, `fullName` |

## Real-time Decision Tree

```
Need real-time updates?
├── Critical (notifications, chat) → Implement with StreamProvider
└── Non-critical → Use manual refresh
    ├── List screens → Pull-to-refresh
    └── Detail screens → Refresh button or auto-refresh on focus
```

## Localization (MANDATORY)

### Files
- **English**: `lib/l10n/app_en.arb` (template)
- **French**: `lib/l10n/app_fr.arb`
- **Generated**: `lib/l10n/generated/` (DO NOT EDIT)

### Usage
```dart
// Import extension for cleaner syntax
import 'package:cooperera/core/utils/localization_extensions.dart';

// ALWAYS use localization for user-facing text
Text(context.l10n.welcome)              // Simple text
Text(context.l10n.greeting('John'))     // With parameters

// NEVER do this
Text('Welcome')                         // ❌ FORBIDDEN
Text('Hello $name')                     // ❌ FORBIDDEN

// Update ARB files then regenerate
flutter gen-l10n
```

## Navigation Patterns

```dart
// Define routes in lib/app/routing/router.dart
// Top-level navigation (replaces stack)
context.go('/users');

// Push navigation (preserves stack)  
context.push('/users/$userId');

// With parameters
context.push('/users/$userId/edit', extra: userObject);
```

## Supabase Initialization

```dart
// main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'YOUR_SUPABASE_URL',
    anonKey: 'YOUR_SUPABASE_ANON_KEY',
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );
  
  runApp(const ProviderScope(child: MyApp()));
}
```

## Feature Implementation Checklist

### 1. Core Layer
- [ ] Create database models in `core/models/db/` (match Supabase tables exactly)
- [ ] Create repository in `core/repositories/` (one per table)
- [ ] Create service in `core/services/` (combine repositories if needed)

### 2. Feature Layer
- [ ] Create feature folder `features/[feature]/`
- [ ] Create UI models in `features/[feature]/models/` (ONLY if combining tables)
- [ ] Create screen folders `features/[feature]/[screen_name]/`
- [ ] Create controller next to screen (one per screen)
- [ ] Create shared widgets in `features/[feature]/widgets/`

### 3. Integration
- [ ] Add routes to `lib/app/routing/router.dart`
- [ ] Connect screen to controller with `ref.watch()`
- [ ] Handle loading and error states
- [ ] Add manual refresh capability

## Testing Patterns

```dart
// Override providers in tests
final container = ProviderContainer(
  overrides: [
    supabaseClientProvider.overrideWithValue(mockClient),
    userRepositoryProvider.overrideWithValue(mockRepository),
  ],
);

// Test controller
test('loads users on init', () async {
  when(mockService.getUsers()).thenAnswer((_) async => Right(users));
  
  final controller = container.read(usersListControllerProvider.notifier);
  await container.read(usersListControllerProvider.future);
  
  expect(container.read(usersListControllerProvider).value, users);
});
```

## Best Practices

1. **NO HARDCODED TEXT** - ALL user-facing text MUST use localization
2. **Use database models directly** - Don't create UI models unless combining tables
3. **One repository per table** - Keep repositories focused
4. **Services orchestrate** - Business logic goes in services, not repositories
5. **Controllers are thin** - Controllers manage state, services handle logic
6. **Immutable everything** - All models must be immutable with Equatable
7. **Error boundaries** - Never throw in repositories, always return Either
8. **Manual refresh default** - Real-time only for critical features
9. **Colocate related files** - Screen and controller in same folder
10. **Generate code after model changes** - `dart run build_runner build --delete-conflicting-outputs`