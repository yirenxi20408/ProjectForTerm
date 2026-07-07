# 课程设计组队管理系统开发计划

## 1. 项目目标

项目名称：课程设计组队管理系统

目标：完成一个可本地运行的课程设计组队系统，支持用户注册登录、队长发布队伍、学生申请入队、队长审核申请、成员管理、管理员审核和调整队伍，并将用户、队伍、申请、成员数据持久化到 MySQL。

## 2. 已确认决策

1. 登录认证不使用内存 token，采用 JWT。
2. 队伍创建后默认状态为 `PENDING`，必须由管理员审核为 `OPEN` 后才允许申请。
3. 管理员删除队伍采用逻辑关闭，即将状态改为 `CLOSED`，不做物理删除。
4. 当前阶段优先完成本地运行主链路；Dockerfile、镜像构建、Kubernetes YAML 和部署证据后续再补。

## 3. 技术栈

- 前端：React + Vite + pnpm
- 后端：Spring Boot + Maven
- 数据库：MySQL 8.x
- 本地数据库启动：Docker Compose
- 认证：JWT
- 权限：简单角色字段 + 后端接口校验

## 4. 推荐目录结构

```text
ProjectForTerm/
  frontend/
    src/
      api/
      components/
      pages/
      router/
      store/
      styles/
  backend/
    src/main/java/.../
      config/
      controller/
      service/
      repository/
      entity/
      dto/
      exception/
    src/main/resources/
      application.yml
  database/
    schema.sql
    seed.sql
  docs/
    agent-log.md
    development-plan.md
  scripts/
    env.ps1
    check-env.ps1
  docker-compose.yml
  README.md
  AGENT.md
```

## 5. 数据库表设计

第一阶段实现 4 张核心表：`users`、`teams`、`team_applications`、`team_members`。暂不实现 `team_files`。

### 5.1 users

