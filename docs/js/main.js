/* ==========================================================================
   Triply landing page — behaviour and bilingual copy
   --------------------------------------------------------------------------
   1. Copy: one object holds every string, English and Arabic.
   2. Language: EN is the default, Arabic switches to RTL and persists.
   3. Motion: reveals, counters, parallax, tilt, typing, progress, menu.
   -------------------------------------------------------------------------- */

"use strict";

/* Change this one constant if the APK moves to a different release page. */
const APK_URL = "https://github.com/SWE-khaled/triply_app/releases/latest";

/* Every visible string, keyed by the data-i18n attribute used in index.html. */
const TXT = {
  "meta.title": [
    "Triply — Egypt travel marketplace with verified local guides",
    "تريبلي — سوق سفر في مصر مع مرشدين موثّقين"
  ],
  "meta.desc": [
    "Triply connects tourists with administrator-verified tour guides across Egypt. Discover places, chat before booking, book private or public trips, and pay in EGP. Built with Flutter and Firebase.",
    "تربط تريبلي السائحين بمرشدين سياحيين موثّقين من إدارة المنصة في مصر. اكتشف الأماكن، وتحدّث قبل الحجز، واحجز رحلات خاصة أو عامة، وادفع بالجنيه المصري. مبني بتقنيات Flutter وFirebase."
  ],

  "a11y.skip": ["Skip to content", "انتقل إلى المحتوى"],
  "a11y.menu": ["Menu", "القائمة"],
  "a11y.langSwitch": ["Switch to Arabic", "التبديل إلى الإنجليزية"],
  "a11y.themeDark": ["Switch to dark mode", "التبديل إلى الوضع الداكن"],
  "a11y.themeLight": ["Switch to light mode", "التبديل إلى الوضع الفاتح"],

  "nav.features": ["Features", "المزايا"],
  "nav.how": ["How it works", "كيف يعمل"],
  "nav.guides": ["For guides", "للمرشدين"],
  "nav.tech": ["Tech", "التقنية"],
  "nav.download": ["Download", "التحميل"],
  "nav.get": ["Get the app", "حمّل التطبيق"],

  "hero.eyebrow": ["Egypt-first travel marketplace", "سوق للسفر في مصر أولاً"],
  "hero.title1": ["See Egypt with", "شاهد مصر مع"],
  "hero.title2": ["a guide you can trust.", "مرشد يمكنك الوثوق به."],
  "hero.lede": [
    "Triply connects tourists with local guides whose government ID and tour-guide license were reviewed and approved by the platform's administrators. Discover places, ask questions before you commit, book a private tour or join a public trip, and pay in Egyptian pounds.",
    "تربط تريبلي السائحين بمرشدين محليين راجع مديرو المنصّة بطاقة هويتهم ورخصة الإرشاد السياحي ووافقوا عليها. اكتشف الأماكن، واسأل قبل الحجز، واختر جولة خاصة أو انضم إلى رحلة عامة، وادفع بالجنيه المصري."
  ],
  "hero.cta1": ["Get the app", "حمّل التطبيق"],
  "hero.cta2": ["See how it works", "كيف يعمل"],
  "hero.chip1": ["Administrator-verified guides", "مرشدون موثّقون من الإدارة"],
  "hero.chip2": ["Chat before you book", "تحدّث قبل الحجز"],
  "hero.chip3": ["Prices in EGP · test-mode payments", "الأسعار بالجنيه · مدفوعات تجريبية"],

  "facts.roles": ["roles in one app — tourists, guides, admins", "أدوار في تطبيق واحد — سائحون ومرشدون ومديرون"],
  "facts.fee": ["service fee added at checkout, paid by the tourist", "رسوم خدمة تُضاف عند الدفع على السائح"],
  "facts.stories": ["until a community story disappears", "حتى تختفي قصة المجتمع"],
  "facts.day": ["counted as one full-day booking", "تُحتسب يوماً كاملاً للحجز"],

  "float.verifyTitle": ["Guide approved", "المرشد معتمد"],
  "float.verifyText": ["ID and license reviewed", "تمت مراجعة الهوية والرخصة"],
  "float.chat1": ["Is the sunset slot free?", "هل موعد الغروب متاح؟"],
  "float.chat2": ["Yes — I can meet you at 5 pm.", "نعم — أستطيع مقابلتك الخامسة مساءً."],
  "float.chatCaption": ["Real-time chat, before booking", "محادثة فورية قبل الحجز"],
  "float.pinTitle": ["Cairo · Giza", "القاهرة · الجيزة"],
  "float.pinText": ["Places on the map", "أماكن على الخريطة"],

  "mock.where": ["Where to?", "إلى أين؟"],
  "mock.place": ["Cairo, Egypt", "القاهرة، مصر"],
  "mock.search": ["Search places, trips, guides", "ابحث عن أماكن ورحلات ومرشدين"],
  "mock.chip1": ["All", "الكل"],
  "mock.chip2": ["Pyramids", "الأهرامات"],
  "mock.chip3": ["Nile", "النيل"],
  "mock.chip4": ["Old Cairo", "القاهرة القديمة"],
  "mock.approved": ["Approved guide", "مرشد معتمد"],
  "mock.tripTitle": ["Giza Pyramids at golden hour", "أهرامات الجيزة وقت الغروب"],
  "mock.tripMeta": ["Private tour · 4 hours · 2 travelers", "جولة خاصة · 4 ساعات · مسافران"],
  "mock.price": ["EGP 1,050", "1,050 ج.م"],
  "mock.fee": ["incl. 5% service fee", "شامل 5% رسوم خدمة"],
  "mock.mini1": ["Nile felucca", "فلوكة في النيل"],
  "mock.mini1price": ["EGP 650", "650 ج.م"],
  "mock.mini2": ["Old Cairo walk", "جولة القاهرة القديمة"],
  "mock.mini2price": ["EGP 800", "800 ج.م"],
  "mock.explore": ["Explore", "استكشف"],
  "mock.sixPlaces": ["6 places nearby", "6 أماكن قريبة"],
  "mock.searchShort": ["Search Egypt", "ابحث في مصر"],
  "mock.lc1": ["Pyramids of Giza", "أهرامات الجيزة"],
  "mock.lc1s": ["Giza · 5 approved guides", "الجيزة · 5 مرشدين معتمدين"],
  "mock.lc2": ["Khan el-Khalili", "خان الخليلي"],
  "mock.lc2s": ["Old Cairo · 3 public trips", "القاهرة القديمة · 3 رحلات عامة"],
  "mock.public": ["Public trip", "رحلة عامة"],
  "mock.tdTitle": ["Islamic Cairo walking tour", "جولة مشي في القاهرة الإسلامية"],
  "mock.tdMeta": ["Sat · 9:00–13:00 · 4 hours", "السبت · 9:00–13:00 · 4 ساعات"],
  "mock.tdSeats": ["3 seats left", "3 مقاعد متبقية"],
  "mock.tdLang": ["English", "الإنجليزية"],
  "mock.tdGuide": ["Approved guide", "مرشد معتمد"],
  "mock.tdIncl": ["Included: entry tickets, water, licensed guide", "يشمل: تذاكر الدخول، المياه، مرشد مرخّص"],
  "mock.tdPrice": ["EGP 840", "840 ج.م"],
  "mock.tdFee": ["incl. 5% fee", "شامل 5%"],
  "mock.tdCta": ["Reserve seats", "احجز المقاعد"],
  "mock.myTrips": ["My Trips", "رحلاتي"],
  "mock.myTripsSub": ["3 bookings", "3 حجوزات"],
  "mock.upcoming": ["Upcoming", "القادمة"],
  "mock.ongoing": ["Ongoing", "الجارية"],
  "mock.completed": ["Completed", "المكتملة"],
  "mock.dec": ["Dec", "ديسمبر"],
  "mock.nov": ["Nov", "نوفمبر"],
  "mock.b1": ["Giza Pyramids at golden hour", "أهرامات الجيزة وقت الغروب"],
  "mock.b1s": ["Private · 4 hours · 2 travelers", "خاصة · 4 ساعات · مسافران"],
  "mock.confirmed": ["Confirmed", "مؤكد"],
  "mock.b2": ["Islamic Cairo walking tour", "جولة مشي في القاهرة الإسلامية"],
  "mock.b2s": ["Public · 2 seats", "عامة · مقعدان"],
  "mock.pending": ["Awaiting payment", "بانتظار الدفع"],
  "mock.b3": ["Nile felucca at sunset", "فلوكة في النيل عند الغروب"],
  "mock.b3s": ["Private · 2 hours", "خاصة · ساعتان"],
  "mock.complete": ["Completed", "مكتملة"],
  "mock.altHero": [
    "Preview of the Triply app: discovering approved guides and trips in Egypt",
    "معاينة لتطبيق تريبلي: اكتشاف المرشدين والرحلات المعتمدة في مصر"
  ],
  "mock.alt1": [
    "Triply discovery screen with a destination map, search field and trip cards",
    "شاشة الاستكشاف في تريبلي مع خريطة الوجهات وحقل البحث وبطاقات الرحلات"
  ],
  "mock.alt2": [
    "Triply trip detail screen with schedule, price, inclusions and a booking button",
    "شاشة تفاصيل الرحلة في تريبلي مع الجدول والسعر والمشمولات وزر الحجز"
  ],
  "mock.alt3": [
    "Triply My Trips screen showing upcoming and completed bookings with status labels",
    "شاشة رحلاتي في تريبلي تعرض الحجوزات القادمة والمكتملة مع حالاتها"
  ],
  "prob.eyebrow": ["Why Triply exists", "لماذا تريبلي"],
  "prob.title": ["Two gaps in Egyptian tourism. One marketplace.", "فجوتان في السياحة المصرية. سوق واحد."],
  "prob.lede": [
    "Tourists struggle to judge who to trust, and independent guides struggle to be found. Triply puts verification, discovery, booking and conversation in the same place.",
    "يجد السائح صعوبة في الحكم على من يستحق الثقة، ويجد المرشد المستقل صعوبة في أن يُعرَف. تجمع تريبلي التوثيق والاكتشاف والحجز والمحادثة في مكان واحد."
  ],
  "prob.forTourists": ["For tourists", "للسائحين"],
  "prob.forTouristsSub": ["Trust is hard to verify, and offers are scattered.", "الثقة صعبة التحقق، والعروض متفرقة."],
  "prob.p1t": ["Who is behind the offer?", "من يقف خلف العرض؟"],
  "prob.p1s": ["Many offers, few ways to check identity or licensing before paying.", "عروض كثيرة وطرق قليلة للتحقق من الهوية أو الترخيص قبل الدفع."],
  "prob.p2t": ["Discovery is fragmented", "الاكتشاف متشتت"],
  "prob.p2s": ["Destinations, activities and guides live in different places, so comparing costs time.", "الأماكن والأنشطة والمرشدون في أماكن مختلفة، ومقارنتها تستهلك الوقت."],
  "prob.p3t": ["Questions come too late", "الأسئلة تأتي متأخرة"],
  "prob.p3s": ["Informal channels leave little room to ask what is included before committing.", "القنوات غير الرسمية لا تترك مجالاً للسؤال عمّا يشمله العرض قبل الالتزام."],
  "prob.forGuides": ["For independent guides", "للمرشدين المستقلين"],
  "prob.forGuidesSub": ["Customer access depends on word of mouth.", "الوصول إلى العملاء يعتمد على التوصية الشفهية."],
  "prob.p4t": ["Unpredictable demand", "طلب غير متوقع"],
  "prob.p4s": ["Bookings come from personal contacts and referrals, not from a steady channel.", "الحجوزات تأتي من المعارف والتوصيات، لا من قناة ثابتة."],
  "prob.p5t": ["No single home", "لا مكان واحد"],
  "prob.p5s": ["A profile, trips, bookings and customer chat are spread across tools.", "الملف الشخصي والرحلات والحجوزات ومحادثة العملاء موزعة بين أدوات."],
  "prob.p6t": ["Marketing is a second job", "التسويق عمل إضافي"],
  "prob.p6s": ["Guides spend time promoting instead of guiding.", "يقضي المرشد وقتاً في الترويج بدلاً من الإرشاد."],

  "sol.title": ["How Triply answers", "كيف تجيب تريبلي"],
  "sol.a1t": ["Verification before visibility", "التوثيق قبل الظهور"],
  "sol.a1s": [
    "Government ID and tour-guide license are reviewed by an administrator. Only approved guides are shown, and only approved trips are bookable.",
    "يراجع المدير بطاقة الهوية ورخصة الإرشاد السياحي. لا يظهر إلا المرشدون المعتمدون، ولا تُحجز إلا الرحلات المعتمدة."
  ],
  "sol.a2t": ["Private or public, your choice", "خاصة أو عامة، الخيار لك"],
  "sol.a2s": [
    "Build a private experience around place, date, time and duration, or book seats on a published trip within its capacity.",
    "صمّم تجربة خاصة بالمكان والتاريخ والوقت والمدة، أو احجز مقاعد في رحلة منشورة ضمن سعتها."
  ],
  "sol.a3t": ["Talk first, book second", "تحدّث أولاً، ثم احجز"],
  "sol.a3s": [
    "Chat with an approved guide without a booking, ask what is included, and only then pay in the app.",
    "تحدث مع مرشد معتمد دون حجز، واسأل عمّا يشمله العرض، ثم ادفع داخل التطبيق."
  ],

  "aud.eyebrow": ["Who it is for", "لمن هذا"],
  "aud.title": ["Three sides of the same trip", "ثلاثة أطراف في الرحلة نفسها"],
  "aud.lede": ["Each role gets its own interface, backed by the same Firebase project and data model.", "لكل دور واجهته الخاصة، خلفها مشروع Firebase واحد ونموذج بيانات واحد."],
  "aud.t1": ["Tourists", "السائحون"],
  "aud.d1": ["Find places, compare approved guides and trips, and keep every booking in one list.", "اكتشف الأماكن، وقارن بين المرشدين والرحلات المعتمدة، واحتفظ بكل حجز في قائمة واحدة."],
  "aud.b1a": ["Search and map exploration", "البحث واستكشاف الخريطة"],
  "aud.b1b": ["Chat before booking", "تحدّث قبل الحجز"],
  "aud.b1c": ["Private and public trips", "رحلات خاصة وعامة"],
  "aud.t2": ["Tour guides", "المرشدون"],
  "aud.d2": ["Present a verified profile, publish trips, and manage bookings and earnings in one dashboard.", "اعرض ملفاً موثّقاً، وانشر رحلاتك، وأدر الحجوزات والأرباح في لوحة واحدة."],
  "aud.b2a": ["ID and license verification", "توثيق الهوية والرخصة"],
  "aud.b2b": ["Trip publishing and approval", "نشر الرحلات واعتمادها"],
  "aud.b2c": ["Bookings, travelers and earnings", "الحجوزات والمسافرون والأرباح"],
  "aud.t3": ["Administrators", "المديرون"],
  "aud.d3": ["Run the trust operations that keep the marketplace reliable, from one dashboard.", "أدر عمليات الثقة التي تُبقي السوق موثوقاً، من لوحة واحدة."],
  "aud.b3a": ["Guide and trip review queues", "قوائم مراجعة المرشدين والرحلات"],
  "aud.b3b": ["Post and report moderation", "الإشراف على المنشورات والبلاغات"],
  "aud.b3c": ["Commission and approval settings", "إعدادات العمولة ووضع الاعتماد"],

  "feat.eyebrow": ["Features", "المزايا"],
  "feat.title": ["Everything the trip needs, in one app", "كل ما تحتاجه الرحلة، في تطبيق واحد"],
  "feat.lede": ["Implemented in the current version and grouped by role, from first search to guide earnings.", "منفّذ في النسخة الحالية ومرتّب حسب الدور، من أول بحث إلى أرباح المرشد."],
  "feat.tourist": ["Tourist experience", "تجربة السائح"],
  "feat.touristSub": ["Discover, chat, book and pay — all inside the app.", "اكتشف، تحدّث، احجز، وادفع — كل ذلك داخل التطبيق."],
  "feat.touristTag": ["8 core flows", "8 مسارات أساسية"],
  "feat.guide": ["Guides get a real channel", "قناة حقيقية للمرشدين"],
  "feat.guideSub": ["A verified profile, a trip catalogue, and the bookings to go with them.", "ملف موثّق وكتالوج رحلات والحجوزات المرتبطة به."],
  "feat.guideTag": ["6 core flows", "6 مسارات أساسية"],
  "feat.admin": ["Administration with real oversight", "إدارة بإشراف حقيقي"],
  "feat.adminSub": ["Queues, decisions and settings that keep the marketplace trustworthy.", "قوائم انتظار وقرارات وإعدادات تحافظ على موثوقية السوق."],
  "feat.adminTag": ["5 core flows", "5 مسارات أساسية"],

  "f.t1": ["Destination discovery and map", "اكتشاف الوجهات والخريطة"],
  "f.t1s": ["Browse and search Egyptian destinations, explore places on a map with OpenStreetMap tiles, and open full place details.", "تصفّح وابحث في الوجهات المصرية، واستكشف الأماكن على الخريطة بخرائط OpenStreetMap، وافتح تفاصيل المكان."],
  "f.t2": ["Approved guides and trips", "مرشدون ورحلات معتمدة"],
  "f.t2s": ["Only guides approved by an administrator are visible, and only trips that passed review can be booked.", "لا يظهر إلا المرشدون المعتمدون من الإدارة، ولا تُحجز إلا الرحلات التي اجتازت المراجعة."],
  "f.t3": ["Private booking", "حجز خاص"],
  "f.t3s": ["Choose place, date, time, travelers and a duration of 2, 4 or 6 hours, or a full day counted as 8 hours.", "اختر المكان والتاريخ والوقت وعدد المسافرين ومدة 2 أو 4 أو 6 ساعات، أو يوماً كاملاً يُحتسب 8 ساعات."],
  "f.t4": ["Public trips", "رحلات عامة"],
  "f.t4s": ["Join a published trip and reserve seats within its capacity. Seats are held in a Firestore transaction so the last seat cannot be booked twice.", "انضم إلى رحلة منشورة واحجز مقاعد ضمن سعتها. تُحفظ المقاعد في معاملة Firestore فلا يُحجز المقعد الأخير مرتين."],
  "f.t5": ["In-app payment in EGP", "الدفع داخل التطبيق بالجنيه"],
  "f.t5s": ["Checkout through Paymob in test mode by Visa card or mobile wallet, with the 5% service fee shown before payment.", "ادفع عبر Paymob في الوضع التجريبي ببطاقة فيزا أو محفظة موبايل، مع إظهار رسوم الخدمة 5% قبل الدفع."],
  "f.t6": ["My Trips and cancellation", "رحلاتي والإلغاء"],
  "f.t6s": ["Follow bookings as upcoming, ongoing, completed or cancelled, and cancel a pending or confirmed booking. Seats are released.", "تابع الحجوزات كقادمة أو جارية أو مكتملة أو ملغاة، وألغِ حجزاً معلّقاً أو مؤكداً. تُحرَّر المقاعد."],
  "f.t7": ["Community posts and stories", "منشورات وقصص المجتمع"],
  "f.t7s": ["Share posts with text, images and a location, like other posts, and publish stories that disappear after 24 hours.", "شارك منشورات بنص وصور وموقع، وأعجب بمنشورات الآخرين، وانشر قصصاً تختفي بعد 24 ساعة."],
  "f.t8": ["Chat, notifications and safety", "المحادثة والإشعارات والأمان"],
  "f.t8s": ["Real-time text chat with typing indicators, read times and unread counts, in-app notifications, emergency contacts, and message reporting.", "محادثة نصية فورية بمؤشر كتابة وأوقات قراءة وعدد غير مقروء، وإشعارات داخل التطبيق، وجهات اتصال طارئة، والإبلاغ عن الرسائل."],
  "f.g1": ["Verification, with resubmission", "توثيق مع إعادة الإرسال"],
  "f.g1s": ["Upload a government ID and tour-guide license, track pending, approved or rejected status with the reason, and resubmit after a rejection.", "ارفع بطاقة الهوية ورخصة الإرشاد، وتابع حالة الطلب معلّقاً أو معتمداً أو مرفوضاً مع السبب، وأعد الإرسال بعد الرفض."],
  "f.g2": ["A complete trip builder", "منشئ رحلات متكامل"],
  "f.g2s": ["Publish title, location, schedule, price, capacity, languages, itinerary, included items, meeting point, notes and images.", "انشر العنوان والموقع والجدول والسعر والسعة واللغات والبرنامج والمشمولات ونقطة اللقاء والملاحظات والصور."],
  "f.g3": ["Review before going live", "المراجعة قبل النشر"],
  "f.g3s": ["New trips start as pending and appear to tourists after administrator approval. Editing a rejected trip sends it back for review.", "تبدأ الرحلة الجديدة معلّقة وتظهر للسائحين بعد اعتماد المدير. تعديل رحلة مرفوضة يعيدها للمراجعة."],
  "f.g4": ["Bookings and travelers", "الحجوزات والمسافرون"],
  "f.g4s": ["See the bookings made on each trip and the travelers travelling with you, filtered by status.", "اطّلع على حجوزات كل رحلة والمسافرين معك، مصفّاة حسب الحالة."],
  "f.g5": ["Dashboard and earnings", "لوحة الأرباح"],
  "f.g5s": ["Booking counters and earnings calculated from your bookings. The platform commission is handled on the guide side, separately from the 5% tourist fee.", "عدّادات الحجوزات والأرباح المحسوبة منها. عمولة المنصّة تُعالج في جانب المرشد، منفصلة عن رسوم السائح 5%."],
  "f.g6": ["Real-time chat", "محادثة فورية"],
  "f.g6s": ["Answer tourists before they book, receive booking and trip-decision notifications, and report abusive messages when needed.", "أجب السائحين قبل الحجز، واستلم إشعارات الحجوزات وقرارات الرحلات، وأبلغ عن الرسائل المسيئة عند الحاجة."],
  "f.a1": ["Live overview", "نظرة حية"],
  "f.a1s": ["Live totals for users, guides, trips and bookings, plus platform earnings calculated from commission.", "إجماليات حية للمستخدمين والمرشدين والرحلات والحجوزات، وأرباح المنصّة من العمولة."],
  "f.a2": ["Guide review and suspension", "مراجعة المرشدين وإيقافهم"],
  "f.a2s": ["Open submitted documents, approve or reject with a reason, and suspend a guide when needed. Suspended guides cannot be booked.", "افتح المستندات المرفوعة، واعتمد أو ارفض مع سبب، وأوقف مرشداً عند الحاجة. المرشد الموقوف لا يُحجز."],
  "f.a3": ["Trip applications", "طلبات الرحلات"],
  "f.a3s": ["Approve or reject submitted trips on a dedicated page, and cancel any trip from the Trips page.", "اعتمد الرحلات المقدّمة أو ارفضها في صفحة مخصصة، وألغِ أي رحلة من صفحة الرحلات."],
  "f.a4": ["Users, bookings and posts", "المستخدمون والحجوزات والمنشورات"],
  "f.a4s": ["Set tourist accounts active or suspended, update any booking status, and remove community posts that break the rules.", "حدّد حالة حسابات السائحين نشطة أو موقوفة، وحدّث حالة أي حجز، وأزل منشورات المجتمع المخالفة."],
  "f.a5": ["Reports and app settings", "البلاغات وإعدادات التطبيق"],
  "f.a5s": ["Resolve or dismiss reported messages with a note, and set the platform commission percentage and approval mode.", "احسم البلاغات مع ملاحظة أو تجاهلها، وحدّد نسبة عمولة المنصّة ووضع الاعتماد."],
  "chat.eyebrow": ["Real-time chat", "محادثة فورية"],
  "chat.title": ["Ask before you commit", "اسأل قبل أن تلتزم"],
  "chat.lede": [
    "A conversation does not need a booking. Open a chat with any approved, active guide, ask what is included, and decide afterwards.",
    "المحادثة لا تحتاج حجزاً. افتح محادثة مع أي مرشد معتمد ونشط، واسأل عمّا يشمله العرض، ثم قرّر."
  ],
  "chat.b1": ["Messages arrive instantly, with typing indicators and read times.", "تصل الرسائل فوراً، مع مؤشر كتابة وأوقات قراءة."],
  "chat.b2": ["Unread counters and an unread-only filter keep the list usable.", "عدّادات غير المقروء ومرشّح «غير المقروء فقط» يحافظان على ترتيب القائمة."],
  "chat.b3": ["Send text only, and edit or delete your own message within 24 hours.", "الرسائل نصية فقط، ويمكنك تعديل رسالتك أو حذفها خلال 24 ساعة."],
  "chat.b4": ["Conversations are readable only by the two participants — administrators cannot open private chats.", "لا يقرأ المحادثة إلا طرفاها — ولا يستطيع المديرون فتح المحادثات الخاصة."],
  "chat.note": ["Message reporting and administrator review are live. Permanently restricting a conversation after a confirmed violation is still in progress.", "الإبلاغ عن الرسائل ومراجعة الإدارة متاحان الآن. تقييد المحادثة نهائياً بعد إثبات المخالفة قيد التنفيذ."],
  "chat.guideName": ["Mahmoud", "محمود"],
  "chat.guideMeta": ["Licensed guide · Giza", "مرشد مرخّص · الجيزة"],
  "chat.approved": ["Approved", "معتمد"],
  "chat.today": ["Today", "اليوم"],
  "chat.m1": ["Hi Sophie! The sunset slot on Friday is still free.", "أهلاً صوفي! موعد الغروب يوم الجمعة ما زال متاحاً."],
  "chat.m2": ["Does the price include hotel pickup?", "هل السعر يشمل التوصيل من الفندق؟"],
  "chat.m3": ["Yes — pickup from your hotel in Cairo is included.", "نعم — التوصيل من فندقك في القاهرة مشمول."],
  "chat.m4": ["Perfect, see you at 5 pm.", "تمام، أراك الخامسة مساءً."],
  "chat.edited": ["edited", "معدّلة"],
  "chat.typing": ["Mahmoud is typing…", "محمود يكتب…"],
  "chat.input": ["Write a message", "اكتب رسالة"],
  "chat.tag1": ["Typing", "كتابة"],
  "chat.tag2": ["Read time", "وقت القراءة"],
  "chat.tag3": ["Report", "إبلاغ"],
  "chat.alt": [
    "Example Triply conversation with an approved guide, showing messages, an edited label and a typing indicator",
    "مثال لمحادثة في تريبلي مع مرشد معتمد تعرض رسائل وعلامة تعديل ومؤشر كتابة"
  ],

  "how.eyebrow": ["How it works", "كيف يعمل"],
  "how.title": ["Two journeys, four steps each", "رحلتان، أربع خطوات لكل منهما"],
  "how.lede": ["From the first search to a confirmed booking — and from license upload to paid bookings.", "من أول بحث إلى حجز مؤكد — ومن رفع الرخصة إلى حجوزات مدفوعة."],
  "how.tourist": ["For tourists", "للسائحين"],
  "how.touristSub": ["From discovery to a confirmed trip.", "من الاكتشاف إلى رحلة مؤكدة."],
  "how.t1t": ["Create your account", "أنشئ حسابك"],
  "how.t1s": ["Sign up with email and password or Google, and add emergency contacts to your profile.", "سجّل بالبريد وكلمة المرور أو بحساب Google، وأضف جهات اتصال طارئة إلى ملفك."],
  "how.t2t": ["Explore Egypt", "استكشف مصر"],
  "how.t2s": ["Search destinations, browse the map, and compare approved guides and trips.", "ابحث في الوجهات، وتصفّح الخريطة، وقارن بين المرشدين والرحلات المعتمدة."],
  "how.t3t": ["Chat, then book", "تحدّث ثم احجز"],
  "how.t3s": ["Ask the guide what is included, then configure a private experience or reserve seats on a public trip.", "اسأل المرشد عمّا يشمله العرض، ثم صمّم تجربة خاصة أو احجز مقاعد في رحلة عامة."],
  "how.t4t": ["Pay and go", "ادفع وانطلق"],
  "how.t4s": ["Pay in EGP through Paymob test mode. A booking starts as pending with a 30-minute payment window and confirms when payment succeeds.", "ادفع بالجنيه عبر Paymob في الوضع التجريبي. يبدأ الحجز معلّقاً بمهلة دفع 30 دقيقة ويُؤكد عند نجاح الدفع."],
  "how.guide": ["For guides", "للمرشدين"],
  "how.guideSub": ["From verification to paid bookings.", "من التوثيق إلى حجوزات مدفوعة."],
  "how.g1t": ["Register and submit documents", "سجّل وأرسل مستنداتك"],
  "how.g1s": ["Sign up with your name, phone, license number and languages, then upload your government ID and tour-guide license.", "سجّل بالاسم والهاتف ورقم الرخصة واللغات، ثم ارفع بطاقة الهوية ورخصة الإرشاد السياحي."],
  "how.g2t": ["Get verified", "احصل على التوثيق"],
  "how.g2s": ["An administrator reviews your application. Follow the status, read a rejection reason, and resubmit if needed.", "يراجع المدير طلبك. تابع الحالة، واقرأ سبب الرفض، وأعد الإرسال عند الحاجة."],
  "how.g3t": ["Publish a trip", "انشر رحلة"],
  "how.g3s": ["Add the schedule, price, capacity, itinerary, inclusions and images. Your trip goes live after approval.", "أضف الجدول والسعر والسعة والبرنامج والمشمولات والصور. تُنشر رحلتك بعد الاعتماد."],
  "how.g4t": ["Manage bookings and earnings", "أدر الحجوزات والأرباح"],
  "how.g4s": ["See travelers, track earnings, reply to tourists in real time, and get notified about bookings and trip decisions.", "اطّلع على المسافرين، وتابع الأرباح، وأجب السائحين فوراً، واستلم إشعارات الحجوزات وقرارات الرحلات."],
  "how.note": [
    "Honest detail: in this version a private booking is confirmed when payment succeeds, without guide acceptance or an availability check. Cancelling a paid booking records a refund as owed; automatic refunds and guide payouts are planned.",
    "تفصيل صريح: في هذه النسخة يُؤكد الحجز الخاص عند نجاح الدفع، دون قبول المرشد أو التحقق من توفره. إلغاء حجز مدفوع يسجّل المبلغ المسترد كمستحق؛ الاسترداد التلقائي وتحويل أرباح المرشد مخطط لهما."
  ],

  "trust.eyebrow": ["Trust and safety", "الثقة والأمان"],
  "trust.title": ["Trust is a chain of small checks", "الثقة سلسلة فحوصات صغيرة"],
  "trust.lede": ["Triply does not ask tourists to take a guide's word for it. Verification, approval and moderation are part of the product, not an afterthought.", "لا تطلب تريبلي من السائح أن يثق بكلمة مرشد. التوثيق والاعتماد والإشراف جزء من المنتج، لا إضافة لاحقة."],
  "trust.i1t": ["Documents, reviewed by a person", "مستندات يراجعها إنسان"],
  "trust.i1s": ["Government ID and tour-guide license are uploaded and reviewed by an administrator, who approves or rejects with a reason.", "تُرفع بطاقة الهوية ورخصة الإرشاد السياحي ويراجعها مدير، فيعتمد أو يرفض مع ذكر السبب."],
  "trust.i2t": ["Only approved is visible", "لا يظهر إلا المعتمد"],
  "trust.i2s": ["Unapproved guides are not shown to tourists, and trips stay hidden until they pass review.", "لا يظهر المرشدون غير المعتمدين للسائحين، وتبقى الرحلات مخفية حتى تجتاز المراجعة."],
  "trust.i3t": ["Private by design", "الخصوصية بالتصميم"],
  "trust.i3s": ["Conversations are readable only by their two participants. Administrators cannot open private chats.", "لا يقرأ المحادثات إلا طرفاها. لا يستطيع المديرون فتح المحادثات الخاصة."],
  "trust.i4t": ["Reporting with reasons", "إبلاغ مع أسباب"],
  "trust.i4s": ["Report a message for spam, harassment, inappropriate content or another reason, with an optional note. Reports are reviewed and marked resolved or dismissed.", "أبلغ عن رسالة بسبب الإزعاج أو التحرش أو المحتوى غير اللائق أو سبب آخر، مع ملاحظة اختيارية. تُراجع البلاغات وتُحسم أو تُتجاهل."],
  "trust.quote": ["“Verification is a trust signal, not a guarantee. Read the trip details and ask questions in chat before you book.”", "«التوثيق إشارة ثقة وليس ضماناً. اقرأ تفاصيل الرحلة واسأل في المحادثة قبل الحجز.»"],
  "trust.quoteBy": ["Triply trust model", "نموذج الثقة في تريبلي"],
  "trust.badge": ["Approved", "معتمد"],
  "trust.badgeSub": ["ID + license reviewed", "تمت مراجعة الهوية والرخصة"],
  "trust.c1": ["Approved trips", "رحلات معتمدة"],
  "trust.c2": ["Private chats", "محادثات خاصة"],
  "trust.c3": ["Stories expire in 24h", "القصص تختفي بعد 24 ساعة"],

  "screens.eyebrow": ["Inside the app", "داخل التطبيق"],
  "screens.title": ["A calm interface for a busy trip", "واجهة هادئة لرحلة مزدحمة"],
  "screens.lede": ["Discovery, trip details and My Trips are built around one question: what do I need to decide right now?", "الاكتشاف وتفاصيل الرحلة ورحلاتي مبنية حول سؤال واحد: ما الذي أحتاجه لقراري الآن؟"],
  "screens.c1": ["Discover places and approved guides", "اكتشف الأماكن والمرشدين المعتمدين"],
  "screens.c2": ["Compare details before booking", "قارن التفاصيل قبل الحجز"],
  "screens.c3": ["Every booking in one list", "كل حجز في قائمة واحدة"],
  "screens.alt1": ["Triply home screen showing destinations and verified local guides in Egypt", "الشاشة الرئيسية في تريبلي تعرض الوجهات والمرشدين المحليين الموثّقين في مصر"],
  "screens.alt2": ["Triply trip details screen showing schedule, price, and booking options", "شاشة تفاصيل الرحلة في تريبلي تعرض الموعد والسعر وخيارات الحجز"],
  "screens.alt3": ["Triply My Trips screen showing booked trips and their status", "شاشة رحلاتي في تريبلي تعرض الرحلات المحجوزة وحالتها"],
  "road.eyebrow": ["Vision and roadmap", "الرؤية وخارطة الطريق"],
  "road.title": ["Start with a guide. Grow to the whole trip.", "ابدأ بمرشد. ثم ارتقِ إلى الرحلة كاملة."],
  "road.lede": ["The long-term goal is the complete experience in Egypt: from the moment a tourist arrives at the hotel to the last day of the stay.", "الهدف بعيد المدى هو التجربة الكاملة في مصر: من لحظة وصول السائح إلى الفندق حتى آخر يوم في رحلته."],
  "road.now": ["Available now", "متاح الآن"],
  "road.nowSub": ["Working in the current version", "يعمل في النسخة الحالية"],
  "road.n1": ["Email and Google sign-in for tourists", "تسجيل بالبريد وحساب Google للسائحين"],
  "road.n2": ["Guide verification with resubmission", "توثيق المرشدين مع إعادة الإرسال"],
  "road.n3": ["Trip publishing with administrator approval", "نشر الرحلات باعتماد الإدارة"],
  "road.n4": ["Private and public bookings", "حجوزات خاصة وعامة"],
  "road.n5": ["Paymob test-mode checkout", "الدفع عبر Paymob في الوضع التجريبي"],
  "road.n6": ["Real-time chat, typing and read times", "محادثة فورية مع مؤشر كتابة وأوقات قراءة"],
  "road.n7": ["Community posts and 24-hour stories", "منشورات المجتمع وقصص 24 ساعة"],
  "road.n8": ["Admin dashboard, reports and settings", "لوحة الإدارة والبلاغات والإعدادات"],
  "road.next": ["Coming soon", "قريباً"],
  "road.nextSub": ["Planned or in progress", "مخطط أو قيد التنفيذ"],
  "road.f1": ["Live payments, guide payout and automatic refunds", "مدفوعات مباشرة وتحويل أرباح المرشد والاسترداد التلقائي"],
  "road.f2": ["Automatic push for new posts, trips and messages", "إشعارات تلقائية للمنشورات والرحلات والرسائل الجديدة"],
  "road.f3": ["Permanent chat restriction after a confirmed report", "تقييد دائم للمحادثة بعد إثبات المخالفة"],
  "road.f4": ["Tourism company accounts", "حسابات شركات السياحة"],
  "road.f5": ["Hotel listing and booking", "قوائم وحجز الفنادق"],
  "road.f6": ["Reviews and ratings", "التقييمات والمراجعات"],
  "road.planned": ["Planned", "مخطط"],
  "road.inProgress": ["In progress", "قيد التنفيذ"],
  "road.note": ["There are no reviews or ratings in this version, so this page does not show any star scores. Payments run in test mode, so no real money moves.", "لا توجد تقييمات أو مراجعات في هذه النسخة، لذلك لا تعرض الصفحة أي نجوم. المدفوعات تعمل في الوضع التجريبي، فلا تنتقل أموال حقيقية."],

  "tech.eyebrow": ["Under the hood", "تحت الغطاء"],
  "tech.title": ["Flutter on the front, Firebase underneath", "Flutter في الواجهة وFirebase في القاعدة"],
  "tech.lede": ["One codebase for Android, iOS and web, with Firestore security rules protecting data by role and ownership.", "قاعدة كود واحدة لأندرويد وiOS والويب، مع قواعد أمان Firestore تحمي البيانات حسب الدور والملكية."],
  "tech.g1": ["Application", "التطبيق"],
  "tech.g2": ["Data and identity", "البيانات والهوية"],
  "tech.g3": ["Integrations", "التكاملات"],
  "tech.f1": ["Dart files in the app", "ملف Dart في التطبيق"],
  "tech.f2": ["automated test files", "ملفات اختبار آلية"],
  "tech.f3": ["Firestore collections, plus 3 sub-collections", "مجموعات Firestore، إضافة إلى 3 مجموعات فرعية"],
  "team.eyebrow": ["The people behind Triply", "من يقف خلف تريبلي"],
  "team.title": ["Built by a DEPI team", "بُني بواسطة فريق DEPI"],
  "team.lede": ["An internship project within the Digital Egypt Pioneers Initiative (DEPI) of the Ministry of Communications and Information Technology, delivered with the training partner eYouth.", "مشروع تدريبي ضمن مبادرة رواد مصر الرقمية (DEPI) بوزارة الاتصالات وتكنولوجيا المعلومات، بالتعاون مع الشريك التدريبي eYouth."],
  "team.leader": ["Team Leader", "قائد الفريق"],
  "team.designer": ["UI/UX Designer", "مصممة تجربة وواجهة المستخدم"],
  "team.member": ["Triply team", "فريق تريبلي"],
  "team.instructor": ["Program instructor", "مدرّب البرنامج"],

  "dl.eyebrow": ["Get Triply", "احصل على تريبلي"],
  "dl.title": ["Take Triply with you", "خذ تريبلي معك"],
  "dl.lede": ["Install the Android build from GitHub releases, or open the repository and read how it was built.", "ثبّت نسخة أندرويد من إصدارات GitHub، أو افتح المستودع واقرأ كيف بُني."],
  "dl.k1": ["Android build", "نسخة أندرويد"],
  "dl.apkTitle": ["Install the Triply app", "ثبّت تطبيق تريبلي"],
  "dl.apkText": ["Download the latest APK from the project's GitHub releases. Everything runs on Firebase; payments inside the app use Paymob in test mode, so no real money moves.", "حمّل أحدث APK من إصدارات المشروع على GitHub. كل شيء يعمل على Firebase؛ والمدفوعات داخل التطبيق تستخدم Paymob في الوضع التجريبي، فلا تنتقل أموال حقيقية."],
  "dl.apkCta": ["Download the APK", "حمّل APK"],
  "dl.apkFine": ["Android · latest release · test-mode payments", "أندرويد · أحدث إصدار · مدفوعات تجريبية"],
  "dl.k2": ["Source code", "الكود المصدري"],
  "dl.codeTitle": ["Read how it is built", "اقرأ كيف بُني"],
  "dl.codeText": ["Flutter and Dart, Cubit with MVVM, Firestore security rules, Cloudinary uploads, Paymob checkout and automated tests — the full repository is public.", "Flutter وDart، وCubit مع MVVM، وقواعد أمان Firestore، ورفع Cloudinary، ودفع Paymob واختبارات آلية — المستودع كامل ومتاح."],
  "dl.codeCta": ["View on GitHub", "عرض على GitHub"],
  "dl.figma": ["Design system", "نظام التصميم"],
  "dl.codeFine": ["Public repository · Figma design source available", "مستودع عام · مصدر تصميم Figma متاح"],

  "foot.tag": ["An Egypt-first marketplace for tourists, local guides and the administrators who keep it trustworthy.", "سوق مصري أولاً للسائحين والمرشدين المحليين والمديرين الذين يحافظون على موثوقيته."],
  "foot.made": ["Made in Egypt", "صُنع في مصر"],
  "foot.explore": ["Explore", "استكشف"],
  "foot.project": ["Project", "المشروع"],
  "foot.trust": ["Trust and safety", "الثقة والأمان"],
  "foot.roadmap": ["Roadmap", "خارطة الطريق"],
  "foot.get": ["Get the app", "احصل على التطبيق"],
  "foot.releases": ["Latest release", "أحدث إصدار"],
  "foot.figma": ["Figma design system", "نظام تصميم Figma"],
  "foot.team": ["Team", "الفريق"],
  "foot.rights": ["All rights reserved.", "جميع الحقوق محفوظة."],
  "foot.fine": ["A DEPI internship project delivered with eYouth. Payments run in Paymob test mode.", "مشروع تدريبي ضمن DEPI بالتعاون مع eYouth. المدفوعات تعمل في وضع Paymob التجريبي."],
  "foot.top": ["Back to top", "إلى الأعلى"]
};

