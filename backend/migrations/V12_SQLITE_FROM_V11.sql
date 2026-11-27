-- نفّذ هذا الملف مرة واحدة فقط على قاعدة SQLite موجودة من V11 قبل تشغيل V12.
-- لا تشغله على قاعدة جديدة؛ create_all ينشئ الأعمدة والجداول الجديدة تلقائياً.
ALTER TABLE owned_vehicles ADD COLUMN fuel FLOAT NOT NULL DEFAULT 100.0;
ALTER TABLE owned_vehicles ADD COLUMN odometer FLOAT NOT NULL DEFAULT 0.0;
ALTER TABLE business_ownership ADD COLUMN last_collect INTEGER NOT NULL DEFAULT 0;
