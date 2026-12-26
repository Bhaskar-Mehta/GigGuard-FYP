// The address of the FastAPI backend. This is the only place it is set.
//
//   Chrome on this laptop : http://127.0.0.1:8000   (default)
//   Android emulator      : http://10.0.2.2:8000    (10.0.2.2 = the laptop)
//   Real phone (same WiFi): http://<laptop IP>:8000 (find it with "ipconfig")
//
// Change the default below, or leave it and run for example:
//   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:8000',
);

// The "Web application" client ID from Google Cloud, the same value as
// GOOGLE_CLIENT_ID in the backend. Empty = Google sign-in isn't set up yet.
//   flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=...
const String googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
);