/* --------------------------------------------------------------------------
   Helpers
   -------------------------------------------------------------------------- */
const doc = document;
const root = doc.documentElement;
const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)");
const finePointer = window.matchMedia("(hover: hover) and (pointer: fine)");
const clamp = (value, min, max) => Math.min(max, Math.max(min, value));
const motionOK = () => !reduceMotion.matches;

/* Mark the page as script-enabled so the CSS can hide reveal elements before
   the first paint. index.html sets this inline as well; kept here as a backup. */
root.classList.add("js");
window.__triplyReady = true;

/* --------------------------------------------------------------------------
   Bilingual copy: EN is the default, AR switches direction and persists.
   -------------------------------------------------------------------------- */
const LANG_KEY = "triply:lang";
const langToggle = doc.getElementById("lang-toggle");
const langLabel = doc.getElementById("lang-label");
let lang = "en";

function copy(key) {
  const pair = TXT[key];
  return pair ? pair[lang === "ar" ? 1 : 0] : "";
}

function applyLanguage(next, persist) {
  lang = next === "ar" ? "ar" : "en";
  root.lang = lang;
  root.dir = lang === "ar" ? "rtl" : "ltr";

  doc.querySelectorAll("[data-i18n]").forEach((el) => {
    const pair = TXT[el.dataset.i18n];
    if (pair) el.textContent = pair[lang === "ar" ? 1 : 0];
  });

  doc.querySelectorAll("[data-i18n-aria]").forEach((el) => {
    const pair = TXT[el.dataset.i18nAria];
    if (pair) el.setAttribute("aria-label", pair[lang === "ar" ? 1 : 0]);
  });

  doc.querySelectorAll("[data-i18n-alt]").forEach((el) => {
    const pair = TXT[el.dataset.i18nAlt];
    if (pair) el.setAttribute("alt", pair[lang === "ar" ? 1 : 0]);
  });

  doc.title = copy("meta.title");
  const metaDesc = doc.querySelector('meta[name="description"]');
  if (metaDesc) metaDesc.setAttribute("content", copy("meta.desc"));

  if (langLabel) langLabel.textContent = lang === "ar" ? "English" : "العربية";
  if (langToggle) langToggle.lang = lang === "ar" ? "en" : "ar";
  refreshThemeLabel();

  if (persist) {
    try {
      localStorage.setItem(LANG_KEY, lang);
    } catch (error) {
      /* Storage can be blocked in private modes; the toggle still works. */
    }
  }
}

