# 07 — معمارية النظام

النمط Modular Monolith محلي وليس Microservices.

الطبقات:
- Presentation: Views وViewModels وResources.
- Application: Use Cases وDTOs وValidation وAuthorization.
- Domain: Entities وEnums وBusiness Rules.
- Infrastructure: SQLite وRepositories وFile Storage وBackup وPDF/Excel.
- Tests: Unit وIntegration وUI عند الملاءمة.

الاعتماديات: Presentation → Application → Domain. تنفذ Infrastructure الواجهات المعرفة في الطبقات الداخلية. Domain لا يعتمد على WPF أو SQLite.

هيكل الحل:
```text
AssetCustody.sln
src/
  AssetCustody.App/
  AssetCustody.Domain/
  AssetCustody.Application/
  AssetCustody.Infrastructure/
tests/
  AssetCustody.UnitTests/
  AssetCustody.IntegrationTests/
  AssetCustody.UiTests/
```

لا SQL في ViewModels ولا منطق أعمال في code-behind. تحقق من توافق الحزم وتراخيصها وعدم اتصالها بالشبكة وقت التشغيل.
