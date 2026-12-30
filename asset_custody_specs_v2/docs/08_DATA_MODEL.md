# 08 — نموذج البيانات

الكيانات: Branches, Departments, Offices, Employees, Users, Roles, Permissions, RolePermissions, Categories, Assets, CustodyRecords, AssetMovements, InventoryItems, InventoryBalances, InventoryTransactions, MaintenanceRecords, InventorySessions, InventoryDetails, Attachments, AuditLogs, Settings.

العلاقات: الفرع يحتوي إدارات ومكاتب وموظفين وأصولًا؛ الإدارة تتبع فرعًا؛ المكتب يتبع فرعًا وإدارة؛ الأصل يرتبط بتصنيف وموقع وعهد وحركات وصيانة وجرد ومرفقات؛ الموظف قد يستلم عدة أصول؛ عهدة حالية مفتوحة واحدة كحد أقصى للأصل.

الترقيم: AST-000001، CUS-000001، MOV-000001، MNT-000001، INV-000001، ITM-000001. التوليد ذري ولا يعاد استخدام الرقم.

SQLite محلية، تواريخ ISO 8601، Foreign Keys، CHECK/UNIQUE والفهارس. لا تخزن الصور كـ BLOB. راجع `project-management/schema-review.md` قبل اعتماد المخطط.
