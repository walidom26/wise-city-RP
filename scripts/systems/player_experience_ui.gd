extends CanvasLayer
## Arabic RTL first-run/account/character flow and service-backed smartphone shell.
signal entered_world
signal status_changed(message: String)
signal control_settings_requested
signal appearance_ready(data: Dictionary)

var _root: Control
var _card: PanelContainer
var _body: VBoxContainer
var _status: Label
var _email: LineEdit
var _password: LineEdit
var _display_name: LineEdit
var _server: LineEdit
var _onboarding := false
var _is_entered := false
var _gender := "male"
var _skin := "medium"
var _hair := "short"
var _hair_color := "black"
var _outfit := {"top":"street_jacket","bottom":"denim","shoes":"sneakers","accessory":"none","hat":"none","body_type":"average","age_group":"adult"}
var _appearance_controls: Dictionary = {}
var _phone_page := "الرئيسية"
var _training_controls: Array[OptionButton] = []
var _active_training_course := ""

const INK := Color("#eaf2f4")
const MUTED := Color("#a6b7bb")
const TEAL := Color("#45d6bd")
const GOLD := Color("#e2b968")
const BASE := Color("#101a20")
const PANEL := Color("#1b2a31")

func _ready() -> void:
    layer = 20
    ApiClient.request_finished.connect(_on_request_finished)
    _build_shell()
    _show_auth()

func _build_shell() -> void:
    _root = Control.new()
    _root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _root.mouse_filter = Control.MOUSE_FILTER_STOP
    _root.layout_direction = Control.LAYOUT_DIRECTION_RTL
    add_child(_root)
    var dim := ColorRect.new()
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dim.color = Color(0.025, 0.055, 0.065, 0.78)
    _root.add_child(dim)
    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _root.add_child(center)
    _card = PanelContainer.new()
    _card.custom_minimum_size = Vector2(0, 0)
    _card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _card.size_flags_vertical = Control.SIZE_EXPAND_FILL
    _card.custom_maximum_size = Vector2(620, 900)
    center.add_child(_card)
    var style := StyleBoxFlat.new()
    style.bg_color = BASE
    style.border_color = Color(TEAL, 0.7)
    style.set_border_width_all(1)
    style.set_corner_radius_all(22)
    style.content_margin_left = 24
    style.content_margin_right = 24
    style.content_margin_top = 22
    style.content_margin_bottom = 22
    _card.add_theme_stylebox_override("panel", style)
    var scroll := ScrollContainer.new()
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    _card.add_child(scroll)
    _body = VBoxContainer.new()
    _body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _body.add_theme_constant_override("separation", 12)
    scroll.add_child(_body)

func _clear() -> void:
    for child in _body.get_children():
        child.queue_free()
    _status = null

func _title(text: String, subtitle: String = "") -> void:
    var brand := Label.new()
    brand.text = "W  /  WISE CITY"
    brand.add_theme_color_override("font_color", TEAL)
    brand.add_theme_font_size_override("font_size", 14)
    brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _body.add_child(brand)
    var heading := Label.new()
    heading.text = text
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    heading.add_theme_color_override("font_color", INK)
    heading.add_theme_font_size_override("font_size", 28)
    _body.add_child(heading)
    if not subtitle.is_empty():
        var sub := Label.new()
        sub.text = subtitle
        sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        sub.add_theme_color_override("font_color", MUTED)
        _body.add_child(sub)
    var rule := HSeparator.new()
    _body.add_child(rule)

func _field(placeholder: String, secret := false, initial := "") -> LineEdit:
    var field := LineEdit.new()
    field.placeholder_text = placeholder
    field.text = initial
    field.secret = secret
    field.alignment = HORIZONTAL_ALIGNMENT_RIGHT
    field.custom_minimum_size.y = 48
    field.add_theme_color_override("font_color", INK)
    field.add_theme_stylebox_override("normal", _field_style())
    field.add_theme_stylebox_override("focus", _field_style(true))
    _body.add_child(field)
    return field

func _field_style(active := false) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = PANEL
    s.border_color = TEAL if active else Color("#34464e")
    s.set_border_width_all(1)
    s.set_corner_radius_all(10)
    s.content_margin_left = 12
    s.content_margin_right = 12
    return s

func _button(label: String, callback: Callable, primary := false) -> Button:
    var b := Button.new()
    b.text = label
    b.custom_minimum_size.y = 48
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.add_theme_font_size_override("font_size", 16)
    b.add_theme_color_override("font_color", Color("#102027") if primary else INK)
    var normal := StyleBoxFlat.new()
    normal.bg_color = TEAL if primary else PANEL
    normal.border_color = Color(TEAL, 0.5) if not primary else TEAL
    normal.set_border_width_all(1)
    normal.set_corner_radius_all(10)
    b.add_theme_stylebox_override("normal", normal)
    var hover := normal.duplicate() as StyleBoxFlat
    hover.bg_color = Color("#70e6d0") if primary else Color("#263b44")
    b.add_theme_stylebox_override("hover", hover)
    b.pressed.connect(callback)
    _body.add_child(b)
    return b

func _message(text: String) -> void:
    if is_instance_valid(_status):
        _status.text = text
    status_changed.emit(text)

