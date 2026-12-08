# ROADGUARD AI
AI Smart Road Damage Detection, Disaster Monitoring, Climate Alerts & Public Safety Platform.

Includes React/JavaScript web portal + admin dashboard, Java Spring Boot REST API, Python FastAPI AI service scaffold (YOLO/PyTorch/OpenCV integration point), Kotlin Android starter, PostgreSQL/PostGIS schema, Docker Compose, setup and architecture docs.

## Run with Docker
Install Docker Desktop, copy `.env.example` to `.env`, then run `docker compose up --build`.
Web: http://localhost:5173 | API: http://localhost:8080/api/health | AI docs: http://localhost:8000/docs

Important: this is a runnable starter scaffold, not a production-certified safety system. AI model weights/training, real provider alert feeds, secure authentication, Android API calls and persistence integration require follow-up implementation/testing.
