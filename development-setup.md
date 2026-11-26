# ROADGUARD AI – Development Setup

## 1. Prerequisites
Install:
- Git
- Java 21 JDK
- Maven 3.9+
- Python 3.11 (use a version supported by the selected PyTorch build)
- Node.js LTS and npm
- Android Studio (for Android client)
- Docker Desktop / Docker Engine
- PostgreSQL with PostGIS (or run via Docker)
- IDE: IntelliJ IDEA or VS Code; Android Studio for mobile

Check versions:
```bash
git --version
java -version
mvn -version
python --version
node --version
npm --version
docker --version
```

## 2. Create local environment files
Create `.env` files from `.env.example` templates when those are added. Never commit passwords, API keys, signing keys or service-account files. Add `.env`, model weights, uploaded media and secrets to `.gitignore`.

## 3. Start PostgreSQL + PostGIS
A simple local Docker command:
```bash
docker run --name roadguard-postgres \
  -e POSTGRES_DB=roadguard \
  -e POSTGRES_USER=roadguard_user \
  -e POSTGRES_PASSWORD=change_this_local_password \
  -p 5432:5432 -d postgis/postgis:16-3.4
```
For a real project, use a strong local secret and do not reuse it in production.

Apply schema:
```bash
psql -h localhost -p 5432 -U roadguard_user -d roadguard -f database/schema.sql
```

## 4. Run Java Spring Boot backend
Create the Spring Boot service with:
- Java 21
- Spring Web
- Spring Security
- Spring Data JPA
- PostgreSQL Driver
- Bean Validation
- Flyway or Liquibase migrations
- Actuator

Configure database URL and credentials using environment variables. Start:
```bash
cd backend-java
./mvnw spring-boot:run
```
On Windows:
```powershell
mvnw.cmd spring-boot:run
```

## 5. Run Python AI service
```bash
cd ai-engine
python -m venv .venv
```
Activate:
- Windows PowerShell: `.venv\Scripts\Activate.ps1`
- macOS/Linux: `source .venv/bin/activate`

Install dependencies after creating `requirements.txt`:
```bash
python -m pip install --upgrade pip
pip install fastapi uvicorn opencv-python ultralytics torch torchvision python-multipart
```
PyTorch installation command can vary by operating system and CUDA/GPU. Use the official PyTorch selector for the correct build.

Start FastAPI after `main.py` is created:
```bash
uvicorn api.main:app --reload --host 127.0.0.1 --port 8001
```

## 6. Run React web application
After creating the React app:
```bash
cd frontend
npm install
npm run dev
```
Keep API base URLs in environment configuration, not hard-coded across components.

## 7. Android application
- Create an Android project using Kotlin.
- Configure development API base URL.
- Request location permission only when the user uses a location-dependent feature.
- Provide manual location selection if permission is denied.
- Use Android secure storage for tokens.
- Configure FCM only after Firebase project setup.
- Do not embed server secrets in the APK.

## 8. Service URLs for local development
- React dev server: commonly `http://localhost:5173`
- Spring Boot: commonly `http://localhost:8080`
- FastAPI: `http://127.0.0.1:8001`
- PostgreSQL: `localhost:5432`

Android emulator access to host services usually uses `10.0.2.2` instead of `localhost`; physical devices need the development machine's reachable LAN address. Use HTTPS for production.

## 9. Development rules
- Use database migrations after the initial schema.
- Validate and limit uploaded files.
- Store media outside the public web root.
- Use signed URLs or authenticated media access.
- Keep AI inference asynchronous for videos and large files.
- Add unit, integration and API tests.
- Add health checks and structured logs.
- Use synthetic/sample data for demos unless real data use is authorized.
- Verify official data-feed access terms and update frequency before integration.