func _status_line() -> void:
    _status = Label.new()
    _status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    _status.add_theme_color_override("font_color", GOLD)
    _body.add_child(_status)

func _show_auth() -> void:
    _clear()
    _title("ابدأ رحلتك", "سجّل الدخول إلى حسابك، أو أنشئ حساباً جديداً واحفظ شخصيتك على الخادم.")
    _server = _field("عنوان API الآمن — https://…", false, ApiClient.api_base_url)
    var save_server := _button("حفظ عنوان الخادم", func():
        var ok := ApiClient.configure_server(_server.text)
        _message("تم حفظ العنوان الآمن." if ok else "أدخل عنواناً يبدأ بـ https:// (يسمح http محلياً للتطوير فقط).")
    )
    _email = _field("البريد الإلكتروني")
    _email.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
    _password = _field("كلمة المرور", true)
    _display_name = _field("اسم الشخصية — عند إنشاء الحساب")
    _button("تسجيل الدخول", func():
        if _validate_login():
            var err := ApiClient.login(_email.text.strip_edges(), _password.text)
            if err != OK: _message("تعذر بدء تسجيل الدخول: " + str(err))
    , true)
    _button("إنشاء حساب وشخصية", func():
        if not _validate_login(true): return
        _onboarding = true
        var err := ApiClient.register_account(_email.text.strip_edges(), _password.text, _display_name.text.strip_edges())
        if err != OK:
            _onboarding = false
            _message("تعذر إنشاء الحساب: " + str(err))
    )
    _button("نسيت كلمة المرور؟", func():
        _message("استعادة البريد غير مفعّلة: يتطلب الخادم إعداد مزوّد بريد موثوق لإرسال رابط آمن. لا نعرض نجاحاً زائفاً.")
    )
    _button("دخول محلي دون حساب", func():
        _onboarding = false
        _is_entered = true
        _root.visible = false
        entered_world.emit()
    )
    _status_line()
    var note := Label.new()
    note.text = "Google غير متاح حتى إعداد OAuth موثّق للخادم. لا تُدخل كلمة المرور إلا على API موثوق عبر HTTPS."
    note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    note.add_theme_color_override("font_color", MUTED)
    _body.add_child(note)

func _validate_login(needs_name := false) -> bool:
    var api_url := ApiClient.api_base_url.strip_edges().to_lower()
    var local_http := api_url.begins_with("http://127.0.0.1") or api_url.begins_with("http://localhost")
    if not api_url.begins_with("https://") and not local_http:
        _message("لأمان كلمة المرور، استخدم API عبر HTTPS. HTTP مسموح فقط إلى localhost للتطوير.")
        return false
    if not _email.text.contains("@") or _email.text.length() > 254:
        _message("أدخل بريداً إلكترونياً صالحاً.")
        return false
    if _password.text.length() < 10:
        _message("كلمة المرور يجب أن تكون 10 أحرف على الأقل.")
        return false
    if needs_name and (_display_name.text.strip_edges().length() < 3 or _display_name.text.strip_edges().length() > 24):
        _message("اسم الشخصية يجب أن يكون بين 3 و24 حرفاً.")
        return false
    return true

func _show_character() -> void:
    _clear()
    _title("إنشاء الشخصية", "شخصية واحدة لكل حساب. الاسم من بيانات التسجيل؛ اختر المظهر ثم احفظه على الخادم.")
    var gender_select := OptionButton.new()
    gender_select.add_item("ذكر")
    gender_select.set_item_metadata(0, "male")
    gender_select.add_item("أنثى")
    gender_select.set_item_metadata(1, "female")
    gender_select.custom_minimum_size.y = 48
    gender_select.item_selected.connect(func(i: int): _gender = str(gender_select.get_item_metadata(i)))
    _body.add_child(gender_select)
    var skin_select := _option("درجة البشرة", [["فاتح","light"],["متوسط","medium"],["داكن","dark"]], "medium")
    skin_select.item_selected.connect(func(i: int): _skin = str(skin_select.get_item_metadata(i)))
    var hair_select := _option("تسريحة الشعر", [["قصير","short"],["مموّج","wavy"],["طويل","long"],["أصلع","bald"]], "short")
    hair_select.item_selected.connect(func(i: int): _hair = str(hair_select.get_item_metadata(i)))
    var color_select := _option("لون الشعر", [["أسود","black"],["بني","brown"],["أشقر","blonde"],["أحمر","red"]], "black")
    color_select.item_selected.connect(func(i: int): _hair_color = str(color_select.get_item_metadata(i)))
    _appearance_controls["skin"] = skin_select
    _appearance_controls["hair"] = hair_select
    _appearance_controls["color"] = color_select
    _option_outfit("نوع الجسم", "body_type", [["نحيف","slim"],["متوسط","average"],["رياضي","athletic"],["منحنيات","curvy"],["ممتلئ","stocky"]])
    _option_outfit("الفئة العمرية", "age_group", [["شاب","young"],["بالغ","adult"],["ناضج","mature"],["كبير السن","senior"]])
    _option_outfit("الملابس العلوية", "top", [["سترة حضرية","street_jacket"],["قميص","shirt"],["هودي","hoodie"],["سترة بدون أكمام","vest"]])
    _option_outfit("البنطال", "bottom", [["جينز","denim"],["عملي","cargo"],["رسمي","formal"]])
    _option_outfit("الأحذية", "shoes", [["رياضية","sneakers"],["جلدية","leather"],["عملية","boots"]])
    _option_outfit("القبعة", "hat", [["بدون","none"],["قبعة","cap"],["صوفية","beanie"]])
    _option_outfit("الإكسسوار", "accessory", [["بدون","none"],["نظارات","glasses"],["ساعة","watch"]])
    _button("حفظ الشخصية والدخول إلى المدينة", func():
        var err := ApiClient.save_character_appearance(_gender, _skin, _hair, _hair_color, _outfit.duplicate(true))
        if err != OK: _message("تعذر حفظ المظهر: " + str(err))
    , true)
    _status_line()