/* --------------------------------------------------------------------------
   Light / dark theme: the first value is set by a tiny script in <head>.
   -------------------------------------------------------------------------- */
const THEME_KEY = "triply:theme";
const themeToggle = doc.getElementById("theme-toggle");

function currentTheme() {
  return root.getAttribute("data-theme") === "dark" ? "dark" : "light";
}

function refreshThemeLabel() {
  if (!themeToggle) return;
  const dark = currentTheme() === "dark";
  themeToggle.setAttribute("aria-pressed", String(dark));
  themeToggle.setAttribute("aria-label", copy(dark ? "a11y.themeLight" : "a11y.themeDark"));
}

function applyTheme(next, persist) {
  const theme = next === "dark" ? "dark" : "light";
  root.setAttribute("data-theme", theme);
  doc.querySelectorAll('meta[name="theme-color"]').forEach((meta) => {
    meta.removeAttribute("media");
    meta.setAttribute("content", theme === "dark" ? "#0B252C" : "#0E5261");
  });
  refreshThemeLabel();
  if (persist) {
    try {
      localStorage.setItem(THEME_KEY, theme);
    } catch (error) {
      /* Storage can be blocked in private modes; the toggle still works. */
    }
  }
}

if (themeToggle) {
  themeToggle.addEventListener("click", () => {
    const reduce = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (!reduce) {
      root.classList.add("theme-anim");
      window.setTimeout(() => root.classList.remove("theme-anim"), 350);
    }
    applyTheme(currentTheme() === "dark" ? "light" : "dark", true);
  });
}

