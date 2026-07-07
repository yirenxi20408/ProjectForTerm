# Project For Term

## Load Local Toolchain

```powershell
. .\scripts\env.ps1
```

## Check Environment

```powershell
.\scripts\check-env.ps1
```

## Agent CLI

OpenCode CLI is installed globally:

```powershell
opencode --version
```

DeepSeek API keys are personal secrets. Configure them locally in the CLI or your user environment, and do not commit them to this repository.

## Start MySQL

```powershell
Copy-Item .env.example .env
docker compose up -d mysql
```

Default connection:

- Host: `localhost`
- Port: `3306`
- Database: `project_for_term`
- User: `term_user`
- Password: `TermUser@123`
- Root password: `Ab123456`

## Course Project Layout

- `frontend/`: React + Vite app
- `backend/`: Spring Boot REST API
- `database/`: `schema.sql` and `seed.sql`
- `docs/`: process notes, screenshots, and `agent-log.md`