```sql
CREATE TABLE users (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(64) NOT NULL UNIQUE,
  email VARCHAR(128) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(20) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

字段约束：

- `role` 可选：`STUDENT`、`LEADER`、`ADMIN`
- `username` 唯一
- `email` 唯一且格式合法
- `password_hash` 使用 BCrypt

### 5.2 teams

```sql
CREATE TABLE teams (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  course_name VARCHAR(100) NOT NULL,
  topic VARCHAR(200) NOT NULL,
  description TEXT,
  max_members INT NOT NULL,
  current_members INT NOT NULL DEFAULT 1,
  leader_id BIGINT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
  remark VARCHAR(255),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (leader_id) REFERENCES users(id)
);
```

字段约束：

- `status` 可选：`PENDING`、`OPEN`、`FULL`、`CLOSED`、`REJECTED`
- 队伍创建后默认 `PENDING`
- 队长创建队伍时自动成为 `team_members` 中的 `LEADER`

### 5.3 team_applications

```sql
CREATE TABLE team_applications (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  team_id BIGINT NOT NULL,
  applicant_id BIGINT NOT NULL,
  reason TEXT NOT NULL,
  remark VARCHAR(255),
  status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
  review_comment VARCHAR(255),
  reviewed_by BIGINT,
  reviewed_at DATETIME,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uk_team_applicant (team_id, applicant_id),
  FOREIGN KEY (team_id) REFERENCES teams(id),
  FOREIGN KEY (applicant_id) REFERENCES users(id),
  FOREIGN KEY (reviewed_by) REFERENCES users(id)
);
```

字段约束：

- `status` 可选：`PENDING`、`APPROVED`、`REJECTED`
- 同一个学生不能重复申请同一个队伍

### 5.4 team_members

```sql
CREATE TABLE team_members (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  team_id BIGINT NOT NULL,
  user_id BIGINT NOT NULL,
  member_role VARCHAR(20) NOT NULL,
  joined_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uk_team_user (team_id, user_id),
  FOREIGN KEY (team_id) REFERENCES teams(id),
  FOREIGN KEY (user_id) REFERENCES users(id)
);
```

字段约束：

- `member_role` 可选：`LEADER`、`MEMBER`
- 同一个用户不能重复加入同一个队伍

## 6. REST API 设计

### 6.1 通用约定

认证请求头：

```http
Authorization: Bearer <jwt>
```

成功返回示例：

```json
{
  "data": {},
  "message": "ok"
}
```

错误返回示例：

```json
{
  "code": "TEAM_FULL",
  "message": "队伍已满，不能继续申请"
}
```

常见错误码：

- `VALIDATION_ERROR`
- `UNAUTHORIZED`
- `FORBIDDEN`
- `USERNAME_EXISTS`
- `EMAIL_EXISTS`
- `INVALID_CREDENTIALS`
- `TEAM_NOT_OPEN`
- `TEAM_FULL`
- `DUPLICATE_APPLICATION`
- `ALREADY_MEMBER`
- `NOT_TEAM_LEADER`
- `RESOURCE_NOT_FOUND`

### 6.2 认证与用户

#### POST /api/auth/register

请求字段：

```json
{
  "username": "student1",
  "email": "student1@example.com",
  "password": "123456",
  "role": "STUDENT"
}
```

返回字段：

```json
{
  "id": 1,
  "username": "student1",
  "email": "student1@example.com",
  "role": "STUDENT"
}
```

错误场景：

- 用户名重复
- 邮箱重复
- 邮箱格式非法
- 密码为空或过短
- 角色非法

#### POST /api/auth/login

请求字段：

```json
{
  "username": "student1",
  "password": "123456"
}
```

返回字段：

```json
{
  "token": "jwt-token",
  "user": {
    "id": 1,
    "username": "student1",
    "email": "student1@example.com",
    "role": "STUDENT"
  }
}
```

错误场景：

- 账号不存在
- 密码错误

#### GET /api/users/me

返回当前登录用户。

#### GET /api/users

管理员查询用户列表。

错误场景：

- 未登录
- 非管理员访问

### 6.3 队伍

#### GET /api/teams

查询参数：

- `status`
- `keyword`
- `availableOnly`

返回字段：

```json
[
  {
    "id": 1,
    "name": "智能排课系统小组",
    "courseName": "软件工程课程设计",
    "topic": "React + Spring Boot",
    "maxMembers": 5,
    "currentMembers": 3,
    "leaderId": 2,
    "leaderName": "leader1",
    "status": "OPEN",
    "remark": "需要前端同学"
  }
]
```

#### POST /api/teams

队长创建队伍。

请求字段：

```json
{
  "name": "智能排课系统小组",
  "courseName": "软件工程课程设计",
  "topic": "React + Spring Boot",
  "description": "完成一个排课管理系统",
  "maxMembers": 5,
  "remark": "需要熟悉前端或数据库"
}
```

业务规则：

- 只有 `LEADER` 可以创建队伍
- 创建后状态为 `PENDING`
- 创建后自动将队长写入 `team_members`
- `current_members` 初始为 1

#### GET /api/teams/{id}

返回队伍详情，包括成员列表和申请概况。

#### PATCH /api/teams/{id}

队长或管理员修改队伍信息。

可修改字段：

- `name`
- `courseName`
- `topic`
- `description`
- `maxMembers`
- `remark`

错误场景：

- 非队长或管理员操作
- `maxMembers` 小于当前成员数

#### PATCH /api/teams/{id}/status

管理员审核或调整队伍状态。

请求字段：

```json
{
  "status": "OPEN",
  "remark": "审核通过"
}
```

允许状态：

- `OPEN`
- `CLOSED`
- `REJECTED`

错误场景：

- 非管理员操作
- 状态非法

#### DELETE /api/teams/{id}

管理员逻辑关闭队伍，即更新为 `CLOSED`。

### 6.4 申请

#### POST /api/teams/{id}/applications

学生提交入队申请。

请求字段：

```json
{
  "reason": "我熟悉 React，可以负责前端页面",
  "remark": "希望加入"
}
```

业务规则：

- 只有 `STUDENT` 可以申请
- 队伍必须是 `OPEN`
- 队伍不能满员
- 不能重复申请同一队伍
- 已经是成员不能申请

#### GET /api/teams/{id}/applications

队长查询自己队伍的申请列表。

错误场景：

- 非本队队长访问

#### GET /api/applications/my

学生查询自己的申请记录。

#### PATCH /api/applications/{id}/review

队长审核申请。

请求字段：

```json
{
  "decision": "APPROVED",
  "reviewComment": "欢迎加入"
}
```

业务规则：

- 队长只能审核自己队伍的申请
- 只能审核 `PENDING` 申请
- 同意申请时写入 `team_members`
- 同意申请时重新计算并更新 `teams.current_members`
- 达到人数上限后自动改为 `FULL`

### 6.5 成员

#### GET /api/teams/{id}/members

查询队伍成员。

#### POST /api/teams/{id}/members

管理员手动添加成员。

请求字段：

```json
{
  "userId": 3,
  "memberRole": "MEMBER"
}
```

业务规则：

- 只有管理员可操作
- 用户不能已在队伍中
- 队伍不能超过人数上限
- 添加后重新计算人数
- 满员后自动改为 `FULL`

#### DELETE /api/teams/{teamId}/members/{userId}

队长或管理员移除成员。

业务规则：

- 队长只能移除自己队伍的普通成员
- 管理员可移除成员
- 队长不能移除自己
- 移除后重新计算人数
- 如果原状态为 `FULL` 且移除后未满员，状态恢复为 `OPEN`

## 7. 前端页面拆分

### 7.1 登录注册页

路径建议：`/login`

功能：

- 登录和注册表单切换
- 注册时绑定邮箱
- 注册时选择角色
- 登录成功后保存 JWT 和用户信息
- 根据角色显示导航入口

状态：

- 登录中
- 注册中
- 表单校验错误
- 后端错误提示

### 7.2 队伍列表页

路径建议：`/teams`

功能：

- 展示可加入队伍
- 支持关键词查询
- 支持只看可申请队伍
- 查看详情
- 学生点击“申请入队”后弹窗填写申请理由和备注

状态：

- 加载中
- 空列表
- 申请提交中
- 业务错误提示，例如队伍已满、重复申请、队伍未开放

### 7.3 创建队伍页

路径建议：`/teams/new`

功能：

- 队长填写队伍名称、课程、方向、人数上限、说明、备注
- 提交后创建 `PENDING` 队伍
- 创建成功后跳转队伍详情或我的队伍页

状态：

- 非队长显示无权限
- 表单校验错误
- 提交中

### 7.4 队伍详情页

路径建议：`/teams/:id`

功能：

- 展示队伍详情
- 展示成员列表
- 队长展示申请列表
- 队长同意或拒绝申请

状态：

- 加载中
- 无成员
- 无申请
- 审核提交中
- 审核后重新请求详情、成员、申请数据

### 7.5 我的队伍页

路径建议：`/my`

功能：

- 当前用户查看所在队伍
- 查看成员列表
- 学生查看自己的申请状态
- 队长移除成员

状态：

- 暂无队伍
- 暂无申请
- 移除成员确认和错误提示

### 7.6 管理员管理页

路径建议：`/admin`

功能：

- 管理员查看所有队伍
- 审核队伍为 `OPEN`、`REJECTED` 或 `CLOSED`
- 查看成员
- 添加成员
- 剔除成员
- 查看用户列表用于添加成员

状态：

- 非管理员显示无权限
- 队伍列表加载中
- 成员列表加载中
- 添加或剔除成员后重新请求后端数据

## 8. 后端模块拆分

```text
backend/src/main/java/.../
  config/
    JwtConfig
    AuthInterceptor 或 JwtFilter
    WebConfig
  controller/
    AuthController
    UserController
    TeamController
    ApplicationController
    MemberController
  service/
    AuthService
    UserService
    TeamService
    ApplicationService
    MemberService
  repository/
    UserRepository
    TeamRepository
    TeamApplicationRepository
    TeamMemberRepository
  entity/
    UserEntity
    TeamEntity
    TeamApplicationEntity
    TeamMemberEntity
  dto/
    request/
    response/
    ApiResponse
    ErrorResponse
  exception/
    BusinessException
    GlobalExceptionHandler