let savedLang = "en";
try {
  savedLang = localStorage.getItem(LANG_KEY) === "ar" ? "ar" : "en";
} catch (error) {
  savedLang = "en";
}
applyLanguage(savedLang, false);

if (langToggle) {
  langToggle.addEventListener("click", () => {
    applyLanguage(lang === "ar" ? "en" : "ar", true);
  });
}

/* --------------------------------------------------------------------------
   APK link: defined once at the top of this file, applied to every release link.
   -------------------------------------------------------------------------- */
doc
  .querySelectorAll(
    'a[href="https://github.com/SWE-khaled/triply_app/releases/latest"]'
  )
  .forEach((link) => {
    link.href = APK_URL;
  });

/* --------------------------------------------------------------------------
   Header, mobile navigation and scroll progress
   -------------------------------------------------------------------------- */
const header = doc.querySelector(".site-header");
const nav = doc.getElementById("site-nav");
const menuBtn = doc.getElementById("menu-btn");
const progress = doc.getElementById("progress");

function setMenu(open) {
  if (!header || !menuBtn) return;
  header.classList.toggle("is-open", open);
  menuBtn.setAttribute("aria-expanded", String(open));
  doc.body.classList.toggle("nav-open", open);
}

if (menuBtn) {
  menuBtn.addEventListener("click", () => {
    setMenu(!header.classList.contains("is-open"));
  });
}