func _option(title: String, options: Array, selected_value: String) -> OptionButton:
    var row := VBoxContainer.new()
    _body.add_child(row)
    var label := Label.new()
    label.text = title
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    label.add_theme_color_override("font_color", MUTED)
    row.add_child(label)
    var select := OptionButton.new()
    select.custom_minimum_size.y = 44
    var selected_index := 0
    for entry in options:
        select.add_item(str(entry[0]))
        select.set_item_metadata(select.item_count - 1, str(entry[1]))
        if str(entry[1]) == selected_value: selected_index = select.item_count - 1
    select.select(selected_index)
    row.add_child(select)
    return select

func _option_outfit(title: String, slot: String, choices: Array) -> void:
    var select := _option(title, choices, str(_outfit.get(slot, "none")))
    select.item_selected.connect(func(i: int): _outfit[slot] = str(select.get_item_metadata(i)))

func toggle_phone() -> void:
    if not _is_entered: return
    if _root.visible:
        _root.visible = false
        return
    _show_phone()
    _root.visible = true

func _show_phone() -> void:
    _clear()
    _title("WISE PHONE", "هاتف المدينة  •  " + _phone_page)
    var apps := [
        ["جهات الاتصال","contacts"],["الرسائل","messages"],["المكالمات","calls"],["الطوارئ 911","emergency"],["الخرائط","map"],
        ["البنك والتحويل","bank"],["الوظائف","jobs"],["الفصائل","factions"],["العقارات","properties"],
        ["المركبات","vehicles"],["الهوية والتراخيص","civic"],["سوق اللاعبين","market"],["المزادات","auctions"],["البلاغات","reports"],
        ["الإعدادات","settings"],["الإشعارات","notifications"]
    ]
    for app in apps:
        var label := str(app[0])
        var key := str(app[1])
        _button(label, func(): _open_phone_app(key))
    _status_line()
    _button("إغلاق الهاتف", func(): _root.visible = false)

