# مراجعة أولية لمخطط SQLite الأصلي

هذه ملاحظات وليست تغييرات مطبقة:
1. يجب التحقق من اتساق BranchId/DepartmentId/OfficeId في Assets وEmployees وOffices.
2. UNIQUE(InventoryItemId, BranchId, OfficeId) لا يمنع بالضرورة تكرار صفوف OfficeId=NULL في SQLite؛ راجع partial unique indexes.
3. REAL يسمح بكسور؛ احسم وحدات المخزون.
4. تحقق من الحقول المطلوبة لكل نوع حركة مخزون.
5. MovementType في AssetMovements يحتاج قائمة قيم مقيدة.
6. Attachments يستخدم OwnerEntityType/OwnerEntityId دون FK مباشر؛ تحقق من المرجع تطبيقيًا.
7. نظف BeforeJson/AfterJson من الأسرار وحدد سياسة احتفاظ.
8. اعتمد آلية ترقيم ذرية لا تعيد الاستخدام.
9. حدد ON DELETE صراحة وامنع حذف التاريخ.
10. استخدم migrations مرقمة؛ لا تعتمد schema.sql وحده للتحديثات.
