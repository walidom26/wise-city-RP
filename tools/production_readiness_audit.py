#!/usr/bin/env python3
"""Honest inventory gate for WISE CITY RP production assets and release blockers."""
from pathlib import Path
import json
ROOT = Path(__file__).resolve().parents[1]
CATEGORIES = {
    "characters": "assets/models/characters",
    "clothing": "assets/models/clothing",
    "vehicles": "assets/models/vehicles",
    "buildings": "assets/models/buildings",
    "props": "assets/models/props",
    "interiors": "assets/models/interiors",
    "animations": "assets/animations",
    "audio": "assets/audio",
}

def count_models(path: Path):
    if not path.exists():
        return 0, []
    files = sorted(p for p in path.rglob('*') if p.is_file() and p.suffix.lower() in {'.glb', '.gltf', '.fbx'})
    return len(files), [str(p.relative_to(ROOT)) for p in files]

def main():
    manifest_path = ROOT / 'assets/asset_manifest.json'
    manifest = json.loads(manifest_path.read_text(encoding='utf-8')) if manifest_path.exists() else {}
    inventory = {}
    for category, rel in CATEGORIES.items():
        n, paths = count_models(ROOT / rel)
        inventory[category] = {"model_count": n, "directory_exists": (ROOT / rel).exists(), "files": paths}
    vehicles = inventory['vehicles']['model_count']
    buildings = inventory['buildings']['model_count']
    characters = inventory['characters']['model_count']
    clothing = inventory['clothing']['model_count']
    blockers = []
    for key, label in [
        ('characters', 'لا توجد نماذج بشرية خارجية قابلة للاستخدام؛ الشخصية الحالية إجرائية مؤقتة.'),
        ('clothing', 'لا توجد نماذج ملابس/معدات مستقلة مرتبطة بهيكل الشخصية.'),
        ('buildings', 'مجموعة المباني الخارجية محدودة جداً؛ الموجود طقم واجهات واحد وليس مدينة متكاملة.'),
        ('interiors', 'لا توجد مكتبة GLB مستقلة للديكورات الداخلية.'),
        ('audio', 'لا توجد مكتبة أصوات إنتاجية مرخصة ضمن مجلد الأصول.'),
    ]:
        if inventory[key]['model_count'] == 0:
            blockers.append(label)
    if vehicles:
        blockers.append('المركبات الـ25 موجودة كملفات GLB أصلية، لكنها نماذج مولدة منخفضة التفاصيل وليست سيارات واقعية بمستوى OneState.')
    blockers += [
        'لا يوجد تكامل WebRTC SFU/TURN؛ حالة الصوت موضحة في المشروع على أنها signaling_only.',
        'لا يوجد إثبات تصدير APK أو اختبار لمس/أداء على جهاز Android فعلي.',
        'لا يوجد تحقق بصري حالي داخل Godot لهذه النسخة في بيئة الفحص.',
        'اختبارات Backend الكاملة لم تنتهِ ضمن مهلة الفحص؛ لا يجوز إعلان اجتياز المجموعة كلها.',
    ]
    report = {
        "project": "WISE CITY RP",
        "base_version": "V27.4",
        "audit_type": "static_asset_inventory_and_release_blockers",
        "manifest_status_claim": manifest.get('current_status'),
        "inventory": inventory,
        "summary": {
            "vehicle_glb_count": vehicles,
            "building_glb_count": buildings,
            "character_glb_count": characters,
            "clothing_glb_count": clothing,
            "interior_glb_count": inventory['interiors']['model_count'],
            "audio_asset_count": len([p for p in (ROOT/'assets/audio').rglob('*') if p.is_file()]) if (ROOT/'assets/audio').exists() else 0,
        },
        "production_blockers": blockers,
        "verified_tests": {
            "project_integrity": "PASS (static checks; not Godot runtime)",
            "material_quality_v274": "PASS (static checks only)",
            "vehicle_assets": "PASS 9/9 (structural asset checks)",
            "v20_regression": "PASS (static integration checks)",
            "backend_smoke": "PASS (local API smoke test)",
            "full_backend_test_suite": "NOT VERIFIED; aggregate run exceeded execution time limit",
            "godot_import_and_render": "NOT RUN; Godot executable unavailable",
            "android_apk_and_device": "NOT RUN",
        },
        "release_decision": "NOT_PRODUCTION_READY",
    }
    out = ROOT / 'docs/PRODUCTION_READINESS_AUDIT_V27.5_AR.json'
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    md = [
        '# تدقيق الجاهزية الإنتاجية — V27.5', '',
        '> هذا تدقيق جرد ثابت للملفات والاختبارات المتاحة، وليس اختباراً بصرياً داخل Godot.', '',
        '## الجرد الفعلي', '',
        '| الفئة | ملفات النماذج | الحالة |', '|---|---:|---|',
    ]
    labels = {'characters':'الشخصيات','clothing':'الملابس','vehicles':'المركبات','buildings':'المباني','props':'العناصر','interiors':'الديكورات الداخلية','animations':'الأنيميشن','audio':'الصوت'}
    for k,v in inventory.items():
        md.append(f"| {labels[k]} | {v['model_count']} | {'موجود' if v['model_count'] else 'غير موجود'} |")
    md += ['', '## موانع الوصول إلى مستوى منافس', '']
    md += [f'- {b}' for b in blockers]
    md += ['', '## الاختبارات المنفذة', '', '| الفحص | النتيجة |', '|---|---|']
    for k,v in report['verified_tests'].items(): md.append(f'| {k} | {v} |')
    md += ['', '## الحكم', '', '**NOT_PRODUCTION_READY — غير جاهزة للإطلاق أو للمنافسة البصرية مع OneState.**', '',
           'الأولوية التنفيذية التالية: إدخال أصول بشرية/ملابس/مركبات/مبانٍ عالية التفاصيل بترخيص موثق، ثم ربطها واختبار الاستيراد والإضاءة وLOD والتصادم داخل Godot على Android. لا تُستبدل هذه الخطوة بمزيد من خامات PBR وحدها.', '']
    (ROOT/'docs/PRODUCTION_READINESS_AUDIT_V27.5_AR.md').write_text('\n'.join(md), encoding='utf-8')
    print(json.dumps(report['summary'], ensure_ascii=False))
    print('release_decision:', report['release_decision'])

if __name__ == '__main__': main()
