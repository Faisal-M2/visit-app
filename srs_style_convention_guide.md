# SRS Document Style & Convention Guide

Use this guide when asking an AI coding/IDE agent to generate an SRS document similar in style, structure, and conventions to the provided reference document: `SDA_RFP.pdf`.

The target output should feel like a formal Arabic SRS / framework analysis document for a mobile application, with clear sections, numbered functional requirements, non-functional requirements, process appendices, and UI screen appendices.

---

## 1. Main Purpose of the Document

The document should describe the system from a business and user-requirements perspective. It should not be written like code documentation. It should explain:

- What the application is.
- Who the users are.
- What each user can do.
- What system qualities are required.
- What main user flows exist.
- What the main UI screens should contain.

The style is close to a **Software Requirements Specification (SRS)** mixed with a **framework analysis / product requirements document**.

---

## 2. Language and Tone

### Required language style

Write the document in **formal Arabic** unless the requester specifically asks for English.

Use clear, direct Arabic sentences. Avoid casual wording.

Preferred phrases:

- `يمكن للمستخدم ...`
- `يمكن للسائح ...`
- `يمكن للإدارة ...`
- `يمكن للشركة ...`
- `سيتم عرض ...`
- `سيتم إضافة ...`
- `يلزم موافقة الإدارة ...`
- `إذا كان ... سيتم ...`

Avoid overly technical implementation language unless the section is about integrations or non-functional requirements.

### Tone

The tone should be:

- Formal.
- Requirement-focused.
- Neutral and objective.
- Simple enough for non-technical stakeholders.
- Detailed enough for developers/designers to understand expected behavior.

---

## 3. Document Structure Convention

The SRS should follow this order:

```md
# تحليل إطار العمل لتطبيق [اسم الجهة / اسم التطبيق]

## الفهرس

## عن الجهة

## رسالة الجهة

## قيم الجهة

## الأهداف

## مصطلحات

## نطاق العمل

## المتطلبات الوظيفية

## المتطلبات الغير وظيفية

## ملحق I
### خطوات بعض المتطلبات الوظيفية

## ملحق II
### واجهات المستخدم الأساسية في التطبيق
```

If the project does not have an official organization, replace `عن الجهة`, `رسالة الجهة`, and `قيم الجهة` with:

```md
## عن المشروع
## رؤية المشروع
## أهداف المشروع
```

---

## 4. Cover Page Convention

The cover page should be very simple.

Use this style:

```md
# تحليل إطار العمل لتطبيق [اسم الجهة أو المشروع]

## "[اسم التطبيق]"
```

Example:

```md
# تحليل إطار العمل لتطبيق منصة سياحية

## "اكتشف المدينة"
```

Do not add long paragraphs on the cover page.

---

## 5. Table of Contents Convention

Create a short table of contents with the main sections only.

Example:

```md
## الفهرس

| القسم | الصفحة |
|---|---:|
| عن الجهة | 3 |
| رسالة الجهة | 3 |
| قيم الجهة | 3 |
| الأهداف | 4 |
| مصطلحات | 5 |
| نطاق العمل | 6 |
| المتطلبات الوظيفية | 7 |
| المتطلبات الغير وظيفية | 12 |
| ملحق I | 14 |
| ملحق II | 20 |
```

For Markdown-only output, page numbers can be removed or replaced with `-`.

---

## 6. Introductory Sections Convention

### 6.1 About Section

Explain the organization or project briefly.

Use 1–2 short paragraphs.

```md
## عن الجهة

[نبذة مختصرة عن الجهة، سبب وجودها، ودورها العام المرتبط بالمشروع.]
```

### 6.2 Mission Section

Use a short mission statement.

```md
## رسالة الجهة

[رسالة الجهة أو رسالة المشروع بصياغة رسمية ومختصرة.]
```

### 6.3 Values Section

List values as short label + explanation.

```md
## قيم الجهة

تعمل [اسم الجهة] في إطار قيم تؤمن بها لتحقيق رؤيتها ورسالتها:

- **الالتزام:** [شرح مختصر].
- **الموثوقية:** [شرح مختصر].
- **المرونة:** [شرح مختصر].
- **الإبداع:** [شرح مختصر].
```

---

## 7. Objectives Section Convention

The objectives section should explain the product goal in simple business language.

Use this pattern:

1. One paragraph explaining why the app exists.
2. One paragraph explaining what users can achieve.
3. A short bullet list of the most important project goals.

Template:

