# Community Board App

## Scalable Flutter: Supabase, Clean Architecture & Riverpod

This repository is a tutorial project that walks you through building a scalable Flutter app using **Supabase, Clean Architecture, and Riverpod**.

It adopts a monorepo structure, separating business logic and data layers, and allowing them to be shared across multiple app packages.

## Project Architecture
This project follows the principles of **Clean Architecture** to separate concerns.

### Packages (Shared)
The code in the `packages/` folder is pure Dart and handles the data layer, and can be reused with any state management library.

- **[core](packages/core)**: Contains common utilities, error handling (Failures/Exceptions), and common UI components used across the app.
- **[domain](packages/domain)**: **The core of the app (Pure Dart).** Contains entities, use cases, and repository interfaces, with no external dependencies.
- **[data_supabase](packages/data_supabase)**: Implements the `domain` layer interfaces, and contains data sources and models that use Supabase as a backend.

### Apps (Presentation Layer)
These are apps implemented with different state management methods, referencing the same `domain` and `data` packages.

- **[riverpod_app](riverpod_app)**: The main application that implements state management using the `flutter_riverpod` package.


## Initial Setup

### Packages
| Package Name | Description |
|--|--|
| Equatable | To use equatable with Data Class Generator, go to setting of data class generator and select "use equatable" |
| json_annotation & dev:json_serializable| For models to create fromJson()|
|dev:build_runner| Code generator Use: `dart run build_runner build or watch` |
|Either| When calling API from repository we can use either package. In business logic classes using try catch is not advised|



### VS Code Extensions
1. Dart Data Class Generator by Ricardo Emerson
2. Flutter Riverpod Snippets by Robert Brunhage
3. Freezed by Blaxou
4. Image Preview by Kiss Tamás
5. DotENV by mkiestead
6. Error Lens by Alexander
7. YAML by Red Hat

### Linter Rules

```yaml
linter: 
	rules: 
		sort_constructors_first: true
		prefer_const_constructors_in_immutables: true
```

### Clean Architecture
Three Tier Architecture
```mermaid
graph LR;
A[UI] --> B[Biz Logic]
B --> A
B --> C[Repos]
C --> B
C --> D{API/DB/..}
D --> C
```
Biz Logic: Riverpod
Repos: Data manipulation

```
lib
├── core/
│   ├── bus/
│   ├── config/
│   ├── errors/
│   ├── providers/
│   └── widgets/
└── features/
    └── post/
        ├── data/
        │   ├── datasources/
        │   ├── models/
        │   └── repositories/
        ├── domain/
        │   ├── entities/
        │   ├── repositories/
        │   └── usecases/
        └── presentation/
            ├── controllers/
            ├── mutations/
            ├── providers/
            ├── pages/
            └── widgets/
```

### Mono Repo
A **monorepo** (monorepository) is a version-control strategy where the code for multiple distinct projects, apps, libraries, or services lives in a single repository. Unlike a **monolith**—which is a single application deployed as one unit—a monorepo can hold many independent projects built and deployed separately.
* Max code reusability
* Strong consistency
* Atomic commit
* Simplified dependency management

## Community Board (App)

### Monorepo folder
```
.
├── comminity_board/
│   └── packages/
│       ├── core/
│       ├── domain/               <--- Domain Layer
│       └── data_supabase/        <--- Data Layer
├── riverpod_app              <--- Presentation Layer
├── bloc_app                  <--- Presentation Layer
└── provider_app              <--- Presentation Layer
```
riverpod_app: 
* UI and Statement Management
* receives user input
* depends on **domain and core** packages
 
 domain:
 * donot have dependencies of flutter and  external sources
 * pure dart code
 * depends on **core** package

data_supabase:
* data communication with db (like supabase, firebase)
* depends on **core and supabase** packages

core:
* used in all classes.

### Creating Packages
```
flutter create --template=package core
flutter create --template=package domain
flutter create --template=package data_supabase

flutter create riverpod_app
```

