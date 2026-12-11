# Migration Report: Smart Life Admin -> Smart Task Management System

## Naming applied
| Item | Old | New |
|---|---|---|
| Display name | Smart Life Admin (Assistant) | Smart Task Management System |
| Root directory | smart-life-admin-main | smart-task-management-system |
| Java package / Maven groupId | com.smartlife | com.smarttaskmanagement |
| Main class | SmartLifeAdminApplication | SmartTaskManagementApplication |
| Maven artifactId (backend / parent) | smart-life-admin / smart-life-admin-parent | smart-task-management-system / smart-task-management-system-parent |
| npm name | smart-life-admin-frontend | smart-task-management-system-frontend |
| MongoDB database | smartlife_db | smart_task_management_db |
| localStorage key | sla_user | smart_task_management_user |

## Renamed files / folders
- smart-life-admin-main/ -> smart-task-management-system/
- backend/src/main/java/com/smartlife/ -> .../com/smarttaskmanagement/ (all 23 classes moved with it)
- SmartLifeAdminApplication.java -> SmartTaskManagementApplication.java

## Modified files (content)
- pom.xml, backend/pom.xml (groupId, artifactId, name, description)
- backend/src/main/resources/application.properties (DB name/URI, log package)
- All 23 backend .java files (package/import statements); AiAssistantService.java also has the AI system-prompt wording
- frontend/package.json, frontend/package-lock.json (name)
- frontend/index.html (title)
- frontend/src/components/layout/Header.jsx, Sidebar.jsx
- frontend/src/pages/AuthPage.jsx, AiAssistantPage.jsx
- frontend/src/context/AuthContext.jsx (localStorage key)
- README.md

## Behavior-visible changes (please read)
1. **New database name.** Data in `smartlife_db` is NOT migrated. To keep it:
   `mongodump --db smartlife_db` then `mongorestore --nsFrom 'smartlife_db.*' --nsTo 'smart_task_management_db.*' dump/`
2. **localStorage key changed**, so existing browser sessions are logged out once.
3. **AI system prompt** now says "task management assistant" instead of "life admin assistant".
4. UI taglines mentioning "life" were reworded to "tasks".
No API paths, request/response shapes, models, validations or business logic were changed.

## Intentionally NOT changed
- Generic terms: `smart` in "Smart Priority Engine", `smart-mock-v1` AI mock model id, `Admin` in framework names.
- `.anyRequest().permitAll()` in SecurityConfig (see audit below).

## Verification
- Frontend: `npm install` + `npm run build` succeeded (vite, 2636 modules).
- Old-name search across all files: 0 matches.
- Java: every package declaration matches its directory; every project import resolves to an existing file; javac syntax parse shows no syntax errors.
- **Maven compile/tests NOT run**: Maven Central was unreachable from the build environment. There are no unit tests in the project (no src/test). Please run `mvn clean package` locally.
- **App startup and MongoDB connectivity NOT verified** (no MongoDB/Maven available here). The DB name is consistent in `spring.data.mongodb.uri` and `spring.data.mongodb.database`.
- No frontend tests exist (no test script in package.json).

## Feature audit (from reading the code; not run end to end)
| Feature | Status | Notes |
|---|---|---|
| Task create/update/delete/complete | Implemented | /api/tasks CRUD + PATCH complete |
| Priority calculation | Implemented (rule-based) | Category base score + overdue/near-due bonus, 0-100; fixed weights |
| Status tracking | Partially | Status enum with DONE; completion via endpoint; no workflow/board stages |
| Productivity analytics | Implemented (basic) | Completion rate, category/priority distribution, workload gauge |
| Dashboard | Implemented | Frontend page over analytics + tasks |
| AI recommendations | Mock by default | Task-data-based canned responses; OpenAI call only if app.ai.enabled=true and a key is set; disabled in default config |
| User authentication | Partially / weak | BCrypt registration + login, but no token/session; all endpoints are permitAll and identify the user by `userId` in the URL, so any caller can read or modify any user's data |
| REST APIs | Implemented | /api/auth, /api/tasks, /api/analytics, /api/ai |
| Database operations | Implemented | Spring Data MongoDB repos, index config |

## Proposed improvements (NOT implemented; awaiting approval)
1. Real auth: JWT (or session) and derive userId from the token instead of the URL; lock down endpoints (highest priority, security issue).
2. Honor `MONGODB_URI` env var in application.properties (README documents it but the property is hard-coded) and add the `.env.example` the README mentions (file does not exist).
3. Task fields for a task-management product: assignee, tags, subtasks, recurring tasks, richer status (TODO / IN_PROGRESS / BLOCKED / DONE).
4. Productivity trends over time (tasks completed per week), overdue trend.
5. Add backend unit tests (TaskPriorityService is easy to test) and frontend tests.
6. Add a LICENSE file (none was present in the ZIP, so no notices were altered).
