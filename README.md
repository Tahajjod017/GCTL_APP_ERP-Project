# GCTL Field Services Module

> **My contribution to the GCTL ERP system** — a large-scale, multi-module Enterprise Resource Planning platform built at GCTL Infosys (Germany Computer and Telecommunication Limited), Dhaka, Bangladesh.
>
> This repository contains the modules, designed, built, and own: **Field Services** and ** (Approval Matrix)**.

---

## My Role

I was part of a 10-person development team working on the full GCTL ERP system during my Internship and growing as Junior Software Developer at GCTL Infosys. My individual contribution covered two major modules: the Field Services system (job creation, technician dispatch, calendar, maps, activity tracking, Master Setup) and the Employee Advance Approval Matrix which is Role based Approval System (multi-level approval routing with dynamic designation resolution).

---

## Table of Contents

- [Modules I Built](#modules-i-built)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Field Services Module](#field-services-module)
- [Employee Advance and Approval Matrix](#employee-advance-and-approval-matrix)
- [Database Design](#database-design)
- [Key Technical Decisions](#key-technical-decisions)
- [Getting Started](#getting-started)
- [Author](#author)

---

## Modules I Built

### 1. Field Services (FS Schema)
A complete field job management system for dispatching technicians to client sites.

### 2. Employee Advance with Approval Matrix
A configurable multi-level approval workflow engine for employee advance requests tied to field jobs.

---

## Architecture

The solution follows GCTL Infosys's established layered architecture across 4 projects:

```
GCTL_App.sln
│
├── Libraries/
│   ├── GCTL.Core          ← Domain: Models, Entities, ViewModels, Interfaces
│   ├── GCTL.Data          ← Infrastructure: EF Core DbContext, SQL Server
│   └── GCTL.Service       ← Business Logic: Services, Pagination, Approval Engine
│
└── UIs/
    └── GCTL_App           ← Presentation: MVC Controllers, Razor Views, APIs
```

My modules live across all four layers with strict separation. Controllers call services, services use repositories, repositories access the database. Zero business logic in controllers.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | ASP.NET Core 8 MVC + Web API |
| Language | C# (.NET 8) |
| ORM | Entity Framework Core 8 with LINQ |
| Raw SQL | Dapper 2.1 (for performance-critical reads) |
| Bulk Operations | EFCore.BulkExtensions |
| Database | Microsoft SQL Server (FS schema) |
| Authentication | ASP.NET Core Identity + JWT + Cookie Auth |
| Pagination | Custom generic PaginationService |
| Real-time | SignalR (notifications) |
| File Uploads | ImageSharp + SkiaSharp |
| Frontend | Razor Views, JavaScript, HTML5, CoreUI 5.4 |

---

## Field Services Module

### What It Does

The Field Services module manages the full lifecycle of field jobs — from job creation and technician assignment to live activity tracking and calendar visualization.

### Controllers

| Controller | Responsibility |
|---|---|
| `CreateJobsController` | Create, edit, and search field jobs with file attachment support |
| `JobListsController` | Paginated job listing and calendar data endpoint |
| `JobDetailsController` | Fetch job detail by ID, save activity steps, save team activities |
| `FieldCalenderController` | Calendar view for scheduled jobs |
| `MapsController` | Map view for job location visualization |
| `EmployeeClaimController` | Employee claim management |

### Service Layer — ICreateJobService

The `CreateJobService` implements `ICreateJobService` and contains all business logic for field jobs. Key operations:

**Job CRUD**
- `AddAsync` — creates a new job with team members and file attachment
- `EditAsync` — updates job details with tracking
- `SoftDeleteAsync` — soft deletes to preserve audit trail

**Dynamic Dropdowns (Select2 / Modern Dropdown Pattern)**
- `GetPagedEmployeesAsync` — all customers with pagination and search
- `GetCompanyEmployeesAsync` — company-type customers only
- `GetIndividualEmployeesAsync` — individual-type customers only
- `GetTechnicianListAsync` — employees filtered by organization for team assignment
- `GetDivisionsAsync`, `GetStatusesAsync`, `GetJobTypesAsync` — lookup dropdowns
- `GetJobAsync` — jobs cascaded by selected customer (nested dropdown)

**Calendar and Scheduling**
- `GetCalenderData` — returns jobs in FullCalendar-compatible JSON format filtered by date range and organization

**Activity Tracking**
- `SaveActivityAsync` — handles step-based activity workflow (Step 2 = start, Step 4 = end) with time validation against job window
- `SaveJobTeamActivityAsync` — manages team-level start/pause/resume activity cycle using `JobTeamActivities` table with database transaction

### File Upload Pattern

```csharp
// Timestamp + random suffix prevents naming collisions
var timestamp = DateTime.UtcNow.ToString("yyyyMMddHHmmssfff");
var random = new Random().Next(100, 999);
var uniqueFileName = $"{timestamp}_{random}{extension}";
```

Files stored under `wwwroot/media/leads/`.

---

## Employee Advance and Approval Matrix

### What It Does

Employees in the field can request a cash advance against a specific job. The system automatically routes the approval request to the correct approver based on configurable approval settings, with support for multi-level approval chains, designation-based routing, and self-approval exception handling.

### Controllers

| Controller | Responsibility |
|---|---|
| `EmployeeAdvancedController` | Full CRUD for advance requests, paginated list, cascading dropdowns |
| `AdvancedApprovalController` | Approval view for managers — shows all pending advances with role-based filtering |
| `ClaimApprovalController` | Claim approval view |

### Service Layer

**EmployeeAdvancedService** handles the complete advance lifecycle.

**AdvancedApprovalService** handles the manager approval view with dynamic sorting and multi-join EF Core queries:

```csharp
// Deep navigation in one query
.Include(e => e.Job).ThenInclude(e => e.Customer)
.Include(e => e.Job).ThenInclude(e => e.JobType)
.Include(e => e.GroupEmployee).ThenInclude(e => e.Employee)
.Include(e => e.ApprovalStatus)
.Include(e => e.RequestedByUser)
```

### Approval Matrix Engine (Core Logic I Built)

This was the most complex piece. The approval engine resolves who approves each request dynamically at submission time.

**How it works:**

1. Load the employee's office info (organization, branch, immediate supervisor, senior supervisor, head of department)
2. Fetch the matching `ApprovalSettings` record for their organization and branch, filtered by approval type ("Transport Advance Approval")
3. Resolve each approval level — levels can be a fixed employee ID or a **designation code** (1 = Immediate Supervisor, 2 = Senior Supervisor, 3 = Head of Department)
4. Detect if the applicant is their own approver at any level (self-approval scenario)
5. Apply self-approval rules — if blocked, route to `SelfExceptionApprovalID`; if allowed, skip to the next level
6. Assign the resolved `approvedByUserID` to the advance record at status "Pending" (ID 11)

```csharp
// Designation resolution — maps a code to the actual employee ID
private async Task<int?> ResolveApprovalAsync(int? approvalId, bool isDesignation, dynamic offf)
{
    if (isDesignation)
    {
        var code = await approvaldesignation.AllActive()
            .Where(x => x.ApprovalDesignationID == approvalId)
            .Select(x => x.Code)
            .FirstOrDefaultAsync();

        return code switch
        {
            1 => offf.ImmediateSupervisorId,
            2 => offf.SeniorSupervisorId,
            3 => offf.HeadOfDepartmentId,
            _ => null
        };
    }
    return approvalId;
}
```

**Multi-step transaction pattern used for data safety:**

```csharp
await _genericRepository.BeginTransactionAsync();
// ... save advance record
// ... save EmployeeAdvanceFor (multiple job types)
// ... save GroupEmployee (multiple team members)
await _genericRepository.CommitTransactionAsync();
// RollbackTransactionAsync on any exception
```

---

## Database Design

My modules use the `FS` (Field Services) SQL Server schema. Key tables:

| Table | Description |
|---|---|
| `FS.Jobs` | Core job records — title, customer, type, status, location (lat/lng), timestamps |
| `FS.JobTeams` | Technicians assigned to a job (many-to-many via employee) |
| `FS.JobTeamActivities` | Start/end activity records per team per job |
| `FS.JobWays` | Daily going/finish tracking per team member |
| `FS.JobTypes` | Configurable job type lookup |
| `FS.Divisions` | Geographic or operational division grouping |
| `FS.EmployeeAdvances` | Advance request records linked to jobs |
| `FS.EmployeeAdvanceFor` | Job types covered by the advance (one advance, many types) |
| `FS.GroupEmployee` | Employees included in a group advance request |

All tables implement soft delete (`DeletedAt`, `DeletedBy`) and full audit trail (`CreatedAt`, `CreatedBy`, `UpdatedAt`, `UpdatedBy`, `LIP`, `LMAC`).

---

## Key Technical Decisions

**Generic Repository Pattern**
All data access goes through `IGenericRepository<T>`, keeping service code clean and testable without writing raw EF Core in every service.

**Pagination Service**
A shared generic `PaginationService<TEntity, TViewModel>` handles all paginated lists across the system. I used it for both the job list and advance list with custom sort and search predicates.

**AsNoTracking for Read Queries**
All read-only queries use `.AsNoTracking()` to reduce EF Core memory overhead on large ERP datasets.

**Database Transactions for Multi-Table Saves**
Any operation that touches more than one table (advance + advance-for + group-employee) is wrapped in a database transaction to prevent partial saves.

**Dynamic Approval Resolution at Submit Time**
The approval chain is resolved when the request is submitted, not when it is approved. This ensures the correct person is notified immediately and the record is not left in an ambiguous state.

---

## Getting Started

### Prerequisites

- .NET 8 SDK
- SQL Server (Express or Developer edition)
- Visual Studio 2022

### Setup

**1. Clone**
```bash
git clone https://github.com/Tahajjod017/GCTL_APP_ERP-Project.git
cd GCTL_APP_ERP-Project
```

**2. Configure database connection**

Edit `GCTL_App/appsettings.json`:
```json
"ConnectionStrings": {
  "connection": "Server=YOUR_SERVER; Database=HRM_DB_GCTL; Trusted_Connection=True; TrustServerCertificate=True;"
}
```

**3. Apply migrations**
```bash
dotnet ef database update --project GCTL.Data --startup-project GCTL_App
```

**4. Run**
```bash
cd GCTL_App
dotnet run
```

Default login route: `/Account/Login`

---

## Author

**Tahajjod Bhuiya**
Full-Stack ASP.NET Core Engineer — AIUB, CSE Graduate

- GitHub: [@Tahajjod017](https://github.com/Tahajjod017)
- LinkedIn: [tahajjod-bhuiya-62](https://linkedin.com/in/tahajjod-bhuiya-62)
- Email: tahajjod.bhuiya98@gmail.com

---

*Field Services and Employee Advance modules developed during internship at GCTL Infosys (Germany Computer and Telecommunication Limited), Dhaka, Bangladesh. The full ERP system was built by a 10-person team. This repository contains only my personal contributions.*