func _open_phone_app(app: String) -> void:
    _clear()
    var names := {"contacts":"جهات الاتصال","messages":"الرسائل","calls":"المكالمات","emergency":"الطوارئ 911","map":"الخرائط","bank":"البنك","jobs":"الوظائف","factions":"الفصائل","properties":"العقارات","vehicles":"المركبات","civic":"الهوية والتراخيص","market":"سوق اللاعبين","auctions":"المزادات","reports":"البلاغات","settings":"الإعدادات","notifications":"الإشعارات"}
    _phone_page = str(names.get(app, "الهاتف"))
    _title(_phone_page, "تطبيق مربوط بخدمات الحساب عند توفر اتصال بالخادم.")
    match app:
        "contacts":
            _button("تحميل جهات الاتصال/الأصدقاء", func():
                var e := ApiClient.fetch_friends()
                if e != OK: _message("سجّل الدخول لتحميل الأصدقاء: " + str(e))
            , true)
            _button("إضافة صديق برقم الحساب", func():
                var f := _field("رقم حساب اللاعب")
                _button("إرسال طلب صداقة", func():
                    var e := ApiClient.request_friend(int(f.text))
                    _message("تعذر الطلب: " + str(e) if e != OK else "أُرسل طلب الصداقة إلى الخادم.")
                )
            )
        "messages":
            var recipient := _field("رقم حساب المستلم")
            recipient.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
            var body := _field("نص الرسالة")
            _button("إرسال رسالة هاتف خاصة", func():
                var e := ApiClient.send_phone_message(int(recipient.text), body.text)
                _message("تعذر إرسال الرسالة: " + str(e) if e != OK else "أُرسلت الرسالة الخاصة إلى الخادم.")
            , true)
            _button("تحميل صندوق الرسائل الخاصة", func():
                var e := ApiClient.fetch_phone_messages(false)
                if e != OK: _message("تعذر تحميل الرسائل: " + str(e))
            )
        "calls":
            _button("طلب خدمة طوارئ — يرسل موقعك الحالي", func():
                var e := ApiClient.create_dispatch_call("police", "طلب مساعدة من الهاتف", get_tree().get_first_node_in_group("player").global_position if get_tree().get_first_node_in_group("player") else Vector3.ZERO)
                _message("تعذر إرسال البلاغ: " + str(e) if e != OK else "تم إرسال نداء الطوارئ إلى غرفة العمليات.")
            , true)
        "emergency":
            _message("مركز الطوارئ الموحد: موقعك يؤخذ من آخر موضع محفوظ على الخادم، ولا يقبل الهاتف إحداثيات مزيفة.")
            var emergency_note := _field("وصف الحالة ومعلومات تساعد فرق الاستجابة")
            _button("إرسال نداء إسعاف EMS", func():
                var e := ApiClient.create_rp_emergency_incident("ems", "medical", emergency_note.text.strip_edges())
                _message("تعذر إرسال النداء: " + str(e) if e != OK else "أُرسل نداء الإسعاف إلى مركز العمليات.")
            , true)
            _button("إرسال بلاغ للشرطة", func():
                var e := ApiClient.create_rp_emergency_incident("police", "crime", emergency_note.text.strip_edges())
                _message("تعذر إرسال البلاغ: " + str(e) if e != OK else "أُرسل البلاغ إلى غرفة عمليات الشرطة.")
            , true)
            _button("طلب المساعدة الميكانيكية", func():
                var e := ApiClient.create_rp_emergency_incident("mechanic", "vehicle", emergency_note.text.strip_edges())
                _message("تعذر إرسال الطلب: " + str(e) if e != OK else "أُرسل طلب الميكانيكي.")
            , true)
            _button("طلب الحماية الأمنية", func():
                var e := ApiClient.create_rp_emergency_incident("security", "security", emergency_note.text.strip_edges())
                _message("تعذر إرسال الطلب: " + str(e) if e != OK else "أُرسل طلب الحماية.")
            , true)
            _message("لوحة الاستجابة الميدانية — جميع المراحل تُعتمد من الخادم وتُسجل في سجل البلاغ.")
            var service_field := _field("لوحة الموظف: police / ems / mechanic / security")
            _button("تحميل بلاغات خدمتي (للموظف المناوب)", func():
                var e := ApiClient.fetch_rp_emergency_incidents(service_field.text.strip_edges().to_lower())
                if e != OK: _message("تعذر تحميل البلاغات: " + str(e))
            , true)
            var incident_field := _field("رقم البلاغ")
            incident_field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
            _button("استلام البلاغ", func(): ApiClient.claim_rp_emergency_incident(int(incident_field.text)))
            _button("تسجيل الانطلاق إلى الموقع", func(): ApiClient.update_rp_emergency_incident(int(incident_field.text), "enroute"))
            _button("تسجيل الوصول إلى الموقع", func(): ApiClient.update_rp_emergency_incident(int(incident_field.text), "on_scene"))
            _button("إسعاف أولي للمريض", func(): ApiClient.treat_rp_emergency_patient(int(incident_field.text), "first_aid"))
            _button("تثبيت حالة فاقد الوعي", func(): ApiClient.treat_rp_emergency_patient(int(incident_field.text), "stabilize"))
            _button("إنعاش متقدم (رتبة إسعاف 4+)", func(): ApiClient.treat_rp_emergency_patient(int(incident_field.text), "revive"))
            var outcome_field := _field("نتيجة التدخل / تقرير الإغلاق")
            _button("إغلاق البلاغ بعد إتمام الخدمة", func(): ApiClient.update_rp_emergency_incident(int(incident_field.text), "resolved", outcome_field.text.strip_edges()))
            _button("إلغاء البلاغ المفتوح الذي أنشأته", func(): ApiClient.update_rp_emergency_incident(int(incident_field.text), "cancelled", "إلغاء من صاحب البلاغ"))
            _button("عرض سجل البلاغ والعلاج", func(): ApiClient.fetch_rp_emergency_history(int(incident_field.text)))
        "civic":
            _message("السجل المدني: بطاقة مواطن رقمية، رخصة قيادة باختبار نظري، تسجيل مركبات وفحص مروري للشرطة. جميع الرسوم والقرارات تحفظ على الخادم.")
            _button("عرض بطاقة المواطن والرخص والتسجيلات", func(): ApiClient.fetch_v28_civic_identity(), true)
            _button("التقديم على رخصة قيادة سيارة — 500 WCR", func(): ApiClient.apply_v28_driver_license("car"), true)
            _button("التقديم على رخصة قيادة تجارية — 1500 WCR", func(): ApiClient.apply_v28_driver_license("commercial"), true)
            var application_id := _field("رقم طلب الرخصة للاختبار أو قرار الموظف")
            application_id.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
            _button("فتح اختبار قواعد المرور", func():
                var e := ApiClient.fetch_v28_license_questions()
                _message("تعذر تحميل الاختبار: " + str(e) if e != OK else "جارٍ تحميل أسئلة الاختبار.")
            , true)
            var decision_reason := _field("سبب قرار موظف السجل المدني (5 أحرف على الأقل)")
            _button("اعتماد الطلب (لموظف حكومي مناوب رتبة 2+)", func():
                var e := ApiClient.decide_v28_driver_license(int(application_id.text), "approve", decision_reason.text)
                _message("تعذر الاعتماد: " + str(e) if e != OK else "أُرسل قرار الاعتماد إلى الخادم.")
            , true)
            _button("رفض الطلب (لموظف حكومي مناوب رتبة 2+)", func():
                var e := ApiClient.decide_v28_driver_license(int(application_id.text), "reject", decision_reason.text)
                _message("تعذر الرفض: " + str(e) if e != OK else "أُرسل قرار الرفض إلى الخادم.")
            )
            var vehicle_id := _field("رقم مركبتك المسجلة في المرآب")
            vehicle_id.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
            _button("تسجيل المركبة — 750 WCR / 30 يوماً", func():
                var e := ApiClient.register_v28_owned_vehicle(int(vehicle_id.text))
                _message("تعذر تسجيل المركبة: " + str(e) if e != OK else "أُرسل طلب التسجيل إلى الخادم.")
            , true)
            _button("فحص مروري للمركبة (للشرطة المناوبة رتبة 2+)", func():
                var e := ApiClient.fetch_v28_road_check(int(vehicle_id.text))
                _message("تعذر الفحص: " + str(e) if e != OK else "أُرسل طلب الفحص المروري إلى الخادم.")
            )
        "map":
            _message("مواقع المدينة: البلدية (-82,48)، المستشفى (14,-14)، مركز الشرطة (14,14)، المرآب (82,-48)، السوق التجاري (62,-14).")
        "bank":
            var recipient := _field("بريد المستلم")
            var amount := _field("قيمة التحويل")
            amount.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
            _button("تحويل من رصيد البنك", func():
                var e := ApiClient.transfer_bank(recipient.text.strip_edges(), int(amount.text), "تحويل عبر هاتف Wise")
                _message("تعذر التحويل: " + str(e) if e != OK else "أُرسل التحويل للخادم؛ انتظر تأكيد النتيجة.")
            , true)
        "jobs": _service_button("تحميل الوظائف المتاحة", func(): ApiClient.fetch_jobs())
        "factions":
            _button("عرض الرتب والصلاحيات والزي والراتب", func(): ApiClient.fetch_v23_faction_overview(), true)
            _button("عرض كتالوج الفصائل والوحدات", func(): ApiClient.fetch_v23_faction_catalog())
            _button("طلب الانضمام إلى الشرطة", func(): ApiClient.apply_to_faction("police", "طلب من تطبيق الهاتف"))
            _button("طلب الانضمام إلى الجيش", func(): ApiClient.apply_to_faction("army", "طلب من تطبيق الهاتف"))
            _button("طلب الانضمام إلى الحرس الجمهوري", func(): ApiClient.apply_to_faction("republican_guard", "طلب من تطبيق الهاتف"))
            _button("طلب الانضمام إلى الإسعاف والمستشفى", func(): ApiClient.apply_to_faction("ems", "طلب من تطبيق الهاتف"))
            _button("SWAT: تأهيل وحدة الشرطة الخاصة", func(): ApiClient.fetch_v23_training_exam("swat_qualification"))
            _button("دورات الشرطة الأساسية والمرور والتحقيق", func():
                var e := ApiClient.fetch_v23_training_exam("police_basic")
                if e == OK: _message("اختر الإجابات في نموذج الاختبار الذي سيظهر بعد تحميل الدورة.")
            )
            _button("دورة الجيش الأساسية والإمداد", func(): ApiClient.fetch_v23_training_exam("army_basic"))
            _button("دورات الحرس: الحراسة والموكب", func(): ApiClient.fetch_v23_training_exam("guard_security"))
            _button("دورات الإسعاف والإنعاش", func(): ApiClient.fetch_v23_training_exam("ems_first_aid"))
            _button("بدء/إنهاء الدوام وتسجيل الحضور", func(): ApiClient.toggle_faction_duty())
            _button("استلام راتب الفصيل", func(): ApiClient.claim_faction_salary())
            _button("عرض سجل الحضور والمهام", func(): ApiClient.fetch_v23_faction_records())
            _button("إدارة طلبات الانضمام (للمشرف)", func(): ApiClient.fetch_admin_faction_applications())
            var application_id := _field("رقم طلب الانضمام للمراجعة")
            var review_status := _field("اكتب approved أو rejected")
            _button("قبول/رفض طلب الانضمام", func():
                var e := ApiClient.review_admin_faction_application(int(application_id.text), review_status.text.strip_edges().to_lower())
                if e != OK: _message("تعذر مراجعة الطلب: " + str(e))
            )
            _button("الشرطة: تفتيش لاعب", func(): _submit_faction_action("search"))
            _button("الشرطة: تكبيل لاعب", func(): _submit_faction_action("cuff"))
            _button("الشرطة: فك تكبيل لاعب", func(): _submit_faction_action("uncuff"))
            _button("الشرطة: توقيف لاعب", func(): _submit_faction_action("detain"))
            _button("الشرطة: تسجيل نقل موقوف", func(): _submit_faction_action("transport"))
            _button("الشرطة: فتح مطاردة", func(): _submit_faction_action("chase"))
            _button("الشرطة: إنشاء حاجز", func(): _submit_faction_action("barrier"))
            _button("الشرطة: تسجيل نقطة تفتيش", func(): _submit_faction_action("checkpoint"))
            _button("الشرطة: استجواب", func(): _submit_faction_action("interrogate"))
            _button("الشرطة: تحقيق", func(): _submit_faction_action("investigate"))
            _button("الشرطة: تسجيل دليل", func(): _submit_faction_action("evidence"))
            var fine_target := _field("رقم حساب المخالف — يتطلب وحدة المرور")
            var fine_reason := _field("سبب المخالفة الموثق")
            var fine_amount := _field("قيمة المخالفة")
            fine_amount.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
            _button("الشرطة: إصدار مخالفة مرورية", func():
                var e := ApiClient.issue_v23_police_fine(int(fine_target.text), fine_reason.text.strip_edges(), int(fine_amount.text))
                if e != OK: _message("تعذر إصدار المخالفة: " + str(e))
            , true)
            _button("SWAT: نشر الوحدة", func(): _submit_faction_action("swat_deploy"))
            _button("الجيش: دخول القاعدة والمستودع", func(): ApiClient.fetch_v23_army_base_access())
            _button("الجيش: عرض المستودع", func(): ApiClient.fetch_v23_armory())
            _button("الجيش: بدء مهمة حماية القاعدة", func(): ApiClient.create_v23_army_mission("base_security", "مهمة RP داخل القاعدة العسكرية"))
            _button("الحرس: عرض المقر والطوابق والغرف", func(): ApiClient.fetch_v23_guard_headquarters())
            _button("الحرس: تكليف مرافقة رسمية", func(): ApiClient.create_v23_guard_mission("convoy", 0, "مرافقة RP مصرح بها"))
            _button("الإسعاف: عرض المستشفى وغرف العلاج", func(): ApiClient.fetch_v23_hospital_facilities())
            var patient_id := _field("رقم حساب المريض / اللاعب")
            var symptoms := _field("أعراض أو تفاصيل الحالة")
            _button("الإسعاف: استقبال وفرز مريض", func(): ApiClient.create_v23_ems_intake(int(patient_id.text), symptoms.text, "routine"))
            _button("الإسعاف: علاج أولي", func(): ApiClient.treat_v23_ems_patient(int(patient_id.text), symptoms.text))
            _button("الإسعاف: إنعاش مصاب مؤهل", func(): ApiClient.revive_v23_ems_patient(int(patient_id.text), symptoms.text))
            _button("الإسعاف: نقل إلى المستشفى", func(): ApiClient.transport_v23_ems_patient(int(patient_id.text), "نقل RP إلى المستشفى المركزي"))
            _button("عرض مرآب الفصيل", func(): ApiClient.fetch_faction_vehicle_garage())
            var faction_vehicle := _field("معرّف مركبة فصيل مسموحة")
            _button("استلام مركبة فصيل", func(): ApiClient.dispatch_faction_vehicle(faction_vehicle.text.strip_edges()))
            var faction_site := _field("معرّف الفصيل للمقر: police / army / republican_guard / ems")
            _button("V27: عرض كتالوج جميع الفصائل والرتب", func(): ApiClient.fetch_v27_faction_catalog())
            _button("V27: عرض مقار الفصائل والغرف", func(): ApiClient.fetch_v27_faction_facilities())
            _button("V27: فتح إدارة أعضاء الفصيل", func(): ApiClient.fetch_v27_faction_roster(), true)
            var command_target := _field("رقم حساب العضو لإدارة رتبته أو وحدته")
            var command_rank := _field("الرتبة الجديدة (رقم)")
            command_rank.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
            _button("V27: ترقية/تخفيض عضو (للقائد المخوّل)", func(): ApiClient.set_v27_faction_member_rank(int(command_target.text), int(command_rank.text)))
            var command_unit := _field("الوحدة الجديدة مثل patrol أو swat أو logistics")
            _button("V27: تعيين عضو إلى وحدة (للقائد المخوّل)", func(): ApiClient.set_v27_faction_member_unit(int(command_target.text), command_unit.text.strip_edges()))
            _button("V27: فحص صلاحيات غرف مقرك", func(): ApiClient.fetch_v27_faction_facility(faction_site.text.strip_edges().to_lower()))
            _button("V27: عرض أسطول مركبات فصيلك وشروطه", func(): ApiClient.fetch_v27_faction_fleet())
            var v27_vehicle := _field("معرّف مركبة الأسطول مثل police_sedan أو swat_van")
            _button("V27: استلام مركبة الفصيل مع التحقق", func(): ApiClient.checkout_v27_faction_vehicle(v27_vehicle.text.strip_edges()))
            _button("V27: إعادة مركبة الفصيل", func(): ApiClient.return_v27_faction_vehicle())
            _button("V27: عرض قائمة حركات الفصائل المطلوبة", func(): ApiClient.fetch_v27_faction_animation_catalog())
        "properties": _service_button("شراء شقة البداية من البنك", func(): ApiClient.buy_property("studio_01"))
        "vehicles": _service_button("تحميل المرآب", func(): ApiClient.fetch_my_vehicles())
        "market":
            var item_id := _field("معرّف الغرض المراد عرضه")
            var quantity := _field("الكمية")
            var price := _field("السعر للوحدة")
            quantity.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
            price.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
            _button("تحميل سوق اللاعبين", func():
                var e := ApiClient.fetch_player_trades()
                if e != OK: _message("تعذر تحميل السوق: " + str(e))
            )
            _button("إنشاء عرض بيع في السوق", func():
                var e := ApiClient.create_player_trade(item_id.text.strip_edges(), int(quantity.text), int(price.text))
                _message("تعذر إنشاء العرض: " + str(e) if e != OK else "أُرسل عرض البيع إلى السوق الخادمي.")
            , true)
        "auctions": _service_button("تحميل المزادات", func(): ApiClient.fetch_auctions())
        "reports":
            var target := _field("رقم حساب اللاعب المُبلّغ عنه")
            var description := _field("تفاصيل البلاغ")
            _button("إرسال البلاغ", func():
                var e := ApiClient.submit_player_report(int(target.text), "player_report", description.text)
                _message("تعذر إرسال البلاغ: " + str(e) if e != OK else "أُرسل البلاغ للمراجعة.")
            , true)
        "settings":
            _root.visible = false
            control_settings_requested.emit()
        "notifications": _message("إشعارات الحساب تظهر هنا عند استقبالها من خدمات اللعبة.")
    _status_line()
    _button("رجوع إلى تطبيقات الهاتف", func(): _show_phone())