if (nav) {
  nav.addEventListener("click", (event) => {
    if (event.target.closest("a")) setMenu(false);
  });
}

doc.addEventListener("keydown", (event) => {
  if (event.key === "Escape" && header && header.classList.contains("is-open")) {
    setMenu(false);
    menuBtn.focus();
  }
});

doc.addEventListener("pointerdown", (event) => {
  if (
    header &&
    header.classList.contains("is-open") &&
    !header.contains(event.target)
  ) {
    setMenu(false);
  }
});

const desktopQuery = window.matchMedia("(min-width: 1024px)");
const closeOnDesktop = (event) => {
  if (event.matches) setMenu(false);
};
if (desktopQuery.addEventListener) {
  desktopQuery.addEventListener("change", closeOnDesktop);
} else {
  desktopQuery.addListener(closeOnDesktop);
}

/* Parallax elements are measured once; recalculated after load and resizes. */
const parallaxItems = Array.from(doc.querySelectorAll("[data-parallax]")).map(
  (el) => ({
    el,
    factor: parseFloat(el.dataset.parallax) || 0,
    base: 0,
    isPhone: el.classList.contains("hero__phone"),
  })
);

function measureParallax() {
  const y = window.scrollY || window.pageYOffset;
  parallaxItems.forEach((item) => {
    item.base = item.el.getBoundingClientRect().top + y;
  });
}

