# Lab Booking System

A Flutter application for managing laboratory bookings with role-based access for students and faculty.

## Features

- **Role Selection**: Separate interfaces for students and faculty
- **Student Features**:
  - Book lab sessions with time slots
  - View booking history
  - Track booking status (Pending/Approved/Rejected)
- **Faculty Features**:
  - Approve or reject booking requests
  - View all bookings in calendar view
  - Manage lab schedules

## Getting Started

### Prerequisites
- Flutter SDK
- Dart SDK

### Installation

```bash
# Clone the repository
git clone https://github.com/JaiminR7/Lab-Booking-APP.git

# Navigate to project directory
cd Lab-Booking-APP

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## Project Structure

```
lib/
├── main.dart                      # App entry point
├── models/
│   └── booking.dart              # Booking data model
├── screens/
│   ├── role_selection_screen.dart
│   ├── home_screen.dart
│   ├── booking_form_screen.dart
│   ├── booking_list_screen.dart
│   ├── faculty_home_screen.dart
│   ├── approval_screen.dart
│   └── calendar_view_screen.dart
└── services/
    └── booking_storage.dart      # Data persistence
```

## Built With

- Flutter
- Material Design 3