func _service_button(label: String, action: Callable) -> void:
    _button(label, func():
        var e: Error = action.call()
        _message("تعذر تنفيذ الطلب: " + str(e) if e != OK else "أُرسل الطلب إلى الخادم.")
    , true)
    return

func _submit_faction_action(action: String) -> void:
    var target := _field("رقم حساب اللاعب المستهدف — اتركه فارغاً لنقطة/حاجز")
    var details := _field("سبب الإجراء / رقم الواقعة")
    _button("تأكيد إجراء الفصيل: " + action, func():
        var e := ApiClient.perform_v23_police_action(action, int(target.text), details.text.strip_edges())
        if e != OK: _message("تعذر إرسال الإجراء: " + str(e))
    , true)

func _show_v23_training_exam(payload: Dictionary) -> void:
    _clear()
    _title(str(payload.get("title", "اختبار الفصيل")), "أجب عن الأسئلة. يتحقق الخادم من الإجابات ويقرر النجاح والاعتماد.")
    _active_training_course = str(payload.get("course_id", ""))
    _training_controls.clear()
    for question in payload.get("questions", []):
        var prompt := Label.new()
        prompt.text = str(question.get("prompt", ""))
        prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        prompt.add_theme_color_override("font_color", INK)
        _body.add_child(prompt)
        var select := OptionButton.new()
        select.custom_minimum_size.y = 44
        for option in question.get("options", []): select.add_item(str(option))
        _body.add_child(select)
        _training_controls.append(select)
    _button("إرسال الاختبار إلى الخادم", func():
        var answers := {}
        for index in range(_training_controls.size()): answers[str(index + 1)] = _training_controls[index].selected
        var e := ApiClient.submit_v23_training_exam(_active_training_course, answers)
        if e != OK: _message("تعذر إرسال الاختبار: " + str(e))
    , true)
    _button("العودة إلى الهاتف", func(): _open_phone_app("factions"))

