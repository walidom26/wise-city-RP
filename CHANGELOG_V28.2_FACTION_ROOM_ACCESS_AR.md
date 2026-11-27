# WISE CITY RP V28.2 — تحقق دخول غرف الفصائل

## التغييرات الفعلية
- إضافة كتالوج منشآت الفصائل `/v27/factions/facilities` مع أسماء المواقع والغرف والطوابق.
- إضافة تحقق خادمي `/v27/factions/rooms/access`؛ لا يعتمد على قرار العميل.
- الغرف العامة تسمح بالوصول العام.
- الغرف المحمية تتطلب عضوية الفصيل الصحيح ودواماً نشطاً والرتبة الدنيا المطلوبة.
- الغرف المقيدة بوحدة تتطلب أن يكون العضو ضمن الوحدة المطلوبة أو الوحدة العامة.
- إضافة دالة عميل Godot `check_v27_faction_room_access` لطلب القرار من الخادم.

## الاختبارات
- `PYTHONPATH=backend python backend/tests/test_faction_room_access_v282.py`
- `python tests/test_faction_room_access_v282.py`
- `python -m compileall -q backend/app`

هذه الدفعة تضيف التحقق الخادمي وجسر API. لم يتم بعد ربط كل باب وممر ثلاثي الأبعاد بهذا التحقق، ولم يتوفر Godot لاختبار المشاهد أو Android.
