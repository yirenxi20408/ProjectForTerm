# Agent Log

## Plan

### 2026-07-07 Confirmed Development Plan

- Project: 课程设计组队管理系统.
- Stack: React + Vite + pnpm, Spring Boot + Maven, MySQL 8.x through Docker Compose.
- Auth decision: use JWT instead of in-memory token.
- Team review decision: newly created teams are `PENDING`; students can apply only after admin approval to `OPEN`.
- Delete decision: admin delete/disable changes team status to `CLOSED`, no physical delete in first implementation.
- Scope decision: first complete the local runnable main workflow; Dockerfile and Kubernetes deployment evidence will be added later.
- Full plan saved in `docs/development-plan.md`.

## Prompts

### 2026-07-07 Initial Project Prompt

User requested a local course project named "课程设计组队管理系统" with registration/login, team publishing, team application, leader review, member management, admin review/adjustment, and MySQL persistence. User required the first response to be a plan only.

### 2026-07-07 Confirmation Prompt

User confirmed:

- Change auth from in-memory token to database token table or JWT.
- Team creation should be pending admin approval.
- Admin delete should change status to `CLOSED`.
- Complete the local runnable main workflow first, then add Dockerfile/Kubernetes evidence later.
- Summarize the plan as Markdown and write necessary information to `AGENT.md`.

## Errors And Fixes

## Verification