```md
## الأهداف

يهدف تطبيق [اسم التطبيق] إلى [الهدف العام] عن طريق تقديم منصة تفاعلية تتيح [وصف مختصر للقيمة الأساسية].

يمكن للمستخدمين [وصف ما يستطيع المستخدمون القيام به]، كما يمكنهم [ميزة مهمة أخرى].

ومن أهم أهداف المشروع:

- تطوير نظام آمن بتصميم مرن قابل للتطوير مستقبلاً.
- تطوير تطبيق متوفر على نظامي iOS و Android لتسهيل الوصول إليه من قبل المستخدمين.
- توفير تجربة استخدام واضحة وسهلة تدعم اللغة العربية واللغة الإنجليزية.
```

---

## 8. Terms / Definitions Convention

Create a table that defines user roles and important terms.

The reference style defines the user type first, then explains what that user can do.

Template:

```md
## مصطلحات

يوضح الجدول التالي بعض المسميات التي سيتم ذكرها لاحقاً، وتعريف كل مصطلح:

| المصطلح | التعريف |
|---|---|
| المستخدم | الشخص الذي يستخدم التطبيق للاستفادة من الخدمات المتاحة. |
| [الدور الأول] | [تعريف الدور والصلاحيات الأساسية]. |
| [الدور الثاني] | [تعريف الدور والصلاحيات الأساسية]. |
| الإدارة | مستخدمو لوحة التحكم والمسؤولون عن إدارة محتوى التطبيق والطلبات. |
```

Rules:

- Define each role before using it heavily in requirements.
- Keep definitions short.
- Mention inherited permissions when needed, e.g. `وله جميع صلاحيات المستخدم العادي`.

---

## 9. Scope Section Convention

The scope should define what the project includes at a high level.

Template:

```md
## نطاق العمل

نطاق العمل الخاص بالمشروع سيتضمن تحليل وتصميم وتنفيذ وتطوير وضمان وصيانة النظام، ويشمل المتطلبات الوظيفية، وهي الوظائف والمميزات التي سيقدمها التطبيق لكل من [الأدوار الرئيسية].

بالإضافة إلى المتطلبات الغير وظيفية، وهي الخصائص العامة للتطبيق مثل: أنظمة التشغيل الداعمة للتطبيق، اللغات المستخدمة، أمن المعلومات، التصميم، والتكامل مع الأنظمة الخارجية.
```

Do not include detailed implementation tasks in this section.

---

## 10. Functional Requirements Convention

### 10.1 Main writing pattern

Functional requirements should be written as numbered user capabilities.

Use this pattern:

```md
## المتطلبات الوظيفية

1. يمكن للمستخدم التسجيل في التطبيق.
2. يمكن للمستخدم تسجيل الدخول إلى التطبيق.
3. يمكن للمستخدم عرض [العنصر].
4. يمكن للمستخدم اختيار [العنصر].
5. يمكن للمستخدم البحث عن [العنصر].
```

In Arabic PDF-like formatting, the reference uses:

```md
.1 يمكن للمستخدم التسجيل كسائح.
.2 يمكن للمستخدم التسجيل كمرشد سياحي.
.2.1 يتم تمييز المرشد السياحي في طريقة العرض في التطبيق.
```

For Markdown, use normal numbering unless PDF formatting is required:

```md
1. يمكن للمستخدم التسجيل كسائح.
2. يمكن للمستخدم التسجيل كمرشد سياحي.
   1. يتم تمييز المرشد السياحي في طريقة العرض في التطبيق.
```

### 10.2 Requirement hierarchy

Use sub-numbering for details, conditions, and system responses.

Example:

```md
15. يمكن للمستخدم تحديد اهتماماته من المسارات المتاحة.
    1. سيصل للمستخدم إشعار في حال إضافة فعالية أو معلم في هذا المسار.
```

Example with approval:

```md
3. يمكن للمستخدم التسجيل كشركة.
    1. يلزم موافقة الإدارة على معلومات الشركة المسجلة لاستكمال عملية التسجيل.
```

Example with status conditions:

```md
22. يمكن للمستخدم عرض حالة المعلم السياحي.
    1. إذا كان المعلم السياحي متاحاً للزيارة، ستظهر حالته "مفتوح".
    2. إذا كان المعلم السياحي غير متاح للزيارة، ستظهر حالته "مغلق".
```

### 10.3 Requirement ordering

Functional requirements should usually be ordered like this:

