# ROADGUARD AI – System Architecture

## 1. High-level components
- React web client: public user and admin interfaces.
- Android Kotlin client: capture, upload, GPS consent and notifications.
- Java Spring Boot: authentication, authorization, reports, workflows, alert aggregation and APIs.
- Python FastAPI: AI inference and model metadata.
- PostgreSQL + PostGIS: relational and geospatial records.
- Object storage: original media and derived artifacts.
- External data adapters: official weather/disaster sources.
- FCM: push notifications.
- Background worker/queue: video processing, feed polling, retries and report generation.

## 2. Mermaid architecture diagram

```mermaid
flowchart TB
    U[Public Web User] --> GW[Spring Boot API]
    M[Android App] --> GW
    A[Admin / Inspector Dashboard] --> GW

    GW --> AUTH[Authentication & RBAC]
    GW --> REPORT[Road Reports & Review Workflow]
    GW --> DB[(PostgreSQL + PostGIS)]
    GW --> OBJ[(Media Object Storage)]
    GW --> AI[FastAPI AI Service]

    AI --> YOLO[YOLO / PyTorch Models]
    AI --> CV[OpenCV Pre/Post Processing]
    AI --> DB

    FEEDS[Official Weather & Disaster Feeds] --> ADAPTER[Source Adapters & Freshness Checks]
    ADAPTER --> DB
    ADAPTER --> ALERT[Alert Rules & Notification Service]
    ALERT --> FCM[Firebase Cloud Messaging]
    FCM --> M

    REPORT --> TASKS[Inspection & Repair Tasks]
    TASKS --> DB
    DB --> MAP[GIS Map & Analytics]
    MAP --> A
    MAP --> U
```

## 3. Main data flows

### Road damage report
1. Client requests upload authorization from Spring Boot.
2. Backend validates user and upload metadata.
3. Media is stored in object storage.
4. Backend creates a report with `PENDING_AI`.
5. Backend calls FastAPI or queues an inference job.
6. AI service returns detections, model version and confidence.
7. Backend saves AI output and changes status to `PENDING_REVIEW`.
8. Inspector reviews and verifies or rejects.
9. Verified report appears on authorized maps and dashboards.

### Official alert
1. Source adapter fetches data using the source's permitted method.
2. Adapter validates schema, source identity, timestamps and event ID.
3. Store raw source reference and normalized event.
4. Mark freshness and verification state.
5. Alert rules match affected areas and user preferences.
6. Notification service sends a message with source and timestamp.
7. Store delivery result and prevent duplicates.

### Repair workflow
1. Authorized admin creates/assigns an inspection or repair task.
2. Assigned team views task.
3. Team posts progress and evidence.
4. Inspector/admin reviews completion.
5. Report status and road history are updated with audit entries.

## 4. Service boundaries
- Spring Boot owns users, roles, reports, review workflow, tasks and notification orchestration.
- FastAPI owns model inference only; it does not decide official alert status.
- Feed adapters preserve original source metadata.
- Database stores metadata; object storage stores media binaries.
- Clients must not connect directly to the database.

## 5. Deployment topology
For development, use Docker Compose for PostgreSQL/PostGIS and optional Redis. Run React, Spring Boot and FastAPI locally. For production, use HTTPS, managed database, private service networking, secret management, backups, monitoring and access controls.