func _show_v27_faction_roster(payload: Dictionary) -> void:
    _clear()
    var faction_id := str(payload.get("faction_id", "unknown"))
    _title("إدارة أعضاء الفصيل", "القائمة الحقيقية المحمّلة من الخادم — لا تظهر إلا عضوية فصيلك.")
    var members: Array = payload.get("members", [])
    var summary := Label.new()
    summary.text = "الفصيل: %s  |  عدد الأعضاء: %d" % [faction_id, members.size()]
    summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    summary.add_theme_color_override("font_color", GOLD)
    _body.add_child(summary)
    for member_value in members:
        if not member_value is Dictionary:
            continue
        var member: Dictionary = member_value
        var account_id := int(member.get("account_id", 0))
        var row := PanelContainer.new()
        var style := StyleBoxFlat.new()
        style.bg_color = PANEL
        style.set_corner_radius_all(12)
        style.content_margin_left = 12
        style.content_margin_right = 12
        style.content_margin_top = 10
        style.content_margin_bottom = 10
        row.add_theme_stylebox_override("panel", style)
        _body.add_child(row)
        var column := VBoxContainer.new()
        row.add_child(column)
        var heading := Label.new()
        heading.text = "عضو #%d  |  الرتبة %d  |  الوحدة %s  |  %s" % [account_id, int(member.get("rank", 1)), str(member.get("unit_id", "general")), "في الدوام" if bool(member.get("on_duty", false)) else "خارج الدوام"]
        heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        heading.add_theme_color_override("font_color", INK)
        column.add_child(heading)
        var rank_input := LineEdit.new()
        rank_input.placeholder_text = "الرتبة الجديدة (رقم)"
        rank_input.text = str(member.get("rank", 1))
        rank_input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
        column.add_child(rank_input)
        var unit_input := LineEdit.new()
        unit_input.placeholder_text = "الوحدة الجديدة مثل patrol أو swat"
        unit_input.text = str(member.get("unit_id", "general"))
        column.add_child(unit_input)
        var reason_input := LineEdit.new()
        reason_input.placeholder_text = "سبب الفصل (5 أحرف على الأقل)"
        column.add_child(reason_input)
        var promote := Button.new()
        promote.text = "حفظ الرتبة"
        promote.custom_minimum_size.y = 42
        promote.pressed.connect(func():
            var new_rank := int(rank_input.text)
            var e := ApiClient.set_v27_faction_member_rank(account_id, new_rank)
            _message("تم إرسال طلب تعديل الرتبة." if e == OK else "تعذر إرسال تعديل الرتبة: " + str(e))
        )
        column.add_child(promote)
        var unit := Button.new()
        unit.text = "حفظ الوحدة"
        unit.custom_minimum_size.y = 42
        unit.pressed.connect(func():
            var e := ApiClient.set_v27_faction_member_unit(account_id, unit_input.text.strip_edges())
            _message("تم إرسال طلب تغيير الوحدة." if e == OK else "تعذر تغيير الوحدة: " + str(e))
        )
        column.add_child(unit)
        var dismiss := Button.new()
        dismiss.text = "فصل العضو"
        dismiss.custom_minimum_size.y = 42
        dismiss.pressed.connect(func():
            var reason := reason_input.text.strip_edges()
            if reason.length() < 5:
                _message("اكتب سبباً واضحاً للفصل (5 أحرف على الأقل).")
                return
            var e := ApiClient.dismiss_v27_faction_member(account_id, reason)
            _message("أُرسل قرار الفصل إلى الخادم للتحقق من الدوام والعهدة والصلاحيات." if e == OK else "تعذر إرسال قرار الفصل: " + str(e))
        )
        column.add_child(dismiss)
    _button("تحديث قائمة الأعضاء", func(): ApiClient.fetch_v27_faction_roster(), true)
    _button("العودة إلى الهاتف", func(): _open_phone_app("factions"))
    _status_line()

