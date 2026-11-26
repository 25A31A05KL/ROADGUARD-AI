# ROADGUARD AI – Requirements Specification

## 1. Product vision
ROADGUARD AI is a road-infrastructure monitoring and public-safety decision-support platform. It combines AI-assisted road-damage detection, location-based reporting, official hazard information, maintenance workflows and dashboards.

It supports public users, inspectors, repair teams and administrators. It does not replace emergency services, engineering inspections or official warning agencies.

## 2. Goals
1. Detect selected road defects from submitted images/video frames.
2. Record damage reports with consent-based GPS or manually selected locations.
3. Show verified reports on a map.
4. Help authorized staff review, prioritize and assign inspections/repairs.
5. Display current official weather and disaster alerts with source and freshness metadata.
6. Provide analytics and carefully labelled estimates for road condition and maintenance planning.
7. Maintain security, privacy, auditability and notification reliability.

## 3. Out of scope / safety boundaries
- Exact earthquake prediction.
- Guaranteeing that a road or route is safe.
- Automatically issuing official emergency warnings.
- Replacing structural engineering inspection of bridges/roads.
- Treating an AI confidence score as proof of damage severity.
- Sending precise location to third parties without clear user permission.
- Automatically dispatching emergency services or repair crews without authorized human approval.

## 4. User roles
### Public user
- Register/sign in.
- View relevant official alerts and road reports.
- Submit road-damage photos/videos.
- Grant or deny location permission; manually choose location if denied.
- Track own complaints and receive status notifications.

### Road inspector
- View assigned inspection tasks.
- Review evidence and AI suggestions.
- Confirm, reject or amend damage classification.
- Add inspection notes and status.

### Repair team
- View assigned repair tasks and approved work details.
- Update progress and attach completion evidence.
- Cannot change official alert records or user permissions.

### Municipality/district administrator
- Review reports and assign inspections/repairs.
- Manage road segments, teams and contractors.
- View area-level analytics and operational reports.

### Super administrator
- Manage roles, system configuration, integrations and audit access.
- Manage AI model versions and alert-source configuration.

## 5. Functional requirements

### FR-01 Authentication and authorization
- Secure registration and login.
- Role-based access control.
- Password hashing, session/token expiry and account recovery.
- Record privileged actions in audit logs.

### FR-02 Road-damage submission
- Accept supported image formats and configured video formats.
- Validate file type, size and upload limits.
- Store media in object storage; store metadata in PostgreSQL.
- Capture GPS only with permission; allow manual map selection.
- Record submission time, user, location source and consent state.

### FR-03 AI road-damage inference
Initial target classes:
- Pothole
- Longitudinal crack
- Transverse crack
- Alligator cracking
- Road-edge damage
- Road debris/obstacle
- Waterlogging (separate model or validated class)

Return model version, class, bounding box, confidence and processing timestamp.
Do not infer engineering severity solely from model confidence.

### FR-04 Review and verification
- Reports begin as `PENDING_REVIEW`.
- Authorized inspectors can verify, reject, request more information or correct labels.
- Preserve original AI output and human changes separately.
- Keep a timestamped review history.

### FR-05 Maps and road segments
- Display verified reports and official hazard areas.
- Support road-segment association where data is available.
- Distinguish user-submitted, AI-detected, inspector-verified and official-source data.
- Show data age and location accuracy where known.

### FR-06 Road condition and maintenance support
- Calculate a configurable road-condition indicator from documented inputs.
- Provide explainable maintenance-priority recommendations.
- Require authorized human approval before repair assignment.
- Track inspection, assignment, work progress and completion evidence.
- Label forecasts as estimates and show uncertainty/limitations.

### FR-07 Official weather and disaster information
Potential integrations, subject to published access terms:
- IMD for weather warnings.
- NDMA SACHET for disaster alerts.
- National Center for Seismology for earthquake event information.
- INCOIS for ocean and tsunami information.

For each source record: source name, source event ID, issued time, effective time, expiry time if provided, fetched time, affected area, severity as supplied, original link/reference and verification status.
Do not rewrite an informational feed as an official alert if it is not one.

### FR-08 Disaster and environmental observations
- Optional AI/sensor modules for flooding, landslide debris, fallen trees and road blockage.
- Label these as system observations until verified.
- Require appropriate datasets, field testing and domain review.
- Do not claim all hazards can be detected by one road-damage model.

### FR-09 Notifications
- Send relevant notifications based on user preferences and permitted location use.
- Include source, issued time, affected area, validity and last-updated time.
- Prevent duplicate notifications and retry failed delivery.
- Keep delivery status.
- Do not silently downgrade or exaggerate alert severity.

### FR-10 Reporting and analytics
- Filter reports by date, area, class, status and severity.
- Export authorized reports.
- Show model performance metrics and false-positive/false-negative review.
- Keep a record of report and model changes.

## 6. Non-functional requirements
- Security: HTTPS, secure secrets, least privilege, input validation and upload scanning.
- Privacy: data minimization, consent, retention policy and deletion workflow.
- Reliability: health checks, retries, backups and monitoring.
- Performance: asynchronous video processing; pagination for large reports.
- Accessibility: readable contrast, keyboard navigation and clear alert wording.
- Localization: English first; Telugu and Hindi planned.
- Observability: structured logs, metrics, traceable request IDs.
- Maintainability: modular services, API versioning and automated tests.

## 7. Acceptance criteria for the first MVP
1. User can register and sign in.
2. User can upload an allowed road image.
3. User can submit GPS location with consent or manually select a location.
4. AI service returns a tested detection response or a clear processing error.
5. Backend stores report, media reference and model output.
6. Inspector can review and verify/reject a report.
7. Verified report appears on the map.
8. Admin can assign an inspection or repair task.
9. User can view report status.
10. System clearly distinguishes official alerts from AI observations.

## 8. Key risks and mitigations
- Poor model generalization: test across road types, lighting, weather and camera angles.
- Incorrect GPS: store location source/accuracy and allow manual correction.
- Stale official feeds: display fetched time and expiry; mark stale data.
- False alarms: human review and clear confidence/verification labels.
- Privacy exposure: minimize stored location and restrict access.
- Service outage: graceful degradation and clear unavailable-state messages.
