// lib/l10n/strings.dart
// ─────────────────────────────────────────────────────────────────────────────
// Dawini – Localisation strings (English & Arabic).
//
// Usage:
//   context.tr('home_greeting')          // → "Good morning"
//   context.tr('med_dose', args: {'dose': '500 mg'}) // → "Dose: 500 mg"
//
// The helper reads the active locale from the nearest AppState in the tree.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

// ── String tables ─────────────────────────────────────────────────────────────

/// All UI strings keyed by a string ID.
/// Add both 'en' and 'ar' entries whenever you add a new key.
const Map<String, Map<String, String>> _strings = {
  // ── App-wide ───────────────────────────────────────────────────────────────
  'app_name':            {'en': 'Dawini', 'ar': 'دواءِني'},
  'ok':                  {'en': 'OK', 'ar': 'حسناً'},
  'cancel':              {'en': 'Cancel', 'ar': 'إلغاء'},
  'save':                {'en': 'Save', 'ar': 'حفظ'},
  'delete':              {'en': 'Delete', 'ar': 'حذف'},
  'edit':                {'en': 'Edit', 'ar': 'تعديل'},
  'yes':                 {'en': 'Yes', 'ar': 'نعم'},
  'no':                  {'en': 'No', 'ar': 'لا'},
  'done':                {'en': 'Done', 'ar': 'تم'},
  'back':                {'en': 'Back', 'ar': 'رجوع'},
  'loading':             {'en': 'Loading…', 'ar': 'جارٍ التحميل…'},
  'error_generic':       {'en': 'Something went wrong.', 'ar': 'حدث خطأ ما.'},

  // ── Language screen (screen 1) ─────────────────────────────────────────────
  'lang_title':          {'en': 'Choose Language', 'ar': 'اختر اللغة'},
  'lang_english':        {'en': 'English', 'ar': 'الإنجليزية'},
  'lang_arabic':         {'en': 'Arabic / العربية', 'ar': 'العربية / Arabic'},
  'lang_continue':       {'en': 'Continue', 'ar': 'متابعة'},
  'lang_choose_title':   {'en': 'Choose your language', 'ar': 'اختر لغتك'},
  'lang_subtitle':       {'en': 'You can change this later in Settings.', 'ar': 'يمكنك تغيير هذا لاحقاً من الإعدادات.'},
  'lang_card_en':        {'en': 'English', 'ar': 'English'},
  'lang_card_ar':        {'en': 'العربية', 'ar': 'العربية'},

  // ── Welcome screen (screen 2) ──────────────────────────────────────────────
  'welcome_title':       {'en': 'Welcome to Dawini', 'ar': 'مرحباً بك في دواءِني'},
  'welcome_subtitle':    {'en': 'Your personal medicine companion', 'ar': 'رفيقك الشخصي لإدارة الدواء'},
  'welcome_get_started': {'en': 'Get Started', 'ar': 'ابدأ الآن'},
  'welcome_care_for':    {'en': 'Care for a family member', 'ar': 'الاهتمام بأحد أفراد العائلة'},
  'welcome_step':        {'en': 'STEP 2 OF 2', 'ar': 'الخطوة 2 من 2'},
  'welcome_how_use':     {'en': 'How will you use Dawini?', 'ar': 'كيف ستستخدم دواءِني؟'},
  'welcome_choose_option': {'en': 'Choose the option that fits you best.', 'ar': 'اختر الخيار الأنسب لك.'},
  'welcome_take_meds':   {'en': 'I take medicines', 'ar': 'أتناول الأدوية'},
  'welcome_take_meds_sub': {'en': 'Remind me about my own doses', 'ar': 'ذكّرني بمواعيد جرعاتي'},
  'welcome_care_someone': {'en': 'I care for someone', 'ar': 'أرعى شخصاً آخر'},
  'welcome_care_someone_sub': {'en': 'Help a family member stay on track', 'ar': 'ساعد أحد أفراد العائلة على الالتزام'},
  'welcome_privacy_note': {'en': 'Your medicine records stay on your phone unless you choose to consult a doctor. No password needed.', 'ar': 'تبقى سجلات أدويتك على هاتفك ما لم تختر استشارة طبيب. لا حاجة لكلمة مرور.'},

  // ── Care-for screen (screen 3) ─────────────────────────────────────────────
  'care_title':          {'en': 'Who are you caring for?', 'ar': 'عمّن تهتم؟'},
  'care_add_name':       {'en': 'Full name', 'ar': 'الاسم الكامل'},
  'care_relationship':   {'en': 'Relationship', 'ar': 'صلة القرابة'},
  'care_consent':        {'en': 'This person has given consent to manage their medicines.', 'ar': 'وافق هذا الشخص على إدارة أدويته.'},
  'care_add_profile_title': {'en': 'Add care profile', 'ar': 'إضافة ملف رعاية'},
  'care_who_help':       {'en': 'Who will you help with medicines?', 'ar': 'من ستساعد في تناول الأدوية؟'},
  'care_change_photo':   {'en': 'Change photo', 'ar': 'تغيير الصورة'},
  'care_name_label':     {'en': 'Name', 'ar': 'الاسم'},
  'care_name_hint':      {'en': 'Enter their name', 'ar': 'أدخل الاسم'},
  'care_name_required':  {'en': 'Please enter a name', 'ar': 'يرجى إدخال الاسم'},

  // ── Bottom navigation bar ──────────────────────────────────────────────────
  'nav_home':            {'en': 'Home', 'ar': 'الرئيسية'},
  'nav_checkin':         {'en': 'Check-in', 'ar': 'تسجيل الحال'},
  'nav_history':         {'en': 'History', 'ar': 'السجل'},
  'nav_profiles':        {'en': 'Profiles', 'ar': 'الملفات'},

  // ── Home screen (screen 4) ─────────────────────────────────────────────────
  'home_greeting_morning': {'en': 'Good morning', 'ar': 'صباح الخير'},
  'home_greeting_afternoon':{'en': 'Good afternoon', 'ar': 'مساء الخير'},
  'home_greeting_evening': {'en': 'Good evening', 'ar': 'مساء الخير'},
  'home_today_meds':     {'en': "Today's Medicines", 'ar': 'أدوية اليوم'},
  'home_no_meds':        {'en': 'No medicines scheduled for today.', 'ar': 'لا توجد أدوية مجدولة لليوم.'},
  'home_expiring_soon':  {'en': 'Expiring soon', 'ar': 'تنتهي صلاحيتها قريباً'},
  'home_add_medicine':   {'en': 'Add Medicine', 'ar': 'إضافة دواء'},
  'home_active_profile': {'en': 'Active profile', 'ar': 'الملف النشط'},
  'home_pills_left':     {'en': '{count} pills left', 'ar': 'تبقّى {count} حبة'},

  // ── Add / Edit medicine (screen 5) ────────────────────────────────────────
  'add_med_title':       {'en': 'Add Medicine', 'ar': 'إضافة دواء'},
  'edit_med_title':      {'en': 'Edit Medicine', 'ar': 'تعديل الدواء'},
  'med_name':            {'en': 'Medicine name', 'ar': 'اسم الدواء'},
  'med_dose':            {'en': 'Dose (e.g. 500 mg)', 'ar': 'الجرعة (مثال: 500 ملغ)'},
  'med_pills_per_dose':  {'en': 'Pills per dose', 'ar': 'عدد الحبوب لكل جرعة'},
  'med_times':           {'en': 'Reminder times', 'ar': 'أوقات التذكير'},
  'med_add_time':        {'en': '+ Add time', 'ar': '+ إضافة وقت'},
  'med_weekdays':        {'en': 'Days of week', 'ar': 'أيام الأسبوع'},
  'med_expiry':          {'en': 'Expiry date', 'ar': 'تاريخ الانتهاء'},
  'med_pills_left':      {'en': 'Pills left in pack', 'ar': 'الحبوب المتبقية في العبوة'},
  'med_note':            {'en': "Pharmacist's note", 'ar': 'ملاحظة الصيدلاني'},
  'med_saved':           {'en': 'Medicine saved!', 'ar': 'تم حفظ الدواء!'},
  'med_deleted':         {'en': 'Medicine deleted.', 'ar': 'تم حذف الدواء.'},

  // ── Medicine details (screen 6) ────────────────────────────────────────────
  'detail_schedule':     {'en': 'Schedule', 'ar': 'الجدول'},
  'detail_stock':        {'en': 'Stock', 'ar': 'المخزون'},
  'detail_expiry':       {'en': 'Expiry', 'ar': 'الانتهاء'},
  'detail_pharmacist':   {'en': 'Pharmacist note', 'ar': 'ملاحظة الصيدلاني'},
  'detail_days_left':    {'en': '{n} days left', 'ar': 'تبقّى {n} يوم'},
  'detail_expired':      {'en': 'Expired', 'ar': 'منتهية الصلاحية'},

  // ── Reminder (screen 7) ───────────────────────────────────────────────────
  'reminder_title':      {'en': 'Reminder', 'ar': 'التذكير'},
  'reminder_take_now':   {'en': 'Take Now', 'ar': 'تناول الآن'},
  'reminder_skip':       {'en': 'Skip', 'ar': 'تخطّى'},
  'reminder_snooze':     {'en': 'Snooze 10 min', 'ar': 'تأجيل 10 دقائق'},

  // ── Notification mock (screen 8) ──────────────────────────────────────────
  'notif_title':         {'en': 'Medicine Reminder', 'ar': 'تذكير بالدواء'},
  'notif_body':          {'en': 'Time to take {name} – {dose}', 'ar': 'حان وقت تناول {name} – {dose}'},

  // ── Profiles (screen 9) ───────────────────────────────────────────────────
  'profiles_title':      {'en': 'Profiles', 'ar': 'الملفات الشخصية'},
  'profile_add':         {'en': 'Add Profile', 'ar': 'إضافة ملف'},
  'profile_switch':      {'en': 'Switch', 'ar': 'تغيير'},
  'profile_active':      {'en': 'Active', 'ar': 'نشط'},
  'profile_consent_given':{'en': 'Consent given', 'ar': 'تم منح الموافقة'},

  // ── Daily check-in (screen 10) ────────────────────────────────────────────
  'checkin_title':       {'en': 'Daily Check-in', 'ar': 'تسجيل الحال اليومي'},
  'checkin_how_feeling': {'en': 'How are you feeling today?', 'ar': 'كيف تشعر اليوم؟'},
  'checkin_symptoms':    {'en': 'Any symptoms?', 'ar': 'هل لديك أعراض؟'},
  'checkin_glucose':     {'en': 'Blood glucose (mg/dL)', 'ar': 'سكر الدم (ملغ/ديسيليتر)'},
  'checkin_notes':       {'en': 'Notes', 'ar': 'ملاحظات'},
  'checkin_submit':      {'en': 'Submit Check-in', 'ar': 'إرسال التسجيل'},
  'checkin_saved':       {'en': 'Check-in saved!', 'ar': 'تم حفظ التسجيل!'},

  // ── History (screen 11) ───────────────────────────────────────────────────
  'history_title':       {'en': 'History', 'ar': 'السجل'},
  'history_doses':       {'en': 'Dose Log', 'ar': 'سجل الجرعات'},
  'history_checkins':    {'en': 'Check-ins', 'ar': 'تسجيلات الحال'},
  'history_no_data':     {'en': 'No history yet.', 'ar': 'لا يوجد سجل حتى الآن.'},
  'history_adherence':   {'en': 'Adherence', 'ar': 'الالتزام'},

  // ── Export (screen 12) ────────────────────────────────────────────────────
  'export_title':        {'en': 'Export Record', 'ar': 'تصدير السجل'},
  'export_share':        {'en': 'Share PDF', 'ar': 'مشاركة PDF'},
  'export_period':       {'en': 'Period', 'ar': 'الفترة'},
  'export_last_7':       {'en': 'Last 7 days', 'ar': 'آخر 7 أيام'},
  'export_last_30':      {'en': 'Last 30 days', 'ar': 'آخر 30 يوماً'},

  // ── Assistant (screen 13) ─────────────────────────────────────────────────
  'assistant_title':     {'en': 'Health Assistant', 'ar': 'المساعد الصحي'},
  'assistant_disclaimer':{'en': 'This assistant does not give medical advice.', 'ar': 'هذا المساعد لا يقدم استشارات طبية.'},
  'assistant_source':    {'en': 'Source: WHO', 'ar': 'المصدر: منظمة الصحة العالمية'},
  'assistant_q1':        {'en': 'What is Metformin used for?', 'ar': 'ما استخدام الميتفورمين؟'},
  'assistant_a1':        {'en': 'Metformin helps control blood sugar in type 2 diabetes. Always follow your doctor\'s prescription.', 'ar': 'يساعد الميتفورمين على التحكم في سكر الدم في مرض السكري من النوع الثاني. اتبع دائماً وصفة طبيبك.'},
  'assistant_q2':        {'en': 'What is Amlodipine used for?', 'ar': 'ما استخدام أملوديبين؟'},
  'assistant_a2':        {'en': 'Amlodipine is a calcium channel blocker used to treat high blood pressure and chest pain.', 'ar': 'أملوديبين حاصر لقنوات الكالسيوم يُستخدم لعلاج ارتفاع ضغط الدم وآلام الصدر.'},
  'assistant_q3':        {'en': 'What if I miss a dose?', 'ar': 'ماذا أفعل إذا نسيت جرعة؟'},
  'assistant_a3':        {'en': 'Take it as soon as you remember unless it\'s close to your next dose. Never double-dose. Consult your doctor if unsure.', 'ar': 'تناولها بمجرد تذكّرك ما لم يقترب موعد الجرعة التالية. لا تضاعف الجرعة. استشر طبيبك عند الشك.'},
  'assistant_q4':        {'en': 'How should I store medicines?', 'ar': 'كيف أحفظ الأدوية؟'},
  'assistant_a4':        {'en': 'Most medicines should be stored in a cool, dry place away from sunlight and out of reach of children.', 'ar': 'تُحفظ معظم الأدوية في مكان بارد وجاف بعيداً عن أشعة الشمس وبعيداً عن متناول الأطفال.'},
  'assistant_q5':        {'en': 'What is a healthy blood glucose level?', 'ar': 'ما المستوى الطبيعي لسكر الدم؟'},
  'assistant_a5':        {'en': 'According to WHO, a fasting blood glucose of 70–100 mg/dL is normal. 100–125 mg/dL indicates prediabetes.', 'ar': 'وفقاً لمنظمة الصحة العالمية، يتراوح السكر الطبيعي صائماً بين 70-100 ملغ/ديسيليتر. 100-125 يشير إلى مقدمات السكري.'},

  // ── Settings (screen 14) ──────────────────────────────────────────────────
  'settings_title':      {'en': 'Settings', 'ar': 'الإعدادات'},
  'settings_language':   {'en': 'Language', 'ar': 'اللغة'},
  'settings_text_size':  {'en': 'Text size', 'ar': 'حجم النص'},
  'settings_text_standard':{'en': 'Standard', 'ar': 'عادي'},
  'settings_text_large': {'en': 'Large', 'ar': 'كبير'},
  'settings_text_xlarge':{'en': 'Extra Large', 'ar': 'كبير جداً'},
  'settings_about':      {'en': 'About Dawini', 'ar': 'عن دواءِني'},
  'settings_version':    {'en': 'Version 1.0.0', 'ar': 'الإصدار 1.0.0'},
  'settings_preview_label': {'en': 'Preview', 'ar': 'معاينة'},
  'settings_preview_text': {'en': 'Take 1 tablet now', 'ar': 'تناول حبة واحدة الآن'},
  'settings_privacy_title': {'en': 'Your records stay on this phone.', 'ar': 'تبقى سجلاتك على هذا الهاتف.'},
  'settings_privacy_body': {'en': 'Dawini stores your medicine and check-in records on this phone. Messages are shared only if you start a doctor consultation.', 'ar': 'يحفظ دواءِني سجلات أدويتك وحالتك على هذا الهاتف. تُشارك الرسائل فقط إذا بدأت استشارة مع طبيب.'},
  'settings_important_title': {'en': 'Not medical advice.', 'ar': 'ليس استشارة طبية.'},
  'settings_important_body': {'en': 'Dawini stores your records and reminds you. It does not give medical advice. Ask your pharmacist or doctor.', 'ar': 'يحفظ دواءِني سجلاتك ويذكّرك بمواعيدها. لا يقدم استشارات طبية. اسأل الصيدلاني أو الطبيب.'},
  'settings_footer':     {'en': 'Dawini - Version 1.0', 'ar': 'دواءِني - الإصدار 1.0'},

  // ── Dose status labels ─────────────────────────────────────────────────────
  'status_taken':        {'en': 'Taken', 'ar': 'تُناول'},
  'status_missed':       {'en': 'Missed', 'ar': 'فُوِّت'},
  'status_late':         {'en': 'Late', 'ar': 'متأخر'},
  'status_skipped':      {'en': 'Skipped', 'ar': 'تُخطِّي'},
  'status_pending':      {'en': 'Pending', 'ar': 'قادم'},

  // ── Relationship labels ────────────────────────────────────────────────────
  'rel_me':              {'en': 'Me', 'ar': 'أنا'},
  'rel_mother':          {'en': 'Mother', 'ar': 'الأم'},
  'rel_father':          {'en': 'Father', 'ar': 'الأب'},
  'rel_child':           {'en': 'Child', 'ar': 'الطفل'},
  'rel_other':           {'en': 'Other', 'ar': 'أخرى'},

  // ── Day-of-week abbreviations ──────────────────────────────────────────────
  'day_mon':             {'en': 'Mon', 'ar': 'ن'},
  'day_tue':             {'en': 'Tue', 'ar': 'ث'},
  'day_wed':             {'en': 'Wed', 'ar': 'ر'},
  'day_thu':             {'en': 'Thu', 'ar': 'خ'},
  'day_fri':             {'en': 'Fri', 'ar': 'ج'},
  'day_sat':             {'en': 'Sat', 'ar': 'س'},
  'day_sun':             {'en': 'Sun', 'ar': 'ح'},

  // ── Phase 3: Home screen (screen 4) ────────────────────────────────────────
  'home_next_dose':      {'en': 'Next dose', 'ar': 'الجرعة التالية'},
  'home_morning_med':    {'en': 'MORNING MEDICINE', 'ar': 'دواء الصباح'},
  'home_afternoon_med':  {'en': 'AFTERNOON MEDICINE', 'ar': 'دواء الظهيرة'},
  'home_evening_med':    {'en': 'EVENING MEDICINE', 'ar': 'دواء المساء'},
  'home_todays_doses':   {'en': "Today's doses", 'ar': 'جرعات اليوم'},
  'home_doses_progress': {'en': '{taken} of {total}', 'ar': '{taken} من {total}'},
  'home_all_done':       {'en': 'All doses completed for today!', 'ar': 'تم إكمال جميع جرعات اليوم!'},
  'home_expires_in_days':{'en': '{name} expires in {days} days', 'ar': 'تنتهي صلاحية {name} خلال {days} أيام'},
  'home_running_low_title': {'en': 'Medicine running low', 'ar': 'الدواء على وشك النفاد'},
  'home_running_low_body':  {'en': '{name} has only {count} pills left', 'ar': 'تبقّى {count} حبة فقط من {name}'},
  'home_sim_reminder':   {'en': 'Simulate reminder', 'ar': 'محاكاة التذكير'},
  'home_sim_lockscreen': {'en': 'Simulate lock-screen notification', 'ar': 'محاكاة إشعار القفل'},
  'home_tablet_single':  {'en': '1 tablet', 'ar': 'حبة واحدة'},
  'home_tablet_plural':  {'en': '{count} tablets', 'ar': '{count} حبات'},

  // ── Phase 3: Add / Edit medicine (screen 5) ────────────────────────────────
  'add_med_banner':      {'en': 'Write what your doctor or pharmacist told you.', 'ar': 'اكتب ما أخبرك به الطبيب أو الصيدلاني.'},
  'add_med_photo_title': {'en': 'Add medicine photo', 'ar': 'إضافة صورة الدواء'},
  'add_med_photo_sub':   {'en': 'It helps you recognise it', 'ar': 'تساعدك على التعرّف عليه'},
  'add_med_photo_added': {'en': 'Medicine photo attached', 'ar': 'تم إرفاق صورة الدواء'},
  'add_med_name_err':    {'en': 'Please enter the medicine name', 'ar': 'يرجى إدخال اسم الدواء'},
  'add_med_dose_err':    {'en': 'Please enter the dose', 'ar': 'يرجى إدخال الجرعة'},
  'add_med_times_err':   {'en': 'Please add at least one time', 'ar': 'يرجى إضافة وقت واحد على الأقل'},
  'add_med_pills_err':   {'en': 'Please enter a valid number of pills', 'ar': 'يرجى إدخال عدد صحيح للحبوب'},
  'add_med_select_date': {'en': 'Select expiry date', 'ar': 'اختر تاريخ الانتهاء'},

  // ── Phase 3: Medicine details (screen 6) ───────────────────────────────────
  'detail_title':        {'en': 'Medicine details', 'ar': 'تفاصيل الدواء'},
  'detail_for_profile':  {'en': 'For {name}', 'ar': 'لـ {name}'},
  'detail_daily_med':    {'en': 'DAILY MEDICINE', 'ar': 'دواء يومي'},
  'detail_everyday':     {'en': 'Every day', 'ar': 'كل يوم'},
  'detail_last_7_days':  {'en': 'Last 7 days', 'ar': 'آخر 7 أيام'},
  'detail_taken_of_total': {'en': '{taken} of {total} taken', 'ar': 'تم تناول {taken} من {total}'},
  'detail_edit_btn':     {'en': 'Edit medicine', 'ar': 'تعديل الدواء'},
  'detail_delete_btn':   {'en': 'Delete', 'ar': 'حذف'},
  'detail_delete_title': {'en': 'Delete medicine?', 'ar': 'حذف الدواء؟'},
  'detail_delete_msg':   {'en': 'Are you sure you want to delete {name}?', 'ar': 'هل أنت متأكد من حذف {name}؟'},

  // ── Phase 3: Reminder (screen 7) ───────────────────────────────────────────
  'reminder_for_profile':{'en': 'For: {name}', 'ar': 'لـ: {name}'},
  'reminder_its_time':   {'en': "It's time for your medicine", 'ar': 'حان وقت تناول دوائك'},
  'reminder_taken_btn':  {'en': 'Taken', 'ar': 'تم التناول'},
  'reminder_listen_btn': {'en': 'Listen', 'ar': 'استماع'},
  'reminder_listen_msg': {'en': 'Reading the reminder aloud...', 'ar': 'جارٍ قراءة التذكير بصوت عالٍ...'},

  // ── Phase 3: Notification lock screen (screen 8) ───────────────────────────
  'notif_swipe_unlock':  {'en': 'Swipe up to unlock', 'ar': 'اسحب للأعلى لفتح القفل'},
  'notif_now':           {'en': 'now', 'ar': 'الآن'},
  'notif_header_for':    {'en': 'Medicine reminder - For {name}', 'ar': 'تذكير بالدواء - لـ {name}'},
  'notif_take_tablet':   {'en': 'Take {count} tablet now', 'ar': 'تناول {count} حبة الآن'},
  'notif_mock_date':     {'en': 'Tuesday, 14 May', 'ar': 'الثلاثاء، 14 مايو'},

  // ── Phase 4: Daily check-in (screen 10) ────────────────────────────────────
  'checkin_today_label': {'en': 'TODAY - {date}', 'ar': 'اليوم - {date}'},
  'checkin_mood_very_bad': {'en': 'Very bad', 'ar': 'سيئ جداً'},
  'checkin_mood_bad':    {'en': 'Bad', 'ar': 'سيئ'},
  'checkin_mood_okay':   {'en': 'Okay', 'ar': 'لا بأس'},
  'checkin_mood_good':   {'en': 'Good', 'ar': 'جيد'},
  'checkin_mood_great':  {'en': 'Great', 'ar': 'ممتاز'},
  'checkin_sym_tired':   {'en': 'Tired', 'ar': 'تعب'},
  'checkin_sym_dizzy':   {'en': 'Dizzy', 'ar': 'دوخة'},
  'checkin_sym_pain':    {'en': 'Pain', 'ar': 'ألم'},
  'checkin_sym_nausea':  {'en': 'Nausea', 'ar': 'غثيان'},
  'checkin_sym_other':   {'en': '+ Other', 'ar': '+ أخرى'},
  'checkin_other_dialog_title': {'en': 'Add symptom', 'ar': 'إضافة عرض'},
  'checkin_other_hint':  {'en': 'Type a symptom', 'ar': 'اكتب العرض'},
  'checkin_measurement': {'en': 'Measurement', 'ar': 'القياس'},
  'checkin_glucose_helper': {'en': 'Enter the number shown on your meter.', 'ar': 'أدخل الرقم الظاهر على جهاز القياس.'},
  'checkin_glucose_err': {'en': 'Enter a number between 20 and 600', 'ar': 'أدخل رقماً بين 20 و 600'},
  'checkin_notes_hint':  {'en': 'Anything you want to remember?', 'ar': 'هل هناك شيء تريد تذكّره؟'},

  // ── Phase 4: History (screen 11) ───────────────────────────────────────────
  'history_records_for': {'en': "{name}'s RECORDS", 'ar': 'سجلات {name}'},
  'history_7_days':      {'en': '7 days', 'ar': '7 أيام'},
  'history_30_days':     {'en': '30 days', 'ar': '30 يوماً'},
  'history_3_months':    {'en': '3 months', 'ar': '3 أشهر'},
  'history_doses_taken_summary': {'en': '{taken} of {total} doses taken', 'ar': 'تم تناول {taken} من {total} جرعة'},
  'history_calendar_title': {'en': 'Medicine calendar', 'ar': 'تقويم الأدوية'},
  'history_no_dose':     {'en': 'No dose', 'ar': 'لا جرعة'},
  'history_glucose_title': {'en': 'Blood glucose', 'ar': 'سكر الدم'},
  'history_glucose_unit': {'en': 'mg/dL', 'ar': 'ملغ/ديسيليتر'},
  'history_glucose_empty': {'en': 'No blood glucose readings in this period.', 'ar': 'لا توجد قراءات لسكر الدم في هذه الفترة.'},

  // ── Phase 4: Export record (screen 12) ─────────────────────────────────────
  'export_question':     {'en': 'Create a PDF record?', 'ar': 'إنشاء سجل PDF؟'},
  'export_subtitle':     {'en': 'Check what will be included before you export.', 'ar': 'تحقق مما سيتم تضمينه قبل التصدير.'},
  'export_profile_label':{'en': 'Profile', 'ar': 'الملف'},
  'export_data_label':   {'en': 'Data included', 'ar': 'البيانات المشمولة'},
  'export_data_value':   {'en': 'Doses, check-ins and measurements', 'ar': 'الجرعات، تسجيلات الحال والقياسات'},
  'export_privacy_note': {'en': 'The PDF contains private health information.', 'ar': 'يحتوي ملف PDF على معلومات صحية خاصة.'},
  'export_create_btn':   {'en': 'Create PDF', 'ar': 'إنشاء PDF'},
  'export_success_title':{'en': 'PDF record created', 'ar': 'تم إنشاء سجل PDF'},
  'export_success_body': {'en': 'Your health record is ready to share.', 'ar': 'سجلك الصحي جاهز للمشاركة.'},

  // ── Phase 5: Profiles (screen 9) ───────────────────────────────────────────
  'profiles_who_caring': {'en': 'WHO ARE YOU CARING FOR?', 'ar': 'عمّن تهتم؟'},
  'profiles_my_mother':  {'en': 'My mother', 'ar': 'والدتي'},
  'profiles_my_father':  {'en': 'My father', 'ar': 'والدي'},
  'profiles_my_child':   {'en': 'My child', 'ar': 'طفلي'},
  'profiles_me_label':   {'en': 'Me', 'ar': 'أنا'},
  'profiles_other_label':{'en': 'Family member', 'ar': 'أحد أفراد العائلة'},
  'profiles_privacy_row':{'en': 'Privacy', 'ar': 'الخصوصية'},
  'profiles_privacy_value': {'en': 'Offline', 'ar': 'دون إنترنت'},
  'profiles_assistant_sub': {'en': 'Safety information', 'ar': 'معلومات السلامة'},
  'profiles_consent_title': {'en': 'I have permission to help {name}', 'ar': 'لدي إذن بمساعدة {name}'},
  'profiles_consent_body':  {'en': '{name} agreed that I can manage their reminders.', 'ar': 'وافق {name} على أن أدير تذكيراته.'},
  'profiles_footer_note':   {'en': 'Dawini stores your records and reminds you. It does not give medical advice.', 'ar': 'يحفظ دواءِني سجلاتك ويذكّرك بمواعيدها. لا يقدم استشارات طبية.'},

  // ── Phase 5: Assistant (screen 13) ─────────────────────────────────────────
  'assistant_app_title': {'en': 'Dawini assistant', 'ar': 'مساعد دواءِني'},
  'assistant_subtitle':  {'en': 'Safety information', 'ar': 'معلومات السلامة'},
  'assistant_greeting':  {'en': "Hello! Choose a question below. I'll share simple, trusted information.", 'ar': 'مرحباً! اختر سؤالاً أدناه وسأشاركك معلومات بسيطة وموثوقة.'},
  'assistant_choose_q':  {'en': 'CHOOSE A QUESTION', 'ar': 'اختر سؤالاً'},
  'assistant_q_missed':  {'en': 'What if I miss a dose?', 'ar': 'ماذا أفعل إذا نسيت جرعة؟'},
  'assistant_a_missed':  {'en': 'Do not double the next dose. Check the medicine label and ask your pharmacist or doctor what to do.', 'ar': 'لا تضاعف الجرعة التالية. راجع ملصق الدواء واسأل الصيدلاني أو الطبيب عمّا يجب فعله.'},
  'assistant_q_store':   {'en': 'How should I store medicines?', 'ar': 'كيف أحفظ الأدوية؟'},
  'assistant_a_store':   {'en': 'Keep medicines in a cool, dry place away from sunlight and out of reach of children, unless the label says to refrigerate.', 'ar': 'احفظ الأدوية في مكان بارد وجاف بعيداً عن أشعة الشمس ومتناول الأطفال، ما لم يذكر الملصق حفظها في الثلاجة.'},
  'assistant_q_food':    {'en': 'Can I take medicine with food?', 'ar': 'هل يمكنني تناول الدواء مع الطعام؟'},
  'assistant_a_food':    {'en': 'Some medicines work better with food and others on an empty stomach. Always check the label or ask your pharmacist.', 'ar': 'بعض الأدوية تعمل بشكل أفضل مع الطعام وأخرى على معدة فارغة. راجع الملصق دائماً أو اسأل الصيدلاني.'},
  'assistant_q_doctor':  {'en': 'When should I see a doctor?', 'ar': 'متى يجب أن أزور الطبيب؟'},
  'assistant_a_doctor':  {'en': 'Contact a doctor or pharmacist if you notice unusual side effects, feel unwell, or if symptoms do not improve.', 'ar': 'تواصل مع الطبيب أو الصيدلاني إذا لاحظت أعراضاً جانبية غير معتادة أو شعرت بتوعك أو لم تتحسن الأعراض.'},
  'assistant_disclaimer_short': {'en': 'Dawini does not give medical advice. Ask your pharmacist or doctor.', 'ar': 'دواءِني لا يقدم استشارات طبية. اسأل الصيدلاني أو الطبيب.'},

  // ── Phase 6: Teleconsultation (screens 15–22) ──────────────────────────────
  'tele_demo_banner':    {'en': 'Demo - no real payment or doctor', 'ar': 'تجريبي - لا يوجد دفع حقيقي أو طبيب حقيقي'},
  'tele_talk_doctor':    {'en': 'Talk to a real doctor', 'ar': 'تحدث مع طبيب'},
  'tele_doctors_title':  {'en': 'Doctors', 'ar': 'الأطباء'},
  'tele_search_hint':    {'en': 'Search doctor or specialty', 'ar': 'ابحث عن طبيب أو تخصص'},
  'tele_all_spec':       {'en': 'All', 'ar': 'الكل'},
  'tele_available':      {'en': 'Available', 'ar': 'متاح'},
  'tele_offline':        {'en': 'Offline', 'ar': 'غير متصل'},
  'tele_verified':       {'en': 'Verified', 'ar': 'موثّق'},
  'tele_years_exp':      {'en': '{years} yrs exp', 'ar': '{years} سنة خبرة'},
  'tele_price_dzd':      {'en': '{price} DZD', 'ar': '{price} دج'},
  'tele_doc_profile':    {'en': 'Doctor profile', 'ar': 'ملف الطبيب'},
  'tele_languages':      {'en': 'Languages', 'ar': 'اللغات'},
  'tele_about':          {'en': 'About', 'ar': 'نبذة'},
  'tele_start_consult':  {'en': 'Start consultation - {price} DZD', 'ar': 'بدء الاستشارة - {price} دج'},
  'tele_emergency_note': {'en': 'Doctors give general guidance. In an emergency call your local emergency number.', 'ar': 'يقدم الأطباء إرشادات عامة. في حالات الطوارئ اتصل برقم الطوارئ المحلي.'},
  'tele_pay_title':      {'en': 'Simulated payment', 'ar': 'دفع تجريبي'},
  'tele_pay_subtitle':   {'en': 'Simulated payment - no real money', 'ar': 'دفع تجريبي - لا أموال حقيقية'},
  'tele_card_holder':    {'en': 'Cardholder name (test)', 'ar': 'اسم حامل البطاقة (تجريبي)'},
  'tele_card_number':    {'en': 'Test card number', 'ar': 'رقم بطاقة تجريبي'},
  'tele_card_expiry':    {'en': 'Expiry (MM/YY)', 'ar': 'الانتهاء'},
  'tele_card_cvv':       {'en': 'CVV (test)', 'ar': 'رمز الأمان'},
  'tele_consent_share':  {'en': 'I agree to share my messages with this doctor. Messages are no longer stored only on my phone.', 'ar': 'أوافق على مشاركة رسائلي مع هذا الطبيب. لم تعد الرسائل محفوظة على هاتفي فقط.'},
  'tele_pay_btn':        {'en': 'Pay {price} DZD', 'ar': 'ادفع {price} دج'},
  'tele_pay_success':    {'en': 'Simulated payment successful!', 'ar': 'تم الدفع التجريبي بنجاح!'},
  'tele_open_chat':      {'en': 'Open chat', 'ar': 'فتح المحادثة'},
  'tele_chat_hint':      {'en': 'Write a message…', 'ar': 'اكتب رسالة…'},
  'tele_close_consult':  {'en': 'Close', 'ar': 'إغلاق'},
  'tele_closed_badge':   {'en': 'Closed', 'ar': 'مغلقة'},
  'tele_active_badge':   {'en': 'Active', 'ar': 'نشطة'},
  'tele_my_consults':    {'en': 'My consultations', 'ar': 'استشاراتي'},
  'tele_no_consults':    {'en': 'No consultations yet.', 'ar': 'لا توجد استشارات بعد.'},
  'welcome_i_am_doctor': {'en': 'I am a doctor', 'ar': 'أنا طبيب'},
  'welcome_doctor_sub':  {'en': 'Sign in to view patient consultations', 'ar': 'سجّل الدخول لعرض استشارات المرضى'},
  'doc_login_title':     {'en': 'Doctor sign in', 'ar': 'دخول الطبيب'},
  'doc_license_label':   {'en': 'Medical license number', 'ar': 'رقم الترخيص الطبي'},
  'doc_code_label':      {'en': 'Verification code', 'ar': 'رمز التحقق'},
  'doc_verify_btn':      {'en': 'Verify and sign in', 'ar': 'تحقق وسجّل الدخول'},
  'doc_demo_creds':      {'en': 'Demo: DZ-DOC-1001 / 123456', 'ar': 'تجريبي: DZ-DOC-1001 / 123456'},
  'doc_reg_title':       {'en': 'Registration (demo)', 'ar': 'التسجيل (تجريبي)'},
  'doc_reg_body':        {'en': 'In the real app, doctors upload their medical license for review before appearing to patients.', 'ar': 'في التطبيق الفعلي، يرفع الأطباء رخصتهم الطبية للمراجعة قبل ظهورهم للمرضى.'},
  'doc_err_invalid':     {'en': 'Invalid license number or code.', 'ar': 'رقم الترخيص أو الرمز غير صحيح.'},
  'doc_err_pending':     {'en': 'Verification pending. This account is awaiting review.', 'ar': 'التحقق قيد الانتظار. هذا الحساب بانتظار المراجعة.'},
  'doc_inbox_title':     {'en': 'Patient consultations', 'ar': 'استشارات المرضى'},
  'doc_availability':    {'en': 'Available for consultations', 'ar': 'متاح للاستشارات'},
  'doc_account_title':   {'en': 'Doctor account', 'ar': 'حساب الطبيب'},
  'doc_logout':          {'en': 'Sign out', 'ar': 'تسجيل الخروج'},
  'doc_specialty':       {'en': 'Specialty', 'ar': 'التخصص'},
  'doc_price':           {'en': 'Consultation price (DZD)', 'ar': 'سعر الاستشارة (دج)'},
  'doc_languages_label': {'en': 'Languages (comma separated)', 'ar': 'اللغات (مفصولة بفاصلة)'},
  'nav_assistant':       {'en': 'Assistant', 'ar': 'المساعد'},
};

