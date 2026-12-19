<<<<<<< HEAD
# NestFinder — Flutter Tenant Property App

A modern Flutter mobile application for tenants to browse rental listings, search & filter properties, explore properties on Google Maps with route previews and turn-by-turn directions, inspect photo galleries, and contact property owners directly.

## Main Screens

1. **Home Screen** (`lib/screens/home_screen.dart`)
   - Location header, quick search & filter trigger, property-type category pills, Featured Listings carousel, and All Available Properties feed.
2. **Search & Filter Screen** (`lib/screens/search_filter_screen.dart`)
   - Live keyword search across titles, neighborhoods, addresses, and amenities, quick neighborhood chips, active filter pills, and a full Filter Modal (`lib/widgets/filter_bottom_sheet.dart`) supporting Property Type, Monthly Rent range, Bedrooms, Bathrooms, Pet Friendly, Furnished, Parking, Amenities, and Sort order.
3. **Property Details Screen** (`lib/screens/property_details_screen.dart`)
   - Swipeable multi-photo gallery with thumbnail selector and full-screen pinch-to-zoom Lightbox (`lib/widgets/property_image.dart`), specs overview, amenities grid, nearby highlights, embedded Google Map location preview with In-App Route & external Google Maps Directions, and Owner quick card.
4. **Map Screen** (`lib/screens/map_screen.dart`)
   - `GoogleMap` (`google_maps_flutter`) showing all property markers, type filter pills, bidirectional marker ↔ bottom card deck sync, in-app route polyline preview with drive/walk ETA, and turn-by-turn Google Maps directions launch. (Includes an interactive canvas fallback on desktop/widget-test environments where native Google Maps views are unavailable.)
5. **Owner Contact Screen** (`lib/screens/owner_contact_screen.dart`)
   - Verified landlord profile with response stats, one-tap Call / SMS / Email / Copy actions (`lib/services/directions_service.dart`), In-Person or Video Tour date & time slot scheduler, and validated inquiry form with quick-question chips.
6. **Saved & Inquiries Screen** (`lib/screens/saved_screen.dart`)
   - Tracks bookmarked properties and submitted owner inquiries.

## Google Maps Setup (Android & iOS)

To run Google Maps on a physical device or emulator, add your Google Maps API key:

1. **Android**: Open `android/app/src/main/AndroidManifest.xml` and replace `YOUR_GOOGLE_MAPS_API_KEY` inside:
   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="YOUR_GOOGLE_MAPS_API_KEY" />
   ```
2. **iOS**: Open `ios/Runner/AppDelegate.swift` and provide your key via `GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY")`.

## Getting Started

```bash
flutter create .
flutter pub get
flutter test
flutter run
```
=======
# homerental
>>>>>>> e7a62c7d86c987d4f587c137a11bc7f32dd8d846
