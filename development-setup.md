# Setup
Requirements: JDK 17+, Maven, Python 3.10+, Node 20+, Docker Desktop, Android Studio.
Docker: from root run `docker compose up --build`. Web localhost:5173, API localhost:8080/api/health, AI localhost:8000/docs.
Local: apply database/schema.sql; run backend with `mvn spring-boot:run`; AI with `pip install -r requirements.txt && uvicorn app.main:app --reload`; web with `npm install && npm run dev`. Android open android/ in Android Studio. Emulator API host is 10.0.2.2.
Change default credentials and add secure auth, CORS, HTTPS and upload limits before deployment.
