# بنية المشروع المقترحة

- `scripts/main.gd`: تجميع المشهد والعالم وواجهة اللعب المحلية.
- `scripts/player.gd`: تحكم اللاعب.
- `scripts/vehicle.gd`: نموذج قيادة أولي.
- `scripts/systems/game_core.gd`: ملف حالة محلية وحفظ تجريبي.
- `scripts/systems/permissions.gd`: قواعد صلاحيات تأسيسية.
- `scripts/systems/inventory_system.gd`: عناصر ومكدسات.
- `scripts/systems/property_system.gd`: شراء العقار ومفاتيح الدخول.
- `scripts/systems/jobs_system.gd`: مكافآت الوظائف ومحددات أولية.
- `scripts/systems/dispatch_system.gd`: دورة البلاغ والاستلام والإغلاق.
- `scripts/systems/auction_rules.gd`: التحقق من شروط المزاد.
- `scripts/systems/security_checks.gd`: فحوصات مدخلات أولية.
- `data/world_catalog.json`: بيانات المواقع والمركبات والوظائف والفصائل.
- `assets/textures`: خامات بصرية أصلية للمشروع.

في النسخة الإنتاجية يجب فصل الخادم عن العميل، والتحقق من كل المال والملكية والمزايدات والرتب من الخادم، واستخدام قاعدة بيانات ومعاملات ذرية وسجل تدقيق غير قابل للتلاعب من العميل.