1. Registration and login.
2. Language selection.
3. City or main category selection.
4. Search and browsing.
5. Map/list display.
6. Filtering and sorting.
7. Detail pages.
8. Favorites / likes / ratings.
9. Comments, photos, and reporting.
10. Profile management.
11. Plans / itineraries / custom user content.
12. Requests that require admin approval.
13. Company or business features.
14. Payments or purchases.
15. Settings, terms, about page, and logout.

### 10.4 Functional requirement rules

Each requirement should be:

- Atomic: one action per requirement.
- Written from the user perspective.
- Clear about the actor: `المستخدم`, `السائح`, `المرشد`, `الشركة`, `الإدارة`.
- Clear about the object: event, place, plan, comment, image, request, etc.
- Free from code-level details.

Avoid vague requirements like:

```md
- النظام يجب أن يكون جيداً.
```

Prefer:

```md
- يمكن للمستخدم تصفية قائمة الفعاليات حسب الأقرب زماناً.
```

---

## 11. Non-Functional Requirements Convention

The non-functional requirements section should be shorter than the functional requirements section.

Use numbered quality categories, then bullets under each category.

Template:

```md
## المتطلبات الغير وظيفية

1. **التوفر**
   - سيكون النظام متوفراً 24 ساعة / 7 أيام.

2. **الأداء**
   - سيتم تحقيق متطلبات النظام وتقليل نسبة حدوث الأخطاء.
   - يجب أن تكون الاستجابة مناسبة للاستخدام اليومي للتطبيق.

3. **نظام التشغيل**
   - التطبيق سيدعم نظام iOS.
   - التطبيق سيدعم نظام Android.

4. **اللغة**
   - التطبيق سيدعم اللغة العربية.
   - التطبيق سيدعم اللغة الإنجليزية.

5. **أمن المعلومات**
   - سيتم نقل المعلومات إلى خادم النظام بشكل آمن دون أي تغييرات في المعلومات.
   - سيتم تشفير وحماية بيانات المستخدمين الخاصة التي تهدد خصوصيتهم.

6. **التصميم**
   - واجهات التطبيق ستكون مصممة بشكل تفاعلي يتيح للمستخدم سهولة الوصول إلى وظائف التطبيق.
   - ستدعم واجهات التطبيق اتجاه اللغة العربية من اليمين إلى اليسار، واللغة الإنجليزية من اليسار إلى اليمين.
   - تصميم الواجهات سيعكس الهوية المميزة للتطبيق.

7. **التكامل**
   - سيتم ربط التطبيق مع [الخدمة الخارجية الأولى].
   - سيتم ربط التطبيق مع [بوابة الدفع].
   - سيتم ربط التطبيق مع [خدمة الخرائط].
   - سيتم ربط التطبيق مع [منصة التحليل].

8. **المرونة**
   - تصميم النظام سيكون قابلاً لأي تطوير بما يتناسب مع الاحتياجات المستقبلية.

9. **الصيانة**
   - خلال فترة التطوير سيتم فحص النظام والتأكد من عدم وجود أخطاء.
   - سيتم عمل الترقيات اللازمة للصيانة.
```

Rules:

- Keep NFRs grouped by quality attribute.
- Use future tense: `سيتم`, `سيكون`, `سيدعم`.
- Mention integrations in a simple list.
- Mention RTL/LTR support when the app is bilingual.

---

## 12. Appendix I: Functional Flow Convention

Appendix I should describe high-level steps for selected functional requirements.

Start with this intro:

```md
## ملحق I

في هذا الملحق سيتم عرض صورة عامة عن خطوات بعض المتطلبات الوظيفية:
```

Each flow should use Roman numerals and a clear title:

```md
### I. البحث عن [عنصر]

1. يمكن للمستخدم البحث عن [عنصر] عن طريق الضغط على مربع البحث في الصفحة الرئيسية.
2. في صفحة البحث يمكن للمستخدم إدخال اسم [العنصر] في مربع البحث.
3. إذا كانت هناك نتائج للبحث سيتم عرض النتائج مصنفة في قوائم:
   1. [القائمة الأولى].
   2. [القائمة الثانية].
   3. الكل.

الصورة - 1 - توضح خطوات البحث عن [العنصر].

![الصورة -1- البحث عن عنصر](images/flow-search.png)
```

### Flow writing rules

- Describe the steps from user action to system response.
- Include conditionals using `إذا`.
- Use nested numbering for details.
- Add an image placeholder for a flowchart.
- Caption each image using the format `الصورة - رقم - توضح ...`.

Common flow examples:

- Search flow.
- Filter flow.
- Add comment flow.
- Select language flow.
- Add plan flow.
- Submit request for admin approval.