function runParallax() {
  if (!motionOK() || !parallaxItems.length) return;
  const y = window.scrollY || window.pageYOffset;
  const center = y + window.innerHeight / 2;
  parallaxItems.forEach((item) => {
    const offset = clamp((item.base - center) * item.factor, -70, 70);
    if (item.isPhone) {
      item.el.style.setProperty("--py", offset.toFixed(1) + "px");
    } else {
      item.el.style.translate = "0 " + offset.toFixed(1) + "px";
    }
  });
}

function resetParallax() {
  parallaxItems.forEach((item) => {
    item.el.style.removeProperty("--py");
    item.el.style.removeProperty("translate");
  });
}

/* One rAF-throttled scroll handler for the header, progress bar and parallax. */
let scrollQueued = false;

function onScroll() {
  if (scrollQueued) return;
  scrollQueued = true;
  window.requestAnimationFrame(() => {
    scrollQueued = false;
    const y = window.scrollY || window.pageYOffset;
    const scrollable = doc.documentElement.scrollHeight - window.innerHeight;
    const ratio = scrollable > 0 ? clamp(y / scrollable, 0, 1) : 0;

    if (progress) progress.style.transform = "scaleX(" + ratio + ")";
    if (header) header.classList.toggle("is-scrolled", y > 12);
    runParallax();
  });
}

