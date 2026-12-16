# CyberX Pro — Architecture

## Product scope
CyberX Pro is an Arabic-first Android security-assessment companion for systems the operator owns or is explicitly authorized to assess. The first foundation release provides the mobile dashboard, a consent workflow, a documented API foundation, and CI checks.

## Components
- `mobile/`: Flutter Android client, Arabic RTL UI, ten assessment modules, and authorization management.
- `backend/`: Node.js HTTP API for health, module catalogue, and authorization records.
- `admin/`: lightweight Arabic operations dashboard placeholder.
- `docs/`: architecture, security boundaries, and delivery status.
- `.github/workflows/ci.yml`: automated backend tests and Flutter analysis/tests.

## Ten modules
1. Asset inventory
2. DNS records review
3. Domain registration overview
4. TLS certificate review
5. HTTPS and redirect validation
6. HTTP security headers review
7. Public exposure checklist
8. robots.txt and sitemap review
9. Availability and response-time check
10. Assessment report and remediation checklist

These are defensive assessment modules. No exploitation, credential attacks, stealth, persistence, or destructive actions are included.

## Data flow
Flutter client -> HTTPS API -> authorization validation -> assessment service -> report store.
The current foundation exposes health, module catalogue, and authorization-record endpoints. Assessment execution, persistent database integration, authentication, subscription billing, and production admin controls remain staged work and must not be represented as completed.

## Local development
Backend:
```sh
cd backend
npm install
npm test
npm start
```

Flutter:
```sh
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run
```

## Configuration
Set `PORT` for the backend. Configure a production HTTPS API URL in the Flutter build when API integration is enabled. Never commit API keys, JWT secrets, database credentials, or payment-provider secrets.
