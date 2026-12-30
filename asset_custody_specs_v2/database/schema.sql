PRAGMA foreign_keys = ON;

CREATE TABLE Branches (
 Id INTEGER PRIMARY KEY,
 Code TEXT UNIQUE,
 Name TEXT NOT NULL,
 Description TEXT,
 IsActive INTEGER NOT NULL DEFAULT 1 CHECK(IsActive IN (0,1)),
 CreatedAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE Departments (
 Id INTEGER PRIMARY KEY,
 BranchId INTEGER NOT NULL REFERENCES Branches(Id),
 Code TEXT,
 Name TEXT NOT NULL,
 IsActive INTEGER NOT NULL DEFAULT 1 CHECK(IsActive IN (0,1)),
 UNIQUE(BranchId, Code)
);
CREATE TABLE Offices (
 Id INTEGER PRIMARY KEY,
 BranchId INTEGER NOT NULL REFERENCES Branches(Id),
 DepartmentId INTEGER REFERENCES Departments(Id),
 Code TEXT,
 Name TEXT NOT NULL,
 IsActive INTEGER NOT NULL DEFAULT 1 CHECK(IsActive IN (0,1)),
 UNIQUE(BranchId, Code)
);
CREATE TABLE Employees (
 Id INTEGER PRIMARY KEY,
 EmployeeNumber TEXT UNIQUE,
 FullName TEXT NOT NULL,
 JobTitle TEXT,
 BranchId INTEGER REFERENCES Branches(Id),
 DepartmentId INTEGER REFERENCES Departments(Id),
 OfficeId INTEGER REFERENCES Offices(Id),
 ContactInfo TEXT,
 EmploymentStatus TEXT NOT NULL DEFAULT 'Active'
  CHECK(EmploymentStatus IN ('Active','Suspended','Terminated')),
 Notes TEXT
);
CREATE TABLE Roles (
 Id INTEGER PRIMARY KEY,
 Name TEXT NOT NULL UNIQUE,
 Description TEXT,
 IsSystemRole INTEGER NOT NULL DEFAULT 0 CHECK(IsSystemRole IN (0,1))
);
CREATE TABLE Users (
 Id INTEGER PRIMARY KEY,
 Username TEXT NOT NULL UNIQUE COLLATE NOCASE,
 PasswordHash TEXT NOT NULL,
 DisplayName TEXT NOT NULL,
 RoleId INTEGER NOT NULL REFERENCES Roles(Id),
 IsActive INTEGER NOT NULL DEFAULT 1 CHECK(IsActive IN (0,1)),
 MustChangePassword INTEGER NOT NULL DEFAULT 0 CHECK(MustChangePassword IN (0,1)),
 LastLoginAt TEXT
);
CREATE TABLE Permissions (
 Id INTEGER PRIMARY KEY,
 Code TEXT NOT NULL UNIQUE,
 Name TEXT NOT NULL,
 Description TEXT
);
CREATE TABLE RolePermissions (
 RoleId INTEGER NOT NULL REFERENCES Roles(Id),
 PermissionId INTEGER NOT NULL REFERENCES Permissions(Id),
 PRIMARY KEY(RoleId, PermissionId)
);
CREATE TABLE Categories (
 Id INTEGER PRIMARY KEY,
 Name TEXT NOT NULL UNIQUE,
 ParentCategoryId INTEGER REFERENCES Categories(Id),
 IsActive INTEGER NOT NULL DEFAULT 1 CHECK(IsActive IN (0,1))
);
CREATE TABLE Assets (
 Id INTEGER PRIMARY KEY,
 AssetCode TEXT NOT NULL UNIQUE,
 Name TEXT NOT NULL,
 CategoryId INTEGER NOT NULL REFERENCES Categories(Id),
 Subcategory TEXT,
 Manufacturer TEXT,
 Model TEXT,
 SerialNumber TEXT,
 Description TEXT,
 RegistrationDate TEXT NOT NULL,
 InServiceDate TEXT,
 CurrentBranchId INTEGER REFERENCES Branches(Id),
 CurrentDepartmentId INTEGER REFERENCES Departments(Id),
 CurrentOfficeId INTEGER REFERENCES Offices(Id),
 CurrentStatus TEXT NOT NULL DEFAULT 'Working'
  CHECK(CurrentStatus IN ('New','Working','NeedsMaintenance','UnderMaintenance','OutOfOrder','Damaged','Missing','Disposed')),
 CustodyType TEXT NOT NULL DEFAULT 'Unassigned'
  CHECK(CustodyType IN ('Employee','Office','Shared','Unassigned')),
 Notes TEXT,
 IsActive INTEGER NOT NULL DEFAULT 1 CHECK(IsActive IN (0,1)),
 CreatedAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CreatedBy INTEGER REFERENCES Users(Id),
 UpdatedAt TEXT,
 UpdatedBy INTEGER REFERENCES Users(Id)
);
CREATE TABLE CustodyRecords (
 Id INTEGER PRIMARY KEY,
 CustodyNumber TEXT NOT NULL UNIQUE,
 AssetId INTEGER NOT NULL REFERENCES Assets(Id),
 CustodyType TEXT NOT NULL CHECK(CustodyType IN ('Employee','Office','Shared')),
 EmployeeId INTEGER REFERENCES Employees(Id),
 OfficeId INTEGER REFERENCES Offices(Id),
 StartDate TEXT NOT NULL,
 EndDate TEXT,
 ConditionAtHandover TEXT,
 ConditionAtReturn TEXT,
 Notes TEXT,
 CreatedBy INTEGER REFERENCES Users(Id),
 CreatedAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CHECK((CustodyType='Employee' AND EmployeeId IS NOT NULL) OR
       (CustodyType='Office' AND OfficeId IS NOT NULL) OR
       (CustodyType='Shared' AND EmployeeId IS NOT NULL AND OfficeId IS NOT NULL)),
 CHECK(EndDate IS NULL OR EndDate >= StartDate)
);
CREATE UNIQUE INDEX UX_Custody_OneOpenPerAsset
 ON CustodyRecords(AssetId) WHERE EndDate IS NULL;
CREATE TABLE AssetMovements (
 Id INTEGER PRIMARY KEY,
 MovementNumber TEXT NOT NULL UNIQUE,
 AssetId INTEGER NOT NULL REFERENCES Assets(Id),
 MovementType TEXT NOT NULL,
 FromBranchId INTEGER REFERENCES Branches(Id),
 FromOfficeId INTEGER REFERENCES Offices(Id),
 ToBranchId INTEGER REFERENCES Branches(Id),
 ToOfficeId INTEGER REFERENCES Offices(Id),
 PreviousEmployeeId INTEGER REFERENCES Employees(Id),
 NewEmployeeId INTEGER REFERENCES Employees(Id),
 MovementDate TEXT NOT NULL,
 Reason TEXT,
 Notes TEXT,
 PerformedBy INTEGER REFERENCES Users(Id)
);
CREATE TABLE InventoryItems (
 Id INTEGER PRIMARY KEY,
 ItemCode TEXT NOT NULL UNIQUE,
 Name TEXT NOT NULL,
 Category TEXT,
 Unit TEXT NOT NULL,
 ReorderLevel REAL NOT NULL DEFAULT 0 CHECK(ReorderLevel >= 0),
 IsActive INTEGER NOT NULL DEFAULT 1 CHECK(IsActive IN (0,1)),
 Notes TEXT
);
CREATE TABLE InventoryBalances (
 Id INTEGER PRIMARY KEY,
 InventoryItemId INTEGER NOT NULL REFERENCES InventoryItems(Id),
 BranchId INTEGER NOT NULL REFERENCES Branches(Id),
 OfficeId INTEGER REFERENCES Offices(Id),
 Quantity REAL NOT NULL DEFAULT 0 CHECK(Quantity >= 0),
 UNIQUE(InventoryItemId, BranchId, OfficeId)
);
CREATE TABLE InventoryTransactions (
 Id INTEGER PRIMARY KEY,
 TransactionNumber TEXT NOT NULL UNIQUE,
 InventoryItemId INTEGER NOT NULL REFERENCES InventoryItems(Id),
 TransactionType TEXT NOT NULL CHECK(TransactionType IN ('Opening','Receipt','Issue','Transfer','Adjustment')),
 Quantity REAL NOT NULL CHECK(Quantity > 0),
 Unit TEXT NOT NULL,
 FromBranchId INTEGER REFERENCES Branches(Id),
 FromOfficeId INTEGER REFERENCES Offices(Id),
 ToBranchId INTEGER REFERENCES Branches(Id),
 ToOfficeId INTEGER REFERENCES Offices(Id),
 TransactionDate TEXT NOT NULL,
 RecipientEmployeeId INTEGER REFERENCES Employees(Id),
 Notes TEXT,
 PerformedBy INTEGER REFERENCES Users(Id)
);
CREATE TABLE MaintenanceRecords (
 Id INTEGER PRIMARY KEY,
 MaintenanceNumber TEXT NOT NULL UNIQUE,
 AssetId INTEGER NOT NULL REFERENCES Assets(Id),
 ProblemDescription TEXT NOT NULL,
 ReportedAt TEXT NOT NULL,
 ReportedByEmployeeId INTEGER REFERENCES Employees(Id),
 Status TEXT NOT NULL DEFAULT 'New'
  CHECK(Status IN ('New','InProgress','Waiting','Completed','Unrepairable')),
 ActionTaken TEXT,
 ClosedAt TEXT,
 Notes TEXT,
 CreatedBy INTEGER REFERENCES Users(Id)
);
CREATE TABLE InventorySessions (
 Id INTEGER PRIMARY KEY,
 SessionNumber TEXT NOT NULL UNIQUE,
 ScopeType TEXT NOT NULL CHECK(ScopeType IN ('Company','Branch','Department','Office','Category')),
 BranchId INTEGER REFERENCES Branches(Id),
 DepartmentId INTEGER REFERENCES Departments(Id),
 OfficeId INTEGER REFERENCES Offices(Id),
 CategoryId INTEGER REFERENCES Categories(Id),
 StartedAt TEXT NOT NULL,
 CompletedAt TEXT,
 Status TEXT NOT NULL DEFAULT 'Draft'
  CHECK(Status IN ('Draft','InProgress','Completed','Closed')),
 ConductedBy INTEGER REFERENCES Users(Id),
 Notes TEXT
);
CREATE TABLE InventoryDetails (
 Id INTEGER PRIMARY KEY,
 SessionId INTEGER NOT NULL REFERENCES InventorySessions(Id),
 AssetId INTEGER REFERENCES Assets(Id),
 ObservedName TEXT,
 Result TEXT NOT NULL CHECK(Result IN ('FoundCorrect','FoundDifferentLocation','NotFound','Damaged','Unregistered')),
 ObservedBranchId INTEGER REFERENCES Branches(Id),
 ObservedOfficeId INTEGER REFERENCES Offices(Id),
 Notes TEXT
);
CREATE TABLE Attachments (
 Id INTEGER PRIMARY KEY,
 OwnerEntityType TEXT NOT NULL,
 OwnerEntityId INTEGER NOT NULL,
 AttachmentType TEXT NOT NULL CHECK(AttachmentType IN ('AssetImage','CustodyDocument','MaintenanceDocument','InventoryDocument','Other')),
 OriginalFileName TEXT NOT NULL,
 RelativePath TEXT NOT NULL,
 MimeType TEXT,
 FileSize INTEGER NOT NULL DEFAULT 0 CHECK(FileSize >= 0),
 FileHash TEXT,
 AddedAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 AddedBy INTEGER REFERENCES Users(Id),
 Notes TEXT
);
CREATE TABLE AuditLogs (
 Id INTEGER PRIMARY KEY,
 UserId INTEGER REFERENCES Users(Id),
 Action TEXT NOT NULL,
 EntityType TEXT NOT NULL,
 EntityId TEXT,
 OccurredAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 Summary TEXT,
 BeforeJson TEXT,
 AfterJson TEXT
);
CREATE TABLE Settings (
 Key TEXT PRIMARY KEY,
 Value TEXT,
 UpdatedAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 UpdatedBy INTEGER REFERENCES Users(Id)
);

CREATE INDEX IX_Assets_Name ON Assets(Name);
CREATE INDEX IX_Assets_SerialNumber ON Assets(SerialNumber);
CREATE INDEX IX_Assets_Location ON Assets(CurrentBranchId, CurrentDepartmentId, CurrentOfficeId);
CREATE INDEX IX_Employees_Name ON Employees(FullName);
CREATE INDEX IX_Custody_Employee_EndDate ON CustodyRecords(EmployeeId, EndDate);
CREATE INDEX IX_Movements_Asset_Date ON AssetMovements(AssetId, MovementDate);
CREATE INDEX IX_Maintenance_Asset_Status ON MaintenanceRecords(AssetId, Status);
CREATE INDEX IX_AuditLogs_Date ON AuditLogs(OccurredAt);