---

## 13. Appendix II: UI Screen Convention

Appendix II should describe the main UI screens in the application.

Start with this intro:

```md
## ملحق II

في هذا الملحق سيتم عرض صورة عامة عن واجهات المستخدم الأساسية في التطبيق:
```

Each UI screen should follow this pattern:

```md
### I. [اسم الشاشة]

1. يمكن للمستخدم عرض [معلومة أو عنصر في الشاشة].
2. يمكن للمستخدم الضغط على [زر / عنصر] لتنفيذ [إجراء].
3. يمكن للمستخدم عرض قائمة [عناصر].
   1. يمكن للمستخدم عرض صورة [العنصر].
   2. يمكن للمستخدم عرض اسم [العنصر].
   3. يمكن للمستخدم الضغط على [العنصر] لعرض صفحة التفاصيل.

الصورة - [رقم] - توضح شاشة [اسم الشاشة].

![صورة -[رقم]- [اسم الشاشة]](images/screen-name.png)
```

### UI screen writing rules

For each screen, describe:

- What the user can see.
- What information is displayed.
- What buttons or actions are available.
- What happens when the user clicks an item.
- Any special state, such as favorite selected, open/closed, public/private, approved/pending.
- The image/screenshot placeholder and caption.

Do not describe the exact code, widgets, components, or database structure in the UI appendix.

---

## 14. Image and Caption Convention

Use a caption before or after every image.

Preferred Arabic caption format:

```md
الصورة - 7 - توضح الصفحة الرئيسية عند اختيار [مثال].

![صورة -7- الشاشة الرئيسية](images/home-screen.png)
```

For flowcharts:

```md
الصورة - 1 - توضح خطوات البحث عن [عنصر].

![صورة -1- البحث عن عنصر](images/search-flow.png)
```

For UI screens:

```md
الصورة - 20 - توضح شاشة تفاصيل [العنصر].

![صورة -20- عرض تفاصيل العنصر](images/details-screen.png)
```

If screenshots are not available, write:

```md
> ملاحظة: يتم إضافة صورة الواجهة هنا لاحقاً.
```

---

## 15. Numbering Convention

The reference uses strong numbering throughout the document.

Use these conventions:

### Main sections

Use Markdown headings:

```md
## المتطلبات الوظيفية
## المتطلبات الغير وظيفية
## ملحق I
## ملحق II
```

### Functional requirements

Use ordered numbers:

```md
1. يمكن للمستخدم ...
2. يمكن للمستخدم ...
   1. سيتم ...
```

### Appendix flows and screens

Use Roman numerals:

```md
### I. شاشة البداية
### II. الصفحة الرئيسية
### III. خريطة العناصر
```

### Images

Use sequential image numbers across appendices:

```md
الصورة - 1 - ...
الصورة - 2 - ...
الصورة - 3 - ...
```

---

## 16. Recommended AI Agent Prompt

Paste this prompt into the IDE AI agent when you want it to generate a similar SRS:

```txt
You are generating an Arabic SRS / framework analysis document similar in style and structure to the provided reference document.

Follow these rules:

1. Write in formal Arabic.
2. Use the structure: cover title, table of contents, about/project overview, mission/vision if available, values if available, objectives, terms, scope, functional requirements, non-functional requirements, Appendix I for functional flows, and Appendix II for UI screens.
3. Write functional requirements as numbered capabilities using phrases like:
   - يمكن للمستخدم ...
   - يمكن لـ[الدور] ...
   - سيتم ...
   - إذا كان ... سيتم ...
4. Use sub-numbering for conditions, details, and system responses.
5. Define user roles in a table before the requirements section.
6. Group non-functional requirements under categories such as availability, performance, operating systems, language, security, design, integration, flexibility, and maintenance.
7. In Appendix I, describe selected user flows step-by-step and add image placeholders with Arabic captions.
8. In Appendix II, describe the main UI screens. For each screen, list what the user can see, what actions are available, and what happens when the user clicks important items. Add screenshot placeholders with Arabic captions.
9. Do not write code. Do not include database schemas unless explicitly requested.
10. Keep the wording formal, clear, and requirement-focused.

Generate the SRS for this project:
[PASTE PROJECT DESCRIPTION HERE]

Use these user roles:
[PASTE USER ROLES HERE]

Use these main features:
[PASTE FEATURES HERE]

Use these main screens:
[PASTE SCREENS HERE]
```

---

## 17. Mini Template for New SRS Documents