func _show_v28_license_exam(payload: Dictionary) -> void:
    _clear()
    _title("اختبار رخصة القيادة", "أجب عن الأسئلة الخمسة. النجاح من 4 إجابات صحيحة.")
    var application_id := _field("رقم طلب الرخصة")
    application_id.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
    var selectors: Array[OptionButton] = []
    for question in payload.get("questions", []):
        var heading := Label.new()
        heading.text = str(question.get("id", "")) + " — " + str(question.get("question", ""))
        heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        heading.add_theme_color_override("font_color", INK)
        _body.add_child(heading)
        var selector := OptionButton.new()
        selector.custom_minimum_size.y = 44
        selector.add_item("اختر الإجابة")
        selector.set_item_id(0, -1)
        var options: Array = question.get("options", [])
        for i in range(options.size()):
            selector.add_item(str(options[i]), i)
        selector.select(0)
        _body.add_child(selector)
        selectors.append(selector)
    _button("إرسال الإجابات للتصحيح", func():
        var values: Array[int] = []
        for selector in selectors:
            var selected := selector.get_selected_id()
            if selected < 0:
                _message("أكمل الإجابة عن جميع الأسئلة أولاً.")
                return
            values.append(selected)
        var e := ApiClient.submit_v28_license_exam(int(application_id.text), values)
        _message("تعذر إرسال الاختبار: " + str(e) if e != OK else "أُرسلت الإجابات إلى الخادم للتصحيح.")
    , true)
    _button("العودة إلى تطبيق الهوية والتراخيص", func(): _open_phone_app("civic"))

