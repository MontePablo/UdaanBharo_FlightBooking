# Flight Booking Application

## Overview

<img width="1024" height="768" alt="image" src="https://github.com/user-attachments/assets/cf2c50c1-f47d-4bfa-94ed-3e50f788bf53" />



https://github.com/user-attachments/assets/720d3581-c604-4fdc-86ab-63e1ae805bee






This project is a Flutter-based Flight Booking Application developed as part of the technical assignment. The application follows the provided UI design reference and integrates the supplied APIs to provide a functional flight search and booking experience.

The primary goal was to create a clean, responsive, and production-ready application while maintaining high code quality and a scalable architecture.

---

## Features

### UI/UX

* Pixel-perfect implementation based on the provided design reference.
* Responsive layout for different screen sizes.
* Smooth page transitions and animations.
* Loading states using shimmer effects and animated loaders.
* Custom reusable widgets for consistency across screens.

### Functionality

* Flight search functionality using API integration.
* Flight listing and details screens.
* Dynamic data rendering from API responses.
* PDF generation and viewing support.
* Local data persistence using SharedPreferences.
* Error handling and user-friendly feedback messages.

---

## Architecture

The project follows the **MVVM (Model-View-ViewModel)** architecture using the **Provider** package for state management.

### Structure

```
lib/
│
├── models/
├── repositories/
├── services/
├── viewmodels/
├── views/
├── custom_widgets/
├── utils/
└── main.dart
```

### Layer Responsibilities

#### Models

Contains API response models and data classes.

#### Services

Handles API communication using Dio.

#### Repositories

Acts as a bridge between services and ViewModels.

#### ViewModels

Manages business logic and application state.

#### Views

Contains UI screens and presentation logic.

#### Custom Widgets

Reusable widgets used throughout the application.

---

## Dependencies Used

| Package                | Purpose                      |
| ---------------------- | ---------------------------- |
| provider               | State management             |
| dio                    | API communication            |
| shared_preferences     | Local storage                |
| flutter_svg            | SVG rendering                |
| google_fonts           | Custom typography            |
| intl                   | Date & time formatting       |
| uuid                   | Unique identifier generation |
| fluttertoast           | Toast messages               |
| another_flushbar       | In-app notifications         |
| page_transition        | Screen transitions           |
| lottie                 | Animations                   |
| flutter_spinkit        | Loading indicators           |
| shimmer                | Skeleton loading effects     |
| pdf                    | PDF generation               |
| printing               | PDF preview and printing     |
| open_filex             | Opening generated files      |
| path                   | File path handling           |
| flutter_native_splash  | Native splash screen         |
| flutter_launcher_icons | App icon generation          |

---

## API Integration

The application integrates the APIs provided in the assignment documentation.

### Implemented Flow

1. Search Flights
2. Retrieve Flight Listings
3. Display Flight Details
4. Handle Loading States
5. Handle API Errors
6. Render Dynamic Data in UI

---

## Steps to Run the Project

### Prerequisites

* Flutter SDK (Latest Stable Version)
* Android Studio / VS Code
* Android Emulator or Physical Device

### Installation

#### Clone Repository

```bash
git clone <repository_url>
```

#### Navigate to Project

```bash
cd project_name
```

#### Install Dependencies

```bash
flutter pub get
```

#### Run Application

```bash
flutter run
```

---

## Build APK

```bash
flutter build apk --release
```

Generated APK:

```bash
build/app/outputs/flutter-apk/app-release.apk
```

---

## Development Approach

### Phase 1

* Analyzed UI design reference.
* Broke screens into reusable components.

### Phase 2

* Created project structure using MVVM architecture.
* Implemented reusable widgets and utility classes.

### Phase 3

* Developed responsive UI screens.
* Added animations, loaders, and transitions.

### Phase 4

* Integrated APIs using Dio.
* Connected ViewModels with UI using Provider.

### Phase 5

* Added error handling, validations, and state management.
* Tested responsiveness across multiple device sizes.

### Phase 6

* Refactored code for maintainability and readability.
* Final testing and optimization.

---

## Code Quality Practices

* MVVM Architecture
* Provider State Management
* Reusable Widgets
* Separation of Concerns
* Null Safety
* Clean Folder Structure
* Consistent Naming Conventions
* Responsive UI Design
* Minimal Dependency Usage

---

## Time Taken

Approximately **18–24 hours** including:

* UI Development
* Responsive Design
* API Integration
* State Management
* Testing & Debugging
* Code Refactoring

---

## Deliverables

### GitHub Repository

```
<repository_link>
```

### APK File

```
<apk_link>
```

---

## Author

Maharaj Dey
Flutter Developer
