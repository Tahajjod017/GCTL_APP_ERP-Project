# GCTL APP — Enterprise Resource Planning System

> A full-featured ERP web application built for **GCTL Infosys (Germany Computer and Telecommunication Limited)**, covering Human Resource Management, CRM, Employee Operations, Role-Based Access Control, and real-time notifications — all in a single unified platform.I worked on Approval Matrix and Field Services.

---

## Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [System Architecture](#system-architecture)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Authentication](#authentication)
- [API Documentation](#api-documentation)
- [Configuration](#configuration)
- [Author](#author)

---

## Overview

GCTL APP is a multi-module ERP system developed during a professional internship at **GCTL Infosys, Dhaka, Bangladesh**. The system is designed to manage the full lifecycle of enterprise operations — from employee onboarding and HR workflows to CRM lead tracking and approval management.

The application serves both a **web interface** (ASP.NET Core MVC with Razor views) and a **REST API** layer (for mobile and third-party integration), with a shared business logic and data layer underneath.

---

## Key Features

### Human Resource Management (HRM)
- Employee personal profiles and record management
- Leave application, approval workflow, and balance tracking
- Attendance tracking and reporting
- Payroll-related data management with date-precision handling
- Employee document storage with image processing

### Approval Matrix System
- Configurable multi-level approval workflows
- Increased operational efficiency by automating approval routing
- Real-time status updates via SignalR notifications

### CRM (Customer Relationship Management)
- Customer and lead management
- Lead source and activity type tracking
- Team assignment and organization management
- Sales pipeline visibility

### Role & Permission Management
- Granular role-based access control (RBAC)
- Per-controller, per-action permission assignment
- Admin settings for system-wide configuration

### Reporting & Export
- PDF report generation (QuestPDF)
- Excel export and import (EPPlus)
- Action log and audit trail

### Multi-language Support
- Cookie-based language selection middleware
- Localization context across all views
- Default: English, with extensible language support

### API Layer (Mobile Integration)
- RESTful API controllers with JWT Bearer authentication
- Swagger/OpenAPI documentation at `/swagger`
- Fully separated from MVC web routes

---

## System Architecture

The solution follows a **layered architecture** with clear separation of concerns across 4 projects:

```
GCTL_App.sln
│
├── Libraries/
│   ├── GCTL.Core          ← Domain layer: Models, Entities, ViewModels, Interfaces
│   ├── GCTL.Data          ← Data layer: EF Core DbContext, Migrations, Identity
│   └── GCTL.Service       ← Service layer: Business logic, PDF, Excel, SignalR, Email
│
└── UIs/
    └── GCTL_App           ← Presentation layer: MVC Controllers, Razor Views, APIs
```

### Dependency Flow

```
GCTL_App  →  GCTL.Service  →  GCTL.Core
                          →  GCTL.Data
          →  GCTL.Core
          →  GCTL.Data
```

The presentation layer never contains business logic. All operations flow through the service layer, keeping controllers thin and testable.

---

## Tech Stack

| Category | Technology |
|---|---|
| Framework | ASP.NET Core 8 (MVC + Web API) |
| Language | C# (.NET 8) |
| ORM | Entity Framework Core 8 |
| Raw SQL | Dapper 2.1 |
| Bulk Operations | EFCore.BulkExtensions 8 |
| Database | Microsoft SQL Server |
| Authentication | ASP.NET Core Identity + JWT Bearer + Cookie Auth |
| Real-time | SignalR |
| PDF Generation | QuestPDF 2025 |
| Excel Export/Import | EPPlus 8 |
| Image Processing | ImageSharp + SkiaSharp |
| Date/Time | NodaTime |
| Templating | RazorLight |
| API Docs | Swagger / Swashbuckle |
| UI Framework | CoreUI 5.4 |
| Frontend | Razor Pages, HTML5, CSS3, JavaScript |
| Testing | Selenium WebDriver |
| Data Seeding | Bogus |

---

## Project Structure

```
GCTL_APP_ERP-Project/
│
├── GCTL.Core/
│   ├── Models/                  ← Domain entities and Identity models
│   └── ViewModels/              ← DTOs and view models per module
│
├── GCTL.Data/
│   ├── AppDbContext.cs          ← EF Core DbContext with Identity
│   └── Migrations/              ← Database migration history
│
├── GCTL.Service/
│   ├── AccessPermissions/       ← Permission and access control services
│   ├── ActionLogAudit/          ← Audit trail logging
│   ├── AdminSettings/           ← General settings service
│   ├── RolePermissions/         ← Role-based permission management
│   └── [Module Services]/       ← HR, CRM, Leave, Employee, etc.
│
└── GCTL_App/
    ├── Controllers/             ← MVC and API controllers
    ├── Views/
    │   ├── EmployeePersonal/    ← Employee profile views
    │   ├── RolePermission/      ← Permission management views
    │   ├── CRM/                 ← CRM module views
    │   └── [Module Views]/
    ├── ViewModels/              ← Presentation-layer view models
    ├── Extensions/              ← Service registration extensions
    ├── EmailServicesMethod/     ← Email service implementation
    ├── wwwroot/
    │   ├── js/pages/            ← Module-specific JavaScript
    │   ├── css/                 ← Stylesheets
    │   └── media/               ← Uploaded images and media
    └── Program.cs               ← App entry point and configuration
```

---

## Getting Started

### Prerequisites

- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8)
- [SQL Server](https://www.microsoft.com/en-us/sql-server) (Express or Developer edition)
- [Visual Studio 2022](https://visualstudio.microsoft.com/) (v17+ recommended)

### Installation

**1. Clone the repository**
```bash
git clone https://github.com/Tahajjod017/GCTL_APP_ERP-Project.git
cd GCTL_APP_ERP-Project
```

**2. Configure the database connection**

Open `GCTL_App/appsettings.json` and update the connection string:
```json
"ConnectionStrings": {
  "connection": "Server=YOUR_SERVER; Database=HRM_DB_GCTL; Trusted_Connection=True; TrustServerCertificate=True;"
}
```

**3. Apply database migrations**
```bash
cd GCTL_App
dotnet ef database update --project ../GCTL.Data
```

**4. Run the application**
```bash
dotnet run
```

Or press **F5** in Visual Studio.

**5. Open in browser**
```
https://localhost:7000
```
The default landing page is the Login screen (`/Account/Login`).

---

## Authentication

The system uses a **dual authentication strategy**:

### Web (MVC) — Cookie Authentication
- Session-based cookies with HttpOnly and Secure flags
- 30-minute sliding expiration
- Login: `/Account/Login`
- Logout: `/Account/Logout`
- Access Denied: `/Home/AccessDenied`
- Account lockout after **3 failed attempts** (30-minute lockout)

### API (Mobile/Integration) — JWT Bearer
- JWT tokens issued on API login
- Token validity: 30 minutes (configurable in `appsettings.json`)
- Pass token as: `Authorization: Bearer <token>`
- Dynamic issuer/audience validation based on incoming request host

### Authorization Policies
| Policy | Scheme | Used By |
|---|---|---|
| `WebPolicy` | Cookies | MVC Controllers and Views |
| `ApiPolicy` | JwtBearer | API Controllers |

---

## API Documentation

Swagger UI is available in **Development mode** at:
```
https://localhost:7000/swagger
```

All API endpoints are separated from MVC routes and decorated with `[ApiController]`. JWT token authentication is required for all API calls.

---

## Configuration

Key settings in `appsettings.json`:

```json
{
  "ConnectionStrings": {
    "connection": "your-sql-server-connection-string"
  },
  "Jwt": {
    "Key": "your-secret-key-minimum-32-characters",
    "TokenValidityMins": 30
  },
  "ApplicationSettings": {
    "VirtualPath": "FMS"
  },
  "SMSSetting": {
    "IsEnabled": true,
    "UserId": "your-sms-provider-id",
    "Password": "your-sms-password"
  }
}
```

> **Security Note:** Never commit real credentials to version control. Use [.NET User Secrets](https://learn.microsoft.com/en-us/aspnet/core/security/app-secrets) or environment variables for sensitive values in production.

---

## Author

**Tahajjod Bhuiya**
Full-Stack ASP.NET Core Engineer
American International University — Bangladesh (AIUB), CSE

- GitHub: [@Tahajjod017](https://github.com/Tahajjod017)
- LinkedIn: [tahajjod-bhuiya-62](https://linkedin.com/in/tahajjod-bhuiya-62)
- Email: tahajjod.bhuiya98@gmail.com

---

*Developed during internship at GCTL Infosys (Germany Computer and Telecommunication Limited), Dhaka, Bangladesh.*
