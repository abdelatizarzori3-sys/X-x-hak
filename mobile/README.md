# Mobile app connection

The Flutter client talks to the CyberX Pro API using `CYBERX_API_BASE_URL`.

```sh
cd mobile
flutter pub get
flutter run --dart-define=CYBERX_API_BASE_URL=https://YOUR-API-HOST
```

Use the backend base URL only (no trailing `/`). For a physical Android phone, use a reachable HTTPS deployment or the computer's LAN address; `localhost` on the phone refers to the phone itself. If the variable is omitted, the app remains in local/offline mode and clearly shows that the backend is not configured.

Connected endpoints: `GET /health`, `GET /api/modules`, `GET /api/authorizations`, and `POST /api/authorizations`.