```

关键实现要求：

- 使用事务保证申请审核、成员写入、人数更新一致。
- 所有写操作必须做角色和资源归属校验。
- 前端不能决定队伍是否满员，必须以后端校验为准。
- 页面操作完成后必须重新请求后端数据。

## 9. 实现顺序

1. 完成数据库脚本：`database/schema.sql`、`database/seed.sql`。
2. 检查并完善 `docker-compose.yml`，确保 MySQL 首次启动自动执行初始化脚本。
3. 搭建 Spring Boot Maven 后端项目。
4. 配置 MySQL 连接、JPA、JWT、BCrypt。
5. 实现实体、Repository、统一响应和异常处理。
6. 实现注册、登录、获取当前用户、管理员用户列表。
7. 实现队伍创建、列表、详情、状态审核、逻辑关闭。
8. 实现申请提交、我的申请、队长审核申请。
9. 实现成员查询、管理员添加成员、队长或管理员移除成员。
10. 使用接口测试验证后端主链路。
11. 搭建 React + Vite + pnpm 前端。
12. 实现 API 封装、登录态保存、路由守卫、角色导航。
13. 实现登录注册页、队伍列表页、创建队伍页。
14. 实现队伍详情页、我的队伍页、管理员管理页。
15. 前后端联调，补齐加载、空状态、错误提示。
16. 更新 `README.md` 和 `docs/agent-log.md`。
17. 做本地验收测试。

## 10. 本地启动方式

启动 MySQL：

```powershell
docker compose up -d mysql
```

加载本项目 Java/Maven 环境：

```powershell
. .\scripts\env.ps1
```

启动后端：

```powershell
cd backend
mvn spring-boot:run
```

启动前端：

```powershell
cd frontend
pnpm install
pnpm dev
```

数据库初始化：

- 首次启动 MySQL 时通过 Docker 挂载自动执行 `database/schema.sql` 和 `database/seed.sql`。
- 如果 MySQL 数据卷已经存在，自动初始化不会重复执行，需要 README 提供手动导入命令。

## 11. 验收方式

### 11.1 主链路验收

1. 注册学生、队长、管理员。
2. 登录后根据角色展示不同操作入口。
3. 队长创建队伍，状态为 `PENDING`。
4. 管理员审核队伍为 `OPEN`。
5. 学生浏览队伍并提交入队申请。
6. 重复申请同一队伍时前端显示后端错误。
7. 队长查看申请并同意。
8. 同意后成员表新增记录，队伍人数更新。
9. 队伍满员后状态自动变为 `FULL`。
10. 队长或管理员移除成员后，人数和状态重新计算。
11. 管理员可以关闭队伍为 `CLOSED`。

### 11.2 数据库验收

MySQL 中可以查询到以下表和主链路数据：

- `users`
- `teams`
- `team_applications`
- `team_members`

### 11.3 文档验收

- `README.md` 写清楚启动命令、账号、数据库初始化方式。
- `docs/agent-log.md` 记录 Plan、Prompt、报错和修复。
- `docs/development-plan.md` 保存确认后的开发计划。

## 12. 风险点

1. JWT 需要配置固定密钥和过期时间；密钥不能写成生产级明文规范，但课程本地项目可放在配置或环境变量中。
2. MySQL 初始化脚本只在首次创建数据卷时执行，重复调试可能需要手动清理 volume 或手动导入。
3. 申请审核和成员调整必须使用事务，否则容易出现 `current_members` 与成员表不一致。
4. 队伍状态 `FULL` 与 `OPEN` 的切换要集中在后端服务层处理，避免多个接口各写一套逻辑。
5. 管理员关闭队伍后，前端应禁止继续申请。
6. 第一阶段不做 Dockerfile 和 Kubernetes 部署；实验报告对应证据需要后续补齐。

