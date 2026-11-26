# ROADGUARD AI
**AI-Powered Smart Road Damage Detection, Disaster Monitoring, Climate Alerts & Public Safety Platform**

This starter package keeps the initial project blueprint in one folder. It contains:
- Requirements specification
- Architecture diagram
- PostgreSQL + PostGIS starter schema
- Local development setup guide
- Initial implementation plan

## Important scope note
This is a project blueprint and starter database schema, not a completed application. AI detections and risk scores must be validated against test data. Earthquake, weather, cyclone, flood and other disaster alerts must be clearly separated into:
1. Official alerts received from verified sources, and
2. AI-generated observations or risk estimates.

The application must never claim it can predict the exact time or location of an earthquake or guarantee a route is safe.

## Planned stack
- Web: React
- Mobile: Android (Kotlin)
- Admin dashboard: React role-based interface
- Main backend: Java + Spring Boot
- AI service: Python + FastAPI, YOLO, PyTorch, OpenCV
- Database: PostgreSQL + PostGIS
- Notifications: Firebase Cloud Messaging (FCM)
- Maps: OpenStreetMap + Leaflet (or another licensed map provider)
- Deployment: Docker-based services

## Folder map
- `docs/requirements-specification.md` – product requirements and roles
- `architecture/system-architecture.md` – components, flows and Mermaid diagram
- `database/schema.sql` – initial relational schema
- `setup/development-setup.md` – environment setup
- `docs/implementation-roadmap.md` – phase-by-phase delivery plan

## Suggested first milestone
Build authentication, road-damage image upload, AI inference, GPS tagging, report review, map display and admin workflow before expanding into disaster feeds, predictive maintenance and digital twin features.