window.addEventListener("scroll", onScroll, { passive: true });
window.addEventListener("resize", () => {
  measureParallax();
  onScroll();
});
window.addEventListener("load", measureParallax);
measureParallax();
onScroll();

/* --------------------------------------------------------------------------
   Reveals, counters and the timeline line
   -------------------------------------------------------------------------- */
const reveals = doc.querySelectorAll(".reveal");

/* Stagger the hero copy by DOM order; the visual follows last. */
doc.querySelectorAll(".hero__copy > .reveal").forEach((el, index) => {
  el.style.setProperty("--d", String(index + 1));
});
const heroVisual = doc.querySelector(".hero__visual");
if (heroVisual) heroVisual.style.setProperty("--d", "4");

reveals.forEach((el) => {
  if (el.dataset.delay) el.style.setProperty("--d", el.dataset.delay);
});

function animateCount(el) {
  const target = parseInt(el.dataset.count, 10);
  if (!Number.isFinite(target)) return;

  if (!motionOK()) {
    el.textContent = String(target);
    return;
  }

  const duration = 1200;
  const start = performance.now();

  function frame(now) {
    const progressValue = clamp((now - start) / duration, 0, 1);
    const eased = 1 - Math.pow(1 - progressValue, 3);
    el.textContent = String(Math.round(target * eased));
    if (progressValue < 1) window.requestAnimationFrame(frame);
  }

  window.requestAnimationFrame(frame);
}