## Supabase 
#### Basic Configuration
1. ✅ Enable Data API
2. ❎ Automatically expose new tables
3. ✅ Enable row level RLS

#### Update Auth Tables
```sql
update auth.users
set raw_user_meta_data = raw_user_meta_data || jsonb_build_object('role', 'admin')
where id = '0d7e1fdb-17a1-4488-ad39-a109d54b7625' returning *
```

## Riverpod
### Mutation
While login, there may be diffirent states like-idle, pending, success, error. To handle these scenario mutation is introduced in riverpod.

AuthController ---> Controller used to handle states. `state-centric`
Login/Signup ---> Mutations. `action-centric`


## Workflow

**How all layers communicate**
Signup execution flow
1. User clicks Signup
	 `Presentation – SignupPage`
2. Signup Controller
     `Presentation – Calls SignupUser Use Case`
3. SignupUser
     `Domain – Calls AuthRepository contract`
4. AuthRepositoryImpl
   `Data – Implements the repository contract`
5. AuthRemoteDataSourceImpl
    `Data – Calls Supabase Auth`
6. Supabase
    `Backend – Creates the user account`

**Response travels back in reverse**
Supabase → Data Source → Repository → Use Case → Controller → UI state → Signup Page


### Data Layer
**Responsibility:** Retrieve, store, transform, and provide data to the Domain Layer.

🗂️ Models
Models represent the data structure received from or sent to external sources.
🗂️ Data Sources
A Data Source is responsible for communicating with an external data provider. 
🗂️ Repository
Earlier, we created an abstract repository in the Domain Layer. Now we implement that repository in the Data Layer.

### Domain Layer
* **Responsibility:** Define what your application does, independently of how or where the data comes from. 
* The Domain Layer should not know whether you are using Supabase, Firebase, REST API, or SQLite.
* It describes what your application does, without knowing how the operation is performed or where the data comes from.
* The **central idea**: Your business logic should not depend on your database or UI technology.

🗂️ Entities
Entities represent the core business objects of your application.

🗂️ Repository (Abstract Class, Contract) 
* A repository defines what operations your application can perform with data. 
* It does not define how those operations are implemented.
* A Repository is an abstraction that defines how the application can access its data.
* Think of it as a contract between the Domain Layer and the Data Layer.

🗂️ Usecases
* A Use Case represents a specific action or business operation that your application performs.
* Each Use Case represents a particular application action.


### Principles
|Principle|Description|
|--|--|
|Separation of Concerns (SoC)|Each class has one clearly defined responsibility.|
|Single Responsibility Principle (SRP)| A class should have one primary reason to change.|
|Dependency Inversion Principle (DIP)| High-level business logic should not depend on low-level implementation details. e.g. The Use Case depends on an abstraction. It doesn't depend on Supabase.|
|Interface Segregation Principle (ISP)|Clients should not be forced to depend on methods they don't use.|
|Open/Closed Principle (OCP)|Software components should be open for extension but closed for modification. Suppose you replace Supabase with another backend. You can create another implementation of PostRepository without modifying use case.|
|Dependency Rule |This is the central architectural rule of Clean Architecture. Dependencies point towards the inner layers.|


### Controller vs Mutation Concept (When to Use)
☑️ Is this is a state that needs to be managed continuosly like a list? -> Controller
☑️ Is this a one time task where you press a button that's it? -> Mutation
☑️ Is this a one time task but does the state in front of the user need to be manupulated immediately? -> Controller + Mutation

## Some Common Problems and Solution
**Problem:** When we create a posts, the posts are not visible in the list until refresh or reload app. Because the post controller handles post states and create post uses mutation. They do not have interconnectivity.
**Solution:** 
1. Use Event bus pattern. Controller and Mutation uses event bus to inform each other. 
2. Whenever post is created, it broadcast to all listener like List post controller.