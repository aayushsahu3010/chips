# Chhattisgarh Rainfall Monitoring System

A mobile application MVP built for the Chhattisgarh Water Resources Department to monitor daily rainfall data across the state. This application enables field operators to easily submit rainfall data with GPS verification and allows hierarchical officers (Block, District, State) to monitor compliance in real-time through GIS-based dashboards.

## Features & Roles

The app implements a strict role-based access control system, dynamically updating the UI and navigation options based on the user's role.

### 1. Field Operator
- **GPS Verification**: Submit button is disabled unless the operator is within a 20m radius of their assigned rainfall station.
- **Offline First**: Submissions are queued locally when there is no connectivity and synced automatically when back online.
- **Queue Management**: "Pending" (Yellow) submissions can be reviewed in the Queue tab and synced manually.
- **UI Tabs**: Home, Submit, Queue, Profile.

### 2. Block Officer
- **Local Dashboard**: Monitors the 4 stations assigned within their block.
- **GIS Map**: Map view of the block showing status pins (Green: Reported, Yellow: Pending, Red: Missing).
- **Village Compliance**: Table breaking down compliance by village to easily spot problematic areas.
- **UI Tabs**: Dashboard, GIS Map, Village Status, Profile.

### 3. District Officer
- **District Dashboard**: Monitors all 3 blocks and 10 stations within the district (Raipur). Highlights the highest rainfall of the day.
- **GIS Map**: District-wide map view with station-level pins.
- **Block Breakdown**: Drill-down list of blocks to track under-reporting areas.
- **UI Tabs**: Dashboard, GIS Map, Block Level, Profile.

### 4. State Admin
- **State Overview**: Top-level dashboard monitoring all districts across Chhattisgarh.
- **GIS Map**: High-level map showing district polygons color-coded by overall compliance (≥ 90% Green, 50-89% Yellow, < 50% Red).
- **Full Drill-Down**: Navigate from State -> District -> Block -> Village -> Station.
- **UI Tabs**: Dashboard, GIS Map, District Wise, Profile.

## Tech Stack

- **Framework**: Flutter (Targeting Android mobile devices)
- **State Management**: Riverpod (`flutter_riverpod`)
- **Navigation**: GoRouter (`go_router`) with a custom `IndexedStack` for Bottom Navigation Bar state preservation.
- **Maps**: `flutter_map` with OpenStreetMap tiles and `latlong2`.
- **Location Services**: `geolocator` for distance calculation (Haversine formula).
- **Local Storage**: `hive` and `hive_flutter` for offline submission queuing.

## Project Structure

```text
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart    # Centralized color palette
│   │   └── mock_data.dart     # Mock backend data (Stations, Users, Geography)
│   ├── theme/
│   │   └── app_theme.dart     # Global ThemeData configuration
│   └── utils/
│       └── gps_utils.dart     # Haversine distance calculator
├── models/
│   ├── geo_models.dart        # District, Block, Village models
│   ├── station.dart           # RainfallStation and StationStatus enum
│   ├── submission.dart        # RainfallSubmission model
│   └── user.dart              # AppUser model and UserRole enum
├── providers/
│   ├── auth_provider.dart     # Manages login state
│   ├── station_provider.dart  # Manages live station statuses (Green/Yellow/Red)
│   └── submission_provider.dart # Manages offline/synced submissions
├── screens/
│   ├── auth/
│   │   └── login_screen.dart  # Role-based login
│   ├── splash/
│   │   └── splash_screen.dart # Initial loading screen
│   ├── main_scaffold.dart     # Dynamic BottomNavigationBar shell
│   ├── operator/
│   │   └── tabs/              # Operator specific tabs
│   ├── block/
│   │   └── tabs/              # Block Officer specific tabs
│   ├── district/
│   │   └── tabs/              # District Officer specific tabs
│   ├── state_admin/
│   │   └── tabs/              # State Admin specific tabs
│   └── profile/
│       └── profile_screen.dart # Shared profile tab
├── widgets/
│   ├── metric_card.dart       # Reusable dashboard summary card
│   └── status_badge.dart      # Reusable Green/Yellow/Red status pill
├── app.dart                   # MaterialApp and GoRouter configuration
└── main.dart                  # Entry point, ProviderScope, Hive init
```

## Running the App

### Prerequisites
- Flutter SDK (stable channel)
- Android Studio / Android SDK (for mobile deployment)

### Instructions
1. Run `flutter pub get` to fetch dependencies.
2. Connect an Android device or emulator.
3. Run `flutter run` to build and deploy the app.

### Test Credentials
The app comes with seeded mock data. Use these credentials to test the different role interfaces:

- **Field Operator**: `operator_rp001` / `123456`
- **Block Officer**: `block_abhanpur` / `123456`
- **District Officer**: `district_raipur` / `123456`
- **State Admin**: `state_admin` / `123456`

*(Simulate being near the station by using the "Simulate Near Station" toggle switch on the Operator Submit Tab).*
