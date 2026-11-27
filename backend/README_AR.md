

## V29 — دليل الخوادم والتوسع المستقبلي

أضيف المسار المحمي `GET /multiplayer/servers` لإرجاع دليل الخوادم الذي يقرأه العميل. الإعداد الافتراضي يبقي الخادم الحالي باسم `main` وسعة معلنة 800، بينما يمكن تعريف عدة خوادم عبر المتغير `GAME_SERVERS_JSON` بصيغة قائمة JSON، مثل:

```json
[
  {"server_id":"main","name":"WISE CITY الرئيسي","region":"eu","world":"wise-city","protocol":21,"capacity":800,"status":"online"},
  {"server_id":"city-2","name":"WISE CITY 2","region":"eu","world":"wise-city","protocol":21,"capacity":800,"status":"configured","ws_url":"wss://city-2.example/ws"}
]
```

يدعم العميل جلب القائمة عبر `ApiClient.fetch_multiplayer_servers()` واختيار الهدف عبر `ApiClient.select_multiplayer_server(server_id, ws_url)`. إذا لم يوجد `ws_url` يستخدم عنوان API الحالي ويصل إلى `/ws/world/{room}`، لذلك تبقى إعدادات `main` القديمة متوافقة.

هذه الدفعة لا تنفذ بعد موازنة الحمل أو Pub/Sub بين عمليات متعددة. قيمة `capacity` حد تشغيلي معلن وليست ضمان أداء، وقيمة `online` للخوادم الأخرى لا تظهر حتى تتم إضافة خدمة حضور مشتركة. قبل تشغيل عدة نسخ من Backend يجب تنفيذ Redis Pub/Sub أو تقسيم Shards واختبار WSS مستمر على PostgreSQL.