```md
# تحليل إطار العمل لتطبيق [اسم المشروع]

## "[اسم التطبيق]"

---

## الفهرس

| القسم | الصفحة |
|---|---:|
| عن المشروع | - |
| الأهداف | - |
| مصطلحات | - |
| نطاق العمل | - |
| المتطلبات الوظيفية | - |
| المتطلبات الغير وظيفية | - |
| ملحق I | - |
| ملحق II | - |

---

## عن المشروع

[نبذة مختصرة عن المشروع.]

---

## الأهداف

يهدف تطبيق [اسم التطبيق] إلى [الهدف العام] عن طريق تقديم [وصف مختصر للمنصة أو الخدمة].

ومن أهم أهداف المشروع:

- [هدف 1].
- [هدف 2].
- [هدف 3].

---

## مصطلحات

| المصطلح | التعريف |
|---|---|
| المستخدم | [تعريف المستخدم]. |
| الإدارة | مستخدمو لوحة التحكم والمسؤولون عن إدارة النظام. |

---

## نطاق العمل

نطاق العمل الخاص بالمشروع سيتضمن تحليل وتصميم وتنفيذ وتطوير وضمان وصيانة النظام، ويشمل المتطلبات الوظيفية والغير وظيفية للتطبيق.

---

## المتطلبات الوظيفية

1. يمكن للمستخدم [إجراء].
2. يمكن للمستخدم [إجراء].
   1. سيتم [تفصيل أو شرط].
3. يمكن للإدارة [إجراء].

---

## المتطلبات الغير وظيفية

1. **التوفر**
   - سيكون النظام متوفراً [مدة التوفر].

2. **الأداء**
   - سيتم تحقيق متطلبات النظام وتقليل نسبة حدوث الأخطاء.

3. **نظام التشغيل**
   - التطبيق سيدعم نظام iOS.
   - التطبيق سيدعم نظام Android.

4. **اللغة**
   - التطبيق سيدعم اللغة العربية.
   - التطبيق سيدعم اللغة الإنجليزية.

5. **أمن المعلومات**
   - سيتم نقل المعلومات إلى خادم النظام بشكل آمن.
   - سيتم تشفير وحماية بيانات المستخدمين الخاصة.

6. **التصميم**
   - واجهات التطبيق ستكون سهلة الاستخدام وتدعم اتجاه اللغة العربية والإنجليزية.

7. **التكامل**
   - سيتم ربط التطبيق مع [الخدمات الخارجية].

8. **المرونة**
   - تصميم النظام سيكون قابلاً للتطوير مستقبلاً.

9. **الصيانة**
   - سيتم فحص النظام وعمل الترقيات اللازمة للصيانة.

---

## ملحق I

في هذا الملحق سيتم عرض صورة عامة عن خطوات بعض المتطلبات الوظيفية:

### I. [اسم العملية]

1. يمكن للمستخدم [الخطوة الأولى].
2. يمكن للمستخدم [الخطوة الثانية].
3. إذا كان [شرط]، سيتم [نتيجة].

الصورة - 1 - توضح خطوات [اسم العملية].

![صورة -1- [اسم العملية]](images/flow-1.png)

---

## ملحق II

في هذا الملحق سيتم عرض صورة عامة عن واجهات المستخدم الأساسية في التطبيق:

### I. [اسم الشاشة]

1. يمكن للمستخدم عرض [عنصر].
2. يمكن للمستخدم الضغط على [عنصر] لتنفيذ [إجراء].
3. يمكن للمستخدم عرض قائمة [عناصر].
   1. يمكن للمستخدم عرض اسم [العنصر].
   2. يمكن للمستخدم عرض صورة [العنصر].
   3. يمكن للمستخدم الضغط على [العنصر] لعرض صفحة التفاصيل.

الصورة - 2 - توضح شاشة [اسم الشاشة].

![صورة -2- [اسم الشاشة]](images/screen-1.png)
```

---

## 18. Final Checklist for the AI Agent

Before returning the generated SRS, check that:

- The document is written in formal Arabic.
- User roles are defined in a terminology table.
- Functional requirements are numbered and atomic.
- Sub-requirements are used for conditions and details.
- Non-functional requirements are grouped by category.
- Appendix I includes functional flows.
- Appendix II includes UI screen descriptions.
- Every flow or screen has a caption and image placeholder.
- The document avoids code-level implementation details.
- The wording consistently uses `يمكن للمستخدم`, `يمكن لـ[الدور]`, and `سيتم`.
