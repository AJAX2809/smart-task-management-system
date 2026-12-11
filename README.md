# Smart Task Management System

A full-stack task management app with smart prioritization, analytics, and an AI assistant.

> **Portfolio note:** This repo is the source code. Clone and run locally (see below). It does not include a hosted live demo.

---

## Tech Stack

| Layer      | Technology                        |
|------------|-----------------------------------|
| Backend    | Spring Boot 3.2 (Java 17)         |
| Database   | MongoDB                           |
| Frontend   | React 18 + Vite                   |
| Charting   | Recharts                          |
| Styling    | Custom CSS (design tokens)        |

---

## Features

- **Smart Priority Engine** — calculates a 0–100 score per task based on overdue status, time-to-due, and category
- **Task CRUD** — create, update, delete, complete with real-time UI updates
- **Filters & Sorting** — all / pending / completed / overdue + sort by priority / due date / created
- **Analytics Dashboard** — workload gauge, completion rate, category pie, priority distribution
- **AI Assistant** — context-aware chat with task data; mock mode by default, real OpenAI optional
- **Auth** — register/login with BCrypt password hashing
- **Toast notifications**, empty states, loading states

---

## Project Structure

```
smart-task-management-system/
├── backend/                          # Spring Boot
│   └── src/main/java/com/smarttaskmanagement/
│       ├── model/          # User, Task (with enums)
│       ├── dto/            # Request/Response DTOs
│       ├── repository/     # MongoRepository interfaces
│       ├── service/        # Business logic
│       │   ├── UserService
│       │   ├── TaskService
│       │   ├── TaskPriorityService   ← Smart engine
│       │   ├── AnalyticsService
│       │   └── AiAssistantService
│       ├── controller/     # REST controllers
│       ├── config/         # Security, CORS, Mongo indexes
│       └── exception/      # Global error handler
│
└── frontend/                         # React + Vite
    └── src/
        ├── context/        # AuthContext
        ├── services/       # api.js (centralized axios)
        ├── hooks/          # useTasks, useAnalytics
        ├── utils/          # helpers.js
        ├── components/
        │   ├── layout/     # Sidebar, Header, AppLayout
        │   ├── ui/         # Card, Button, Badge, Modal, Input, StatCard, Spinner
        │   ├── tasks/      # TaskCard, TaskFormModal
        │   └── analytics/  # WorkloadGauge
        └── pages/
            ├── AuthPage
            ├── DashboardPage
            ├── TasksPage
            ├── AnalyticsPage
            └── AiAssistantPage
```

---

## Getting Started

### Prerequisites

- Java 17+
- Maven 3.9+ to run the backend from source (available as `mvn` on `PATH`)
- MongoDB running on `localhost:27017`
- Node.js 18+

The Windows backend script can run the packaged JAR without Maven when the JAR is present; Maven is required to compile source changes.

---

### 1. Start MongoDB

On Windows, start the installed MongoDB service from PowerShell:

```powershell
Start-Service MongoDB
```

Or start a local MongoDB process (create the data directory once):

```powershell
New-Item -ItemType Directory -Force C:\data\db
mongod --dbpath C:\data\db
```

On macOS/Linux:

```bash
mongod --dbpath /data/db
# Or with Docker:
docker run -d -p 27017:27017 --name mongo mongo:7
```

---

### 2. Run the Backend

On Windows, from the project root:

```powershell
.\scripts\run-backend.ps1
```

Or run it manually:

```bash
cd backend
mvn spring-boot:run
```

The API will be available at `http://localhost:8080`

**Optional:** Set your OpenAI API key for real AI responses:

PowerShell:

```powershell
$env:OPENAI_API_KEY = "your-api-key"
```

macOS/Linux:

```bash
export OPENAI_API_KEY=sk-...
```

To enable real AI responses, also set `app.ai.enabled=true` in `backend/src/main/resources/application.properties`. Mock responses remain enabled by default.

To use a non-default MongoDB connection, set `MONGODB_URI` before starting the backend. Include the database name in the URI, for example `mongodb://localhost:27017/your_database`. The default is `mongodb://localhost:27017/smart_task_management_db`.

---

### 3. Run the Frontend

On Windows, from the project root (the script installs locked dependencies on first run):

```powershell
.\scripts\run-frontend.ps1
```

Or run it manually:

```bash
cd frontend
npm install
npm run dev
```

Open `http://localhost:5173` in your browser.

---

## API Reference

### Auth
| Method | Endpoint             | Description     |
|--------|----------------------|-----------------|
| POST   | /api/auth/register   | Register user   |
| POST   | /api/auth/login      | Login           |
| GET    | /api/auth/user/{id}  | Get user info   |

### Tasks
| Method | Endpoint                       | Description          |
|--------|--------------------------------|----------------------|
| POST   | /api/tasks                     | Create task          |
| GET    | /api/tasks/{userId}            | Get all user tasks   |
| PUT    | /api/tasks/{taskId}            | Update task          |
| DELETE | /api/tasks/{taskId}            | Delete task          |
| PATCH  | /api/tasks/complete/{taskId}   | Mark as complete     |

### Analytics
| Method | Endpoint               | Description        |
|--------|------------------------|--------------------|
| GET    | /api/analytics/{userId}| Get analytics data |

### AI Assistant
| Method | Endpoint        | Description              |
|--------|-----------------|--------------------------|
| POST   | /api/ai/suggest | Ask the AI assistant     |

---

## Priority Score Algorithm

```
Score (0–100) = CategoryScore + TimeScore

CategoryScore:
  URGENT    → 40
  IMPORTANT → 25
  NORMAL    → 10
  OPTIONAL  →  0

TimeScore:
  Overdue          → 20–40 (scales with how overdue)
  Due within 24hrs → 20
  Due within 3 days→ 15
  Due within 7 days→  8
  Due 7+ days away →  2

Completed tasks always score 0.
```

---

## Workload Score Algorithm

```
Workload = (overdue × 3 + urgentPending × 2 + pending × 1) / 60 × 100

Labels:
  0–24  → Low (green)
  25–49 → Moderate (indigo)
  50–74 → High (amber)
  75–100→ Critical (red)
```

---

## Environment Variables

Set these variables in the environment where the backend process is started. Backend defaults are in `backend/src/main/resources/application.properties`.

| Variable          | Default               | Description                |
|-------------------|-----------------------|----------------------------|
| OPENAI_API_KEY    | (unset)               | For real AI responses      |
| MONGODB_URI       | mongodb://localhost:27017/smart_task_management_db | MongoDB connection |

---

## Push to GitHub

```bash
# From project root (first time only)
git init
git add .
git commit -m "Initial commit: Smart Task Management System full-stack app"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/smart-task-management-system.git
git push -u origin main
```

Create an empty repo on GitHub first (no README), then replace `YOUR_USERNAME` in the remote URL.

---

## Production Build

```bash
# Frontend
cd frontend
npm run build
# Output in frontend/dist/

# Backend
cd backend
mvn clean package
java -jar target/smart-task-management-system-1.0.0.jar
```