func _on_request_finished(operation: String, success: bool, payload: Dictionary) -> void:
    if not _root.visible and _is_entered: return
    if not success:
        if operation in ["register", "login", "profile", "appearance_save"]:
            _message("تعذر إكمال الرحلة: " + str(payload.get("detail", payload)))
        elif _root.visible and _is_entered:
            _message("فشل " + operation + ": " + str(payload.get("detail", payload)))
        return
    match operation:
        "register", "login":
            _message("تم التحقق من الحساب. جارٍ تحميل ملف اللاعب…")
        "profile":
            if _onboarding:
                ApiClient.fetch_character_appearance()
            else:
                ApiClient.fetch_character_appearance()
        "appearance_fetch":
            var a := payload
            _gender = str(a.get("gender", "male"))
            _skin = str(a.get("skin_tone", "medium"))
            _hair = str(a.get("hair_style", "short"))
            _hair_color = str(a.get("hair_color", "black"))
            _outfit = a.get("outfit", _outfit)
            if _onboarding:
                _show_character()
            else:
                appearance_ready.emit(a)
                _is_entered = true
                _root.visible = false
                entered_world.emit()
        "appearance_save":
            appearance_ready.emit({"gender":_gender,"skin_tone":_skin,"hair_style":_hair,"hair_color":_hair_color,"outfit":_outfit.duplicate(true)})
            _is_entered = true
            _root.visible = false
            entered_world.emit()
        "v23_training_exam":
            _show_v23_training_exam(payload)
        "v27_faction_roster":
            _show_v27_faction_roster(payload)
        "v28_license_questions":
            _show_v28_license_exam(payload)
        _:
            if _root.visible and _is_entered:
                _message("نتيجة " + operation + ": " + JSON.stringify(payload))
