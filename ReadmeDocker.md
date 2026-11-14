Readme.md


# Docker Configuration & Deployment Guide

## 1. Project Overview

This repository contains the application source code and its Docker configuration.

The purpose of this Docker setup is to simplify application deployment, containerization, and local development.

## 2. Docker Configuration

The following files are used for Docker configuration:

| File | Description |
|---|---|
| `Dockerfile` | Defines the application image build instructions. |
| `docker-compose.yml` | Defines and manages the application services and containers. |
| `.dockerignore` | Excludes unnecessary files from the Docker build context. |
| `.gitignore` | Prevents specified files and folders from being tracked by Git. |

## 3. Prerequisites

Install the following software before running the project:

- Docker Desktop
- Git
- Docker Compose (included with modern Docker Desktop installations)

## 4. Run the Application Using Docker

Clone the repository:

```bash
git clone YOUR_REPOSITORY_URL
```

Navigate to the project directory:

```bash
cd GCTL_APP_ERP-Project
```

Build and start the application:

```bash
docker compose up --build -d
```

Check running containers:

```bash
docker ps
```

View application logs:

```bash
docker compose logs -f
```

Stop the application:

```bash
docker compose down
```

## 5. Application Access

After successful container startup, access the application through:

`http://localhost:8080`

The application URL and port depend on the port mapping configured in `docker-compose.yml`.

## 6. Docker Management Commands

Rebuild and start containers:

```bash
docker compose up --build -d
```

Stop containers:

```bash
docker compose stop
```

Restart containers:

```bash
docker compose restart
```

View container status:

```bash
docker compose ps
```

View application logs:

```bash
docker compose logs -f
```

Stop and remove containers:

```bash
docker compose down
```

## 7. Development Contribution

Docker configuration and documentation contribution:

- Configured Docker-based application deployment.
- Added Dockerfile for application containerization.
- Added Docker Compose configuration for service orchestration.
- Added Docker build exclusions through `.dockerignore`.
- Documented Docker setup and execution instructions.
- Verified application accessibility through the configured local port.

## 8. Security Notes

- Do not commit passwords, API keys, JWT secrets, or private credentials.
- Keep environment-specific configuration outside publicly accessible source files.
- Use `.env.example` for documenting required environment variables without exposing actual secrets.
- Do not include confidential database backups in the repository.

## 9. Git Development History

The Git repository maintains commit history for tracking development changes and configuration updates.

To view the commit history:

```bash
git log --oneline --graph --decorate
```

To view the current branch:

```bash
git branch --show-current
```

---

**Documentation:** Docker Configuration & Deployment Guide

**Application Port:** 8080

**Containerization:** Docker / Docker Compose