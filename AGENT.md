# AGENT.md

## Project

课程设计组队管理系统。目标是完成一个可本地运行的课程实训项目，主链路包括注册登录、队长创建队伍、管理员审核队伍、学生申请入队、队长审核申请、成员管理和 MySQL 持久化。

## Fixed Stack

- Frontend: React + Vite + pnpm
- Backend: Spring Boot + Maven
- Database: MySQL 8.x
- Local database runtime: Docker Compose
- Auth: JWT, not in-memory token

## Confirmed Product Decisions

1. Use JWT for login authentication. Do not use volatile in-memory token storage.
2. New teams start as `PENDING`.
3. Students can apply only after an admin changes the team status to `OPEN`.
4. Admin delete/disable team means setting team status to `CLOSED`; do not physically delete teams in the first implementation.
5. First milestone is the local runnable main workflow. Dockerfile, image build, Kubernetes YAML, Ingress, LocalPV, and HA evidence are later milestones.

## Required Layout

```text
frontend/
backend/
database/
docs/
scripts/
docker-compose.yml
README.md
```

Important docs:

- `docs/development-plan.md`: confirmed implementation plan.
- `docs/agent-log.md`: record Plan, Prompt, errors, fixes, and verification evidence.

## Business Roles

- `STUDENT`: register/login, browse open teams, apply to teams, view own team and applications.
- `LEADER`: create teams, view and review applications for own teams, view members, remove members.
- `ADMIN`: review teams, list users, view all teams and members, add/remove members, close teams.

## Core Tables

Implement and maintain at least:

- `users`
- `teams`
- `team_applications`
- `team_members`

Keep `teams.current_members` consistent with `team_members` through backend service transactions.

## Backend Rules

1. Validate email format, required fields, role values, and positive team capacity.
2. Store passwords with BCrypt.
3. Protect write APIs with JWT and role checks.
4. A student cannot repeatedly apply to the same team.
5. A student cannot apply to a non-`OPEN` team, full team, or team where they are already a member.
6. A leader can only review applications for their own team.
7. Approving an application must update application status, insert `team_members`, recalculate `current_members`, and set team status to `FULL` when capacity is reached.
8. Removing a member must recalculate `current_members`; if the team was `FULL` and now has capacity, restore status to `OPEN`.
9. The leader cannot remove themselves from their own team in the first implementation.
10. Prefer logical close over physical delete for teams.

## Frontend Rules

1. All page data must come from real backend APIs.
2. Do not implement static-only mock pages as the final behavior.
3. Include loading, empty, and error states for list/detail/forms.
4. Display backend business errors clearly, including duplicate application, full team, non-open team, and forbidden operation.
5. After any mutating operation, re-fetch backend data instead of only changing local UI state.
6. Provide at least these pages:
   - Login/Register
   - Team List
   - Create Team
   - Team Detail
   - My Team
   - Admin Management

## Local Commands

Start MySQL:

```powershell
docker compose up -d mysql
```

Load Java/Maven environment:

```powershell
. .\scripts\env.ps1
```

Start backend:

```powershell
cd backend
mvn spring-boot:run
```

Start frontend:

```powershell
cd frontend
pnpm install
pnpm dev
```

## Implementation Order

1. Database and Docker Compose initialization.
2. Backend project setup.
3. Backend entities, repositories, DTOs, exceptions.
4. Auth and user APIs.
5. Team APIs.
6. Application APIs.
7. Member APIs.
8. Backend main workflow verification.
9. Frontend project setup.
10. Frontend API client, auth state, router.
11. Six required pages.
12. Frontend/backend integration.
13. README and agent log updates.

## Reporting Requirements

Keep `docs/agent-log.md` updated with:

- Prompts used for planning and implementation.
- Plan summary.
- Errors encountered.
- Fixes applied.
- Verification commands and results.

The final experiment report later needs evidence for VibeCoding, Dockerfile/image/container, Kubernetes availability, Kubernetes deployment, optional Docker Compose/Nginx Ingress/LocalPV/HA, and a 400+ Chinese character course summary.

