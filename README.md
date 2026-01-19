# Glasscast

Glasscast is a minimal SwiftUI weather app with a Liquid Glass aesthetic.
It supports authentication and favorite cities via Supabase and shows current
weather plus a basic 5‑day forecast from OpenWeather.

## App overview
- Current weather + 5‑day forecast
- City search with favorites
- Supabase auth and favorites persistence
- MVVM architecture for clean separation

## Tech stack
- SwiftUI
- MVVM (ObservableObject + @StateObject)
- Supabase (`supabase-swift`)
- OpenWeather API (`/weather` + `/forecast`)
- Async/await networking

## Setup instructions
1. Open `Glasscast.xcodeproj` in Xcode.
2. Add the Supabase Swift SDK:
   - **File → Add Packages…**
   - URL: `https://github.com/supabase/supabase-swift`
3. Create a local build configuration file (recommended):
   - Create `Config.xcconfig` (do not commit)
   - Add:
     - `SUPABASE_URL = https://YOUR_PROJECT.supabase.co`
     - `SUPABASE_ANON_KEY = YOUR_SUPABASE_ANON_KEY`
     - `WEATHER_API_KEY = YOUR_OPENWEATHER_KEY`
4. In Xcode, set the target’s Base Configuration to `Config.xcconfig`.
5. Add these keys to `Info.plist` with build settings:
   - `SUPABASE_URL` = `$(SUPABASE_URL)`
   - `SUPABASE_ANON_KEY` = `$(SUPABASE_ANON_KEY)`
   - `WEATHER_API_KEY` = `$(WEATHER_API_KEY)`
6. Build and run on an iOS 15+ simulator/device.

## Supabase configuration
1. Create a Supabase project and enable email/password auth.
2. Create a `favorite_cities` table:
   - `id` (uuid, primary key, default `gen_random_uuid()`)
   - `user_id` (uuid, references `auth.users`)
   - `city_name` (text)
   - `lat` (double precision)
   - `lon` (double precision)
   - `created_at` (timestamp with time zone, default `now()`)
3. Enable Row Level Security and add a policy:
   - Allow select/insert/delete where `user_id = auth.uid()`.
4. Use the **anon** key only in the client app.

## Weather API configuration
1. Create an OpenWeather account and obtain an API key.
2. Set `WEATHER_API_KEY` in your build settings (see Setup).
3. The app uses:
   - `GET /data/2.5/weather`
   - `GET /data/2.5/forecast`
   - `units=metric` (converted to Fahrenheit in-app when selected)

## Screenshots (placeholders)
![Auth](docs/screenshots//Auth.png)
![Home](docs/screenshots/Home.png)
![City Search](docs/screenshots/Search.png)
![Settings](docs/screenshots/Settings.png)