if ("IntersectionObserver" in window) {
  const revealObserver = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        entry.target.classList.add("is-visible");
        revealObserver.unobserve(entry.target);
      });
    },
    { rootMargin: "0px 0px -8% 0px", threshold: 0.12 }
  );
  reveals.forEach((el) => revealObserver.observe(el));

  const countObserver = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        animateCount(entry.target);
        countObserver.unobserve(entry.target);
      });
    },
    { threshold: 0.6 }
  );
  doc.querySelectorAll("[data-count]").forEach((el) => countObserver.observe(el));

  const timelineObserver = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        entry.target.classList.add("is-drawn");
        timelineObserver.unobserve(entry.target);
      });
    },
    { threshold: 0.2 }
  );
  doc.querySelectorAll(".timeline").forEach((el) => timelineObserver.observe(el));

  /* Pause the endless loops while their section is off screen. */
  const pauseObserver = new IntersectionObserver((entries) => {
    entries.forEach((entry) => {
      entry.target.classList.toggle("is-paused", !entry.isIntersecting);
    });
  });
  doc.querySelectorAll(".hero, .trust").forEach((section) => {
    pauseObserver.observe(section);
  });
} else {
  /* No IntersectionObserver: show everything and set final numbers. */
  reveals.forEach((el) => el.classList.add("is-visible"));
  doc.querySelectorAll("[data-count]").forEach((el) => {
    el.textContent = el.dataset.count;
  });
  doc.querySelectorAll(".timeline").forEach((el) => el.classList.add("is-drawn"));
}

/* --------------------------------------------------------------------------
   Pointer polish: tilt, magnetic buttons, ripple (fine pointers only)
   -------------------------------------------------------------------------- */
const tiltTarget = doc.querySelector("[data-tilt]");
if (tiltTarget && finePointer.matches && motionOK()) {
  const zone = tiltTarget.closest(".hero__visual") || tiltTarget;

  zone.addEventListener(
    "pointermove",
    (event) => {
      const rect = zone.getBoundingClientRect();
      const px = (event.clientX - rect.left) / rect.width - 0.5;
      const py = (event.clientY - rect.top) / rect.height - 0.5;
      tiltTarget.style.setProperty("--ry", (px * 9).toFixed(2) + "deg");
      tiltTarget.style.setProperty("--rx", (-py * 7).toFixed(2) + "deg");
    },
    { passive: true }
  );

  zone.addEventListener("pointerleave", () => {
    tiltTarget.style.setProperty("--rx", "0deg");
    tiltTarget.style.setProperty("--ry", "0deg");
  });
}

if (finePointer.matches && motionOK()) {
  doc.querySelectorAll(".btn").forEach((button) => {
    button.addEventListener(
      "pointermove",
      (event) => {
        const rect = button.getBoundingClientRect();
        const mx = ((event.clientX - rect.left) / rect.width - 0.5) * 7;
        const my = ((event.clientY - rect.top) / rect.height - 0.5) * 5;
        button.style.setProperty("--mx", mx.toFixed(1) + "px");
        button.style.setProperty("--my", my.toFixed(1) + "px");
      },
      { passive: true }
    );

    button.addEventListener("pointerleave", () => {
      button.style.setProperty("--mx", "0px");
      button.style.setProperty("--my", "0px");
    });
  });
}

doc.addEventListener("click", (event) => {
  if (!motionOK()) return;
  const button = event.target.closest(".btn");
  if (!button) return;

  const rect = button.getBoundingClientRect();
  const size = Math.max(rect.width, rect.height);
  const ripple = doc.createElement("span");
  ripple.className = "ripple";
  ripple.style.width = ripple.style.height = size + "px";
  ripple.style.left = event.clientX - rect.left - size / 2 + "px";
  ripple.style.top = event.clientY - rect.top - size / 2 + "px";
  button.appendChild(ripple);
  window.setTimeout(() => ripple.remove(), 650);
});

/* --------------------------------------------------------------------------
   Motion enhancements (native scroll) + React-Bits-inspired spotlight
   -------------------------------------------------------------------------- */
function initGsapEnhancements() {
  if (!motionOK() || !window.gsap) return;
  try {
    const g = window.gsap;
    const heroBits = [".hero__eyebrow", ".hero__title", ".hero__lede", ".hero__actions", ".hero__chips", ".hero__stats"];
    const heroEls = heroBits.map((sel) => doc.querySelector(sel)).filter(Boolean);
    if (heroEls.length) {
      g.from(heroEls, { opacity: 0, y: 20, duration: 0.7, ease: "power2.out", stagger: 0.07, clearProps: "opacity,transform" });
    }
    const heroVisual = doc.querySelector(".hero__visual");
    if (heroVisual) {
      g.from(heroVisual, { opacity: 0, y: 24, duration: 0.8, ease: "power2.out", delay: 0.1, clearProps: "opacity,transform" });
    }
  } catch (_) {
    /* keep native animations */
  }
}

// React-Bits-inspired spotlight interaction (vanilla, lightweight)
function initSpotlights() {
  if (!finePointer.matches || !motionOK()) return;
  const selector = ".feature, .role-card, .screen-card, .roadmap__card, .dl-card, .step, .team-card, .trust__panel, .price-card";
  doc.querySelectorAll(selector).forEach((card) => {
    card.classList.add("spotlight-card");
    card.addEventListener("pointermove", (event) => {
      const r = card.getBoundingClientRect();
      card.style.setProperty("--spot-x", ((event.clientX - r.left) / r.width) * 100 + "%");
      card.style.setProperty("--spot-y", ((event.clientY - r.top) / r.height) * 100 + "%");
    }, { passive: true });
  });
}

initGsapEnhancements();
initSpotlights();

/* --------------------------------------------------------------------------
   Small housekeeping
   -------------------------------------------------------------------------- */
const yearEl = doc.getElementById("year");
if (yearEl) yearEl.textContent = String(new Date().getFullYear());

doc.addEventListener("visibilitychange", () => {
  root.classList.toggle("is-paused", doc.hidden);
});

/* Keep motion preferences live when the visitor changes them mid-session. */
const onMotionChange = () => {
  if (!motionOK()) resetParallax();
  else runParallax();
};
if (reduceMotion.addEventListener) {
  reduceMotion.addEventListener("change", onMotionChange);
} else {
  reduceMotion.addListener(onMotionChange);
}