// ── Lookup helper ──────────────────────────────────────────────────────────────

/// Returns the translated string for [key] in the given [locale].
///
/// [args] is an optional map of placeholder substitutions.
/// Example: `_translate('home_pills_left', 'en', args: {'count': '42'})`
/// → `"42 pills left"`
String _translate(String key, String locale, {Map<String, String>? args}) {
  final table = _strings[key];
  if (table == null) {
    // Return the key itself so missing strings are obvious during development.
    return '[$key]';
  }

  String result = table[locale] ?? table['en'] ?? '[$key]';

  // Substitute {placeholder} tokens.
  if (args != null) {
    for (final entry in args.entries) {
      result = result.replaceAll('{${entry.key}}', entry.value);
    }
  }

  return result;
}

// ── BuildContext extension ─────────────────────────────────────────────────────

/// Adds `.tr(key)` and `.trArgs(key, args)` to every [BuildContext].
extension AppLocalizations on BuildContext {
  /// Returns the UI string for [key] in the active locale.
  String tr(String key) {
    final locale = Provider.of<AppState>(this, listen: false).locale;
    return _translate(key, locale.languageCode);
  }

  /// Like [tr] but with named-argument substitution.
  ///
  /// Example: `context.trArgs('notif_body', {'name': 'Metformin', 'dose': '500 mg'})`
  String trArgs(String key, Map<String, String> args) {
    final locale = Provider.of<AppState>(this, listen: false).locale;
    return _translate(key, locale.languageCode, args: args);
  }
}
