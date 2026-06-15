# Software Requirements Specification for the Visit Tourism Platform

## "Visit Sharqia"

---

## Table of Contents

| Section | Page |
|---|---:|
| Project Overview | - |
| Project Vision | - |
| Project Values | - |
| Objectives | - |
| Analysis Sources and Scope Status | - |
| Terms and Definitions | - |
| Scope of Work | - |
| Stakeholders | - |
| Functional Requirements | - |
| Non-Functional Requirements | - |
| Data and Integration Requirements | - |
| Security and Governance Requirements | - |
| Gaps and Risks | - |
| Appendix I | - |
| Appendix II | - |
| Appendix III | - |

---

## Project Overview

**Visit Sharqia** is a digital tourism platform for visitors to the Eastern Province of Saudi Arabia. The application brings together destinations, events, offers, experiences, practical travel services, tickets, and an AI concierge in one experience available on mobile and web.

The current application is the Sharqia-focused implementation of the broader Visit tourism platform vision. The current release focuses mainly on the visitor experience, while the roadmap includes service providers, partners, Visit Card discounts, media content, city quests, creator content, and analytics dashboards.

---

## Project Vision

The vision of **Visit Sharqia** is to become the local digital companion for Eastern Province visitors by helping them discover destinations and events, plan visits, book tickets, access practical travel information, and use the experience in Arabic and English.

---

## Project Values

Visit Sharqia is guided by values that support a reliable and useful tourism experience:

- **Reliability:** The platform should present organized and maintainable tourism content.
- **Accessibility:** The application should be clear and easy to use for local and international visitors.
- **Local Identity:** The experience should reflect the Eastern Province, its cities, attractions, culture, and visitor needs.
- **Security:** User accounts, payments, tickets, QR codes, and scanner operations must be protected.
- **Scalability:** The system should support future cities, regions, partners, providers, and services.
- **Bilingual Experience:** The application should support Arabic and English across core journeys.

---

## Objectives

The objective of **Visit Sharqia** is to provide an interactive tourism platform that helps visitors discover and experience the Eastern Province in a practical, integrated way.

Users can browse destinations and events, search for specific places, save favorites, view destination details, book free and paid tickets, access a ticket wallet, display QR passes, and use practical travel services.

The main project objectives are:

- Build a tourism application available on iOS, Android, and web.
- Provide an Eastern Province-focused discovery and booking experience.
- Support Arabic and English.
- Provide a digital ticket wallet with QR code display.
- Allow authorized staff to scan and validate visitor tickets.
- Integrate secure electronic payment through Moyasar.
- Provide an AI concierge surface with a production backend path.
- Support maintainable tourism content through Supabase-backed content services.
- Establish a foundation for providers, partners, commercial features, and analytics.

---

## Analysis Sources and Scope Status

This SRS was prepared from the project files available on **June 4, 2026**, including:

- `srs_style_convention_guide.md` for SRS format and structure.
- `requirements.csv`, containing 93 requirements across business, functional, data, security, operational, and non-functional areas.
- `feature_requirements_map.csv`, containing 57 mapped features.
- `user_feature_requirements_map.csv`, containing 52 user-facing features.
- `outputs/implemented_user_features_by_page.csv`, describing implemented capabilities by screen.
- `AI_CONTEXT.md` and `visit_context.md`, describing product identity, architecture, features, and roadmap.
- `APP_ISSUES.md`, describing current gaps and implementation risks.
- Flutter source files under `lib/`, Supabase files under `supabase/`, and translation assets under `assets/translations/`.

Scope status summary from the requirements data:

| Status | Count |
|---|---:|
| Implemented | 65 |
| Partially implemented | 8 |
| Gap | 4 |
| Planned | 14 |
| Available but not wired | 1 |
| Placeholder | 1 |

---

## Terms and Definitions

| Term | Definition |
|---|---|
| User | A person who uses the application to access available services. |
| Visitor | A user who browses destinations, events, tickets, and travel services in the application. |
| Guest | A user who is not signed in and can browse parts of the application, but must sign in before completing restricted flows such as booking. |
| Registered user | A user with an account who can save favorites, book tickets, view the ticket wallet, and use account features. |
| Scanner staff | An operational user with permission to scan and validate visitor ticket QR codes. |
| Service provider | A future business or tourism provider that may list services, offers, events, or products in the platform. |
| Admin | A content or operations user responsible for content, approvals, partners, reports, and governance. |
| Client | The content owner or approving party for controlled content and campaigns. |
| Partner | A commercial or tourism partner participating in offers, bookings, cards, or analytics. |
| Destination | A place, attraction, landmark, or tourism experience displayed in the application. |
| Event | A time-based activity or experience that can be displayed and may be bookable. |
| Ticket wallet | The screen that displays a user's tickets, ticket status, validity, and QR code. |
| QR code | A digital code used by visitors to present a ticket and by scanner staff to validate it. |
| Visit Card | A planned digital discount pass for offers and exclusive deals. |
| AI concierge | A chat surface that helps users with tourism questions and recommendations. |
| CMS | The content management source that provides destinations, copy, categories, promotions, and navigation. |

---

## Scope of Work

The project scope includes analysis, design, development, quality assurance, deployment, and maintenance of the Visit Sharqia application. The scope covers functional and non-functional requirements for visitors, registered users, scanner staff, admins, and future service providers.

The current application includes browsing, search, destination details, favorites, authentication, free and paid ticket booking, payment, ticket wallet, scanner staff validation, AI concierge UI, travel essentials, language support, and integrations with Supabase and Moyasar.

The future roadmap includes service provider onboarding, content approval workflows, Visit Card, Visit TV, City Quests, creator collaborations, reporting dashboards, personalization, maps, nearby discovery, and improved search.

---

## Stakeholders

| Stakeholder | Main Interest |
|---|---|
| Visitor | Discover Sharqia, find events, book tickets, view tickets, and access practical travel information. |
| Registered user | Manage account, favorites, tickets, and personalized experiences. |
| Scanner staff | Validate visitor tickets quickly and securely. |
| Content team | Manage tourism content and bilingual copy. |
| Admin | Approve content, track operations, manage partners, and monitor performance. |
| Service provider | List services, receive bookings, and participate in future offers. |
| Commercial partner | Measure engagement, manage offers, and track bookings or conversions. |
| Development team | Implement the app, integrations, security, tests, and deployment. |

---

## Functional Requirements

### A. App Startup and Global Navigation

1. The user shall be able to open Visit Sharqia and reach the main experience.
   1. Current status: implemented.
   2. Core services shall be initialized before the application is displayed.
2. The application shall be able to display a Visit Sharqia splash screen before the main experience.
   1. Current status: available but not wired as the active app entry.
   2. If enabled, the splash screen shall show the Visit Sharqia wordmark and then navigate to the main shell.
3. The user shall be able to move between main application sections through the bottom navigation bar.
   1. Current sections include Home, Favorites, Tickets, and Essentials/Profile.
   2. If the CMS does not provide a Tickets tab, the application shall add a local Tickets tab.
   3. If the CMS does not provide a Profile or Essentials tab, the application shall add a local Profile-like tab.
4. The application shall hide route keys that are not intended for bottom navigation, such as map and AI concierge routes.
   1. The AI concierge shall remain accessible from the top app bar.
5. The application may display a placeholder page for unsupported navigation route keys.
   1. Current status: implemented as a placeholder.
   2. Production content governance should prevent end users from seeing placeholder pages.
6. The application shall refresh navigation, home content, and tickets when returning from background after five minutes or more.
   1. Current status: implemented.

### B. Top App Bar, Region, and Language

7. The user shall be able to see the Visit brand mark and selected region from the top app bar.
8. The user shall be able to select a supported Eastern Province region.
   1. Supported regions include Dammam, Khobar, Dhahran, Al-Ahsa, Jubail, Qatif, Hafar Al-Batin, Ras Tanura, and Al-Khafji.
   2. Current status: implemented as local UI state.
   3. Future behavior should make region selection affect content, search, recommendations, and maps.
9. The user shall be able to open an information page for the selected city.
   1. The page shall show an overview, important places, weather, best season, and practical tips.
10. The user shall be able to switch the application language between Arabic and English.
    1. Current status: partially implemented.
    2. Navigation, home content, tickets, scanner copy, and AI concierge locale shall refresh after language selection.
    3. Remaining hardcoded strings shall be moved into localization.
11. The user shall be able to open search from the top app bar.
12. The user shall be able to open the AI concierge from the top app bar.
13. The user shall be able to open account access from the top app bar.
    1. Guests shall be directed to sign in or create an account.
    2. Signed-in users shall be directed to the account page.

### C. Home Page and Discovery Content

14. The user shall be able to view a home page that presents Visit Sharqia identity and a summary of the experience.
15. The user shall be able to browse featured destination and event cards.
    1. Tapping a supported card shall open its detail page.
16. The user shall be able to browse quick access items and seasonal groupings.
    1. Selecting a quick access item shall show related events.
17. The user shall be able to view multiple home sections including What's New, Events for You, offers, attractions, experiences, Visit Store, utility links, What's On, and social links.
    1. Current status: partially implemented.
    2. Some sections currently depend on mock or local repository content.
18. Guests shall see a sign-in or create-account call-to-action on the home page.
19. The user shall be able to view a Visit Card promotional banner.
    1. Current status: promotional surface exists.
    2. The actual Visit Card issuance and redemption flow is not implemented.
20. The user shall be able to tap "View all" and category actions on home sections.
    1. Current status: planned or placeholder for several sections.
    2. When complete, these actions shall open real listing pages for events, offers, attractions, experiences, store products, or travel utilities.
21. The user shall be able to rate the application experience from the home footer.
    1. Current status: local UI selection.
    2. Future behavior should store the rating or connect it to analytics.
22. The content team shall eventually be able to manage all home feed content through backend content management.
    1. Current status: gap.

### D. Search, Destinations, and Details

23. The user shall be able to search destinations from a full-screen search page.
    1. Search shall match destination title, subtitle, and summary.
    2. Current status: implemented.
24. The user shall be able to clear the current search text.
25. If no search results are found, the application shall display a clear empty result state.
26. The user shall be able to open destination details from a search result.
27. The application shall load destination data by locale from the content source.
    1. Current status: implemented.
    2. If the primary mobile destination source fails, the app shall attempt a fallback data path where possible.
28. The application shall reject cached destination rows with empty image URLs.
29. The application shall hydrate missing opening hours from available destination content.
    1. Current status: data hydration exists.
    2. Opening hours still need to be displayed clearly on the destination detail screen.
30. The user shall be able to view a destination or event detail page.
    1. The page shall show hero image, rating, title, description, action buttons, visit information, AI concierge hint, and booking bar.
31. The user shall be able to view additional destination information cards.
    1. These may include price, schedule, booking, experience type, duration, arrival time, age restrictions, and parking.
32. The user shall be able to open "Getting There" options.
    1. The user can open Uber.
    2. The user can open Careem.
    3. The user can open Google Maps.
33. The user shall be able to open a destination website when available.
    1. If no website is available, the system shall display appropriate feedback.
34. The user shall be able to share destination details.
35. The user shall be able to open the AI concierge from a destination detail page.

### E. Favorites and Personalization

36. The user shall be able to add a destination to favorites.
   1. Current status: implemented locally.
37. The user shall be able to remove a destination from favorites.
38. The user shall be able to view all favorite destinations from the Favorites page.
39. If no favorites exist, the application shall show an empty state.
40. If the user is a guest, the application shall show a sign-in prompt for syncing favorites.
41. Future behavior should sync favorites to the user's account rather than only storing them locally.
42. Future behavior should prevent favorites from appearing empty when favorite IDs exist but destination cache has not loaded yet.

### F. Authentication and Account

43. A guest shall be able to create an account using name, email, and password.
   1. Current status: implemented.
44. A user shall be able to sign in using email and password.
45. A user shall be able to request a password reset email.
46. A user shall be able to show or hide the password field while entering credentials.
47. A user shall be able to continue as a guest in flows that allow guest browsing.
48. If a feature requires authentication, such as booking, the user shall be required to sign in.
49. A signed-in user shall be able to view the Account page.
    1. The page shall show name, email, avatar, ticket shortcut, account settings, sign-out, and delete-account controls.
50. A signed-in user shall be able to sign out after confirming the action.
51. A signed-in user shall be able to request account deletion.
    1. Current status: partially implemented.
    2. A verified backend function is required before account deletion can be treated as complete.
52. A signed-in user shall be able to tap account settings rows such as notifications, language, help, and privacy.
    1. Current status: visible rows with placeholder handlers.
    2. Each row must be wired to a meaningful action or hidden until available.

### G. Ticket Booking and Payments

53. The user shall be able to view destination or event price from the booking bar.
54. If a guest attempts to book, the application shall require sign-in.
55. A signed-in user shall be able to create a free ticket directly.
    1. The ticket shall be associated with the selected destination or event context.
    2. The ticket title and image context shall be preserved where needed.
    3. After successful booking, the user shall be routed to the Tickets tab.
56. A signed-in user shall be able to purchase a paid ticket.
    1. The checkout page shall open with amount, currency, and ticket description.
    2. Current status: implemented.
57. The user shall be able to pay by card through Moyasar.
    1. The checkout form shall validate cardholder name, card number, expiry date, and CVC.
58. The user shall be able to complete 3D Secure verification when required by the bank.
59. The user shall be able to use Apple Pay when the platform and merchant configuration support it.
    1. Current status: partially implemented and requires production environment verification.
60. If the payment key is not configured correctly, the checkout shall be blocked and a clear message shall be shown.
61. If payment fails, the application shall show useful failure details, such as source message, reference number, or payment ID when available.
62. If payment succeeds, the server shall verify the payment before creating a ticket.
    1. The server shall verify the authenticated user.
    2. The server shall verify payment ID.
    3. The server shall verify payment status.
    4. The server shall verify amount, currency, and destination metadata.
    5. If any validation fails, no ticket shall be created.
63. After successful payment verification, the system shall create the ticket, refresh the ticket wallet, and route the user to Tickets.

### H. Ticket Wallet and QR Code

64. A signed-in user shall be able to view the ticket wallet.
65. If the user is not signed in, the Tickets page shall show a sign-in gate.
66. If no tickets exist, the Tickets page shall show an empty state.
67. The user shall be able to view a ticket card for each ticket.
    1. The card shall show ticket image, title, status, and validity when available.
68. The user shall be able to open the QR code for a ticket.
69. The user shall be able to refresh a ticket QR code.
70. The ticket card shall display ticket status such as active, redeemed, cancelled, or expired when available.
71. The system shall hydrate missing ticket images from destination or media data where possible.
72. Future behavior should remove hardcoded ticket image mappings and move ticket display metadata to backend data.

### I. Scanner Staff and Ticket Validation

73. The system shall identify scanner staff users from account role metadata.
    1. Current status: implemented in the client.
74. If the user is scanner staff, the application shall show a dedicated scanner shell instead of the normal visitor tab shell.
75. Scanner staff shall be able to open the QR scanner.
76. Scanner staff shall be able to start and stop the camera manually.
77. When a QR code is detected, the token shall be sent for validation.
78. The application shall show whether the scanned ticket is accepted or not accepted.
79. The scanner shall prevent duplicate validation of the same token within a short interval.
80. The scanner shall show clear messages for camera permission denial, unsupported scanner, or camera start failure.
81. Backend authorization must also enforce scanner permissions, not only the application UI.

### J. AI Concierge

82. The user shall be able to open the AI concierge from the top app bar.
83. The user shall be able to open the AI concierge from a destination detail page.
84. The user shall be able to send a text message to the AI concierge.
85. The conversation UI shall display user messages and assistant messages.
86. The user shall be able to use quick suggestions before starting a conversation.
87. The system shall attempt to send the message to a backend function for real assistant responses.
    1. Current status: production backend is a gap.
88. If the backend function is unavailable, the application shall show a local rule-based fallback response.
89. The AI concierge shall support the currently selected locale.

### K. Travel Essentials and External Resources

90. The user shall be able to open the Travel Essentials page.
91. The user shall be able to view important numbers such as emergency 911, ambulance 997, civil defense 998, and tourism support 930.
92. The user shall be able to call important numbers from the application.
93. The user shall be able to open My Booking from Essentials to reach the ticket wallet.
94. The user shall be able to open useful applications and websites such as Visit Saudi, Nusuk, Tawakkalna, and weather services.
95. The user shall be able to open travel guides, mobile network provider links, and weather links.
96. If an external link cannot be opened, the application shall show a clear error message.

### L. Content, Operations, and Future Features

97. Admins shall eventually be able to manage destinations, categories, offers, navigation, and copy from a content management system.
98. Admins shall eventually be able to apply an approval workflow before publishing content, campaigns, or provider registrations.
    1. The workflow shall include pre-review, client approval, onboarding or final review, and activation/publication.
99. Service providers shall eventually be able to register a business or participate in platform services and offers.
100. The platform shall eventually support Visit Card discounts up to 45%.
101. The user shall eventually be able to join City Quests and receive rewards for tourism exploration.
102. The user shall eventually be able to watch Visit TV short-form and cinematic content.
103. The user shall eventually be able to view creator and local guide recommendations.
104. Admins and partners shall eventually be able to view engagement, clicks, bookings, conversions, and campaign performance reports.
105. The platform shall eventually support smart itineraries based on trip duration, interests, budget, and experience type.
106. The platform shall eventually support interactive maps and nearby discovery.
107. The platform shall eventually support dining, cafes, markets, malls, and shopping directories.
108. The platform shall eventually support social login such as Apple and Google, subject to platform requirements.

---

## Non-Functional Requirements

1. **Availability**
   - The application shall be available on mobile platforms and web once deployed.
   - Critical services such as booking and ticket display should be available during agreed operating hours.

2. **Performance**
   - Core content should load quickly enough for daily use.
   - Home content, navigation, and copy should load in parallel where practical.
   - Future home loading should be progressive so lower-priority sections do not block the first usable screen.

3. **Operating Systems and Platforms**
   - The application shall support iOS.
   - The application shall support Android.
   - The application shall support web through Flutter Web.

4. **Language**
   - The application shall support Arabic.
   - The application shall support English.
   - Arabic UI shall support right-to-left direction.
   - English UI shall support left-to-right direction.
   - Core user journeys should not depend on hardcoded English text when Arabic is selected.

5. **Information Security**
   - Sensitive operations should be handled server-side where appropriate, especially payment verification.
   - Supabase and Moyasar secrets must not be exposed in the client application.
   - Booking and payment flows must require authentication where needed.
   - Ticket scanning must be restricted to authorized scanner staff.

6. **Design and User Experience**
   - The UI shall follow a clear visual style aligned with Visit Sharqia identity.
   - The app shall use a dark theme and consistent brand colors.
   - Loading, error, and empty states shall be clear.
   - Production users should not see placeholder pages or visible actions that do nothing.

7. **Scalability and Flexibility**
   - The system should support adding regions, cities, and destinations without redesigning the core app.
   - The system should support future growth in providers, offers, tickets, content, and analytics.

8. **Maintainability**
   - Application logic should remain organized into views, view models, services, and models.
   - Required backend functions should be represented or documented in source-controlled files.

9. **Testing and Quality**
   - Automated tests should cover critical flows including authentication, free booking, payment, ticket wallet, QR refresh, scanner validation, and localization.
   - Current testing status: gap, with only minimal automated coverage.

10. **Deployment**
    - The web application shall support Vercel deployment.
    - Required environment variables shall be injected during build and deployment.
    - Actual deployment status must be verified before treating the application as production-ready.

---

## Data and Integration Requirements

1. **Content Management**
   - Destinations shall be loaded from content tables.
   - Discover items, categories, navigation, promotions, and copy shall be loaded by locale.
   - Content should be updateable without a new application release where practical.

2. **Local Storage**
   - Local cache shall improve the experience when connectivity is weak.
   - Destinations, copy, tickets, and favorites shall use stable cache keys.
   - Destination detail information should be cached in the future.

3. **Supabase**
   - Supabase shall be used for authentication, content, tickets, backend functions, and payment verification flow support.
   - Required functions such as delete user, QR refresh, ticket scanning, and AI concierge should be represented or documented in backend files.

4. **Moyasar**
   - Moyasar shall be used for card payment, 3D Secure, and Apple Pay where available.
   - Payment must be verified server-side before any paid ticket is created.

5. **Maps, Transport, and External Links**
   - Google Maps shall be opened for destination directions.
   - Uber and Careem links shall be available from destination detail where applicable.
   - External websites and resources shall be opened through the platform browser or external application handler.

6. **Localization**
   - The application shall use local translation files and backend copy by locale.
   - Translation keys should be consistent and maintainable.

---

## Security and Governance Requirements

1. Sensitive environment keys shall remain outside Git.
2. The Moyasar secret key shall only be used in a backend function, not in the Flutter client.
3. Payment verification shall reject unauthenticated users.
4. Paid ticket creation shall be rejected if payment ID, status, amount, currency, or destination metadata does not match.
5. A single payment should not be reusable to create multiple unauthorized tickets.
6. Ticket scanning shall be restricted to scanner staff in both the UI and backend.
7. Future approval workflows shall prevent publishing content before approval is complete.
8. Future analytics dashboards shall enforce appropriate admin and partner access rules.
9. Account deletion shall follow a clear policy for deleting the user and associated data.
10. All required Supabase functions should be source-controlled or documented so a new environment can be reproduced.

---

## Gaps and Risks

| # | Gap or Risk | Impact | Priority |
|---:|---|---|---|
| 1 | Splash screen exists but is not wired as the app entry. | Branding startup experience may not match expectations. | Low |
| 2 | Opening hours are hydrated in data but not clearly displayed in details. | Visitors miss useful operating information. | Medium |
| 3 | Home content is partially mock/in-memory. | Content teams cannot manage the full home page from backend CMS. | High |
| 4 | Several home actions show a prepared-action message only. | Users may perceive the app as incomplete. | High |
| 5 | AI concierge needs a production backend function. | The concierge remains local and limited. | High |
| 6 | Account settings rows do not perform real actions. | The account page appears unfinished. | Medium |
| 7 | Localization is incomplete across all screens. | Arabic and English experience may be inconsistent. | High |
| 8 | Account deletion depends on backend verification. | Users may be signed out without the account actually being deleted. | High |
| 9 | Scanner permission must be confirmed in backend logic. | Security risk if scanner authorization is UI-only. | Critical |
| 10 | Payment, ticket, and scanner tests are limited. | Critical journeys can regress without detection. | Critical |
| 11 | Apple Pay requires production configuration verification. | Apple Pay may be unavailable or fail in production. | Medium |
| 12 | Some backend functions are not fully represented in migrations. | New environments may not be reproducible from repo files alone. | High |
| 13 | Provider features, Visit Card, City Quests, Visit TV, and analytics are planned but not implemented. | Marketing expectations may exceed MVP scope. | Medium |

---

## Appendix I

This appendix provides high-level flow descriptions for selected functional requirements.

### I. App Startup

1. The user opens Visit Sharqia.
2. The application initializes environment, authentication, and local storage services.
3. If required configuration is missing, startup fails with a clear operational error.
4. If initialization succeeds, the main interface is displayed.

Figure 1 shows the app startup flow.

![Figure 1 - App startup](images/flow-app-startup.png)

> Note: Add the flow diagram image here later.

### II. Language Selection

1. The user taps the language button in the top app bar.
2. The application displays language options.
3. The user selects Arabic or English.
4. The app refreshes navigation, home content, tickets, scanner copy, and AI concierge locale.
5. If some text is not localized, fallback text may temporarily appear until localization is completed.

Figure 2 shows the language selection flow.

![Figure 2 - Language selection](images/flow-language-selection.png)

> Note: Add the flow diagram image here later.

### III. Region Selection and City Information

1. The user taps the region name in the top app bar.
2. The application displays the list of supported Eastern Province regions.
3. The user selects a region.
4. The selected region is updated in the UI.
5. The user may open city information.
6. The application displays overview, weather, important places, and best season information.

Figure 3 shows the region selection flow.

![Figure 3 - Region selection](images/flow-region-selection.png)

> Note: Add the flow diagram image here later.

### IV. Destination Search

1. The user taps the search button.
2. The search page opens.
3. The user enters a destination name or keyword.
4. If matching results exist, the application displays them in a list.
5. If no results exist, the application displays an empty state.
6. The user taps a result to open destination details.

Figure 4 shows the destination search flow.

![Figure 4 - Destination search](images/flow-search-destination.png)

> Note: Add the flow diagram image here later.

### V. Destination Details

1. The user taps a destination or event card.
2. The destination detail page opens.
3. The application displays image, title, rating, description, and visit information.
4. The user may open getting-there options, website, share action, or AI concierge.
5. The user may start booking from the bottom booking bar.

Figure 5 shows the destination detail flow.

![Figure 5 - Destination details](images/flow-destination-detail.png)

> Note: Add the flow diagram image here later.

### VI. Favorites

1. The user taps the heart button on a destination or detail page.
2. If the destination is not saved, it is added to favorites.
3. If the destination is already saved, it is removed from favorites.
4. The user opens Favorites to view saved destinations.
5. If the user is a guest, the application displays a sign-in prompt for sync.

Figure 6 shows the favorites flow.

![Figure 6 - Favorites](images/flow-favorites.png)

> Note: Add the flow diagram image here later.

### VII. Sign In or Create Account

1. The user opens the account page or starts a restricted flow.
2. The application displays Sign In and Create Account tabs.
3. The user enters email and password.
4. If creating an account, the user may enter a display name.
5. If the user forgot the password, the user may request a reset email.
6. If sign-in succeeds, the user returns to the previous flow or account page.
7. If sign-in fails, the application displays a clear error message.

Figure 7 shows the authentication flow.

![Figure 7 - Authentication](images/flow-auth.png)

> Note: Add the flow diagram image here later.

### VIII. Free Ticket Booking

1. The user taps Book Now on a free destination or event.
2. If the user is a guest, sign-in is required.
3. After sign-in, the application creates a free ticket.
4. The title and image context are saved when needed.
5. The ticket wallet is refreshed.
6. The user is routed to the Tickets tab.

Figure 8 shows the free ticket booking flow.

![Figure 8 - Free ticket booking](images/flow-free-ticket.png)

> Note: Add the flow diagram image here later.

### IX. Paid Ticket Purchase

1. The user taps Book Now on a paid destination or event.
2. If the user is a guest, sign-in is required.
3. The checkout page opens.
4. The user enters card details.
5. If 3D Secure is required, bank verification opens.
6. After payment succeeds, the payment is sent to the backend for verification.
7. If backend verification succeeds, the ticket is created.
8. If verification fails, no ticket is created and an error is shown.
9. The user is routed to the ticket wallet on success.

Figure 9 shows the paid ticket purchase flow.

![Figure 9 - Paid ticket purchase](images/flow-paid-ticket.png)

> Note: Add the flow diagram image here later.

### X. Ticket QR Display

1. The user opens the Tickets page.
2. The application displays tickets for the signed-in user.
3. The user taps a ticket card.
4. A bottom sheet opens with the QR code.
5. The user may refresh the QR code.

Figure 10 shows the ticket QR display flow.

![Figure 10 - Ticket QR display](images/flow-ticket-qr.png)

> Note: Add the flow diagram image here later.

### XI. Visitor Ticket Scanning

1. Scanner staff signs in with an account that has scanner permission.
2. The application displays the scanner staff interface.
3. The staff user taps the scan ticket action.
4. The camera opens and reads a QR code.
5. The token is sent for validation.
6. If the ticket is valid, an accepted result is displayed.
7. If the ticket is invalid, redeemed, or expired, a not accepted result is displayed.
8. Duplicate validation of the same token is blocked for a short interval.

Figure 11 shows the ticket scanning flow.

![Figure 11 - Ticket scanning](images/flow-ticket-scan.png)

> Note: Add the flow diagram image here later.

### XII. AI Concierge

1. The user opens the AI concierge from the top app bar or detail page.
2. The application displays a welcome message and quick suggestions.
3. The user enters a question.
4. The system attempts to send the question to the backend function.
5. If the backend function is available, the assistant response is displayed.
6. If it is unavailable, a local fallback response is displayed.

Figure 12 shows the AI concierge flow.

![Figure 12 - AI concierge](images/flow-ai-concierge.png)

> Note: Add the flow diagram image here later.

### XIII. Travel Essentials

1. The user opens the Essentials page.
2. The user chooses important contacts or tourism support.
3. The user can call numbers directly.
4. The user can open guides, useful apps, weather, or mobile provider links.
5. If a link fails to open, the application displays an error.

Figure 13 shows the travel essentials flow.

![Figure 13 - Travel essentials](images/flow-essentials.png)

> Note: Add the flow diagram image here later.

### XIV. Future Content Approval Workflow

1. Admin or provider submits content, an offer, or a business registration.
2. The item is saved in a pending review state.
3. Initial reviewers check the content.
4. Client or owner approval is required before publishing.
5. After approval, the item is prepared for publication.
6. The item is activated and displayed to users.
7. If rejected, the item returns for edits with a rejection reason.

Figure 14 shows the content approval flow.

![Figure 14 - Content approval](images/flow-content-approval.png)

> Note: Add the flow diagram image here later.

### XV. Future Visit Card Use

1. The user opens the Visit Card offer from the home page.
2. The user browses available discounts.
3. The user claims or activates the card.
4. The user displays card status or code.
5. The provider validates discount eligibility.
6. The redemption is recorded in the offer history.

Figure 15 shows the Visit Card flow.

![Figure 15 - Visit Card](images/flow-visit-card.png)

> Note: Add the flow diagram image here later.

---

## Appendix II

This appendix provides high-level descriptions of the application's main UI screens.

### I. Splash Screen

1. The user can view the Visit Sharqia wordmark.
2. The application can automatically navigate to the main shell after the display duration.
3. Current status: the screen exists but is not currently wired as the app entry.

Figure 16 shows the splash screen.

![Figure 16 - Splash screen](images/screen-splash.png)

> Note: Add the screen image here later.

### II. Main Shell and Bottom Navigation

1. The user can view the top app bar.
2. The user can view the bottom navigation bar.
3. The user can move between Home, Favorites, Tickets, and Essentials.
4. If the user is scanner staff, the scanner interface is displayed instead of normal visitor tabs.

Figure 17 shows the main shell and bottom navigation.

![Figure 17 - Main shell](images/screen-main-shell.png)

> Note: Add the screen image here later.

### III. Home Page

1. The user can view the Visit Sharqia logo and summary.
2. The user can browse featured cards.
3. The user can browse season and quick access sections.
4. The user can view sections for What's New, selected events, offers, attractions, experiences, Visit Store, and What's On.
5. The user can tap supported cards to open destination or event details.
6. Some view-all and category actions currently show a prepared-action message.

Figure 18 shows the home page.

![Figure 18 - Home page](images/screen-home.png)

> Note: Add the screen image here later.

### IV. Region Picker

1. The user can view the supported Eastern Province regions.
2. The user can select a region.
3. The user can open city information.
4. The selected region is visually indicated.

Figure 19 shows the region picker.

![Figure 19 - Region picker](images/screen-region-picker.png)

> Note: Add the screen image here later.

### V. City Information Page

1. The user can view the city name and overview.
2. The user can view important places.
3. The user can view weather and temperature information.
4. The user can view best season and practical tips.

Figure 20 shows the city information page.

![Figure 20 - City information](images/screen-city-about.png)

> Note: Add the screen image here later.

### VI. Language Picker

1. The user can view Arabic and English options.
2. The user can select the preferred language.
3. Application content is refreshed for the selected language.

Figure 21 shows the language picker.

![Figure 21 - Language picker](images/screen-language-picker.png)

> Note: Add the screen image here later.

### VII. Search Page

1. The user can enter search text.
2. The user can clear search text.
3. The user can view search results.
4. The user can open a destination from search results.
5. The user can see an empty state when no results exist.

Figure 22 shows the search page.

![Figure 22 - Search page](images/screen-search.png)

> Note: Add the screen image here later.

### VIII. Destination Detail Page

1. The user can view destination image, rating, and title.
2. The user can add or remove the destination from favorites.
3. The user can share the destination.
4. The user can open search or AI concierge.
5. The user can view description and visit information.
6. The user can use getting-there and website actions.
7. The user can book from the bottom booking bar.

Figure 23 shows the destination detail page.

![Figure 23 - Destination detail](images/screen-destination-detail.png)

> Note: Add the screen image here later.

### IX. Getting There Sheet

1. The user can view getting-there information.
2. The user can choose Uber.
3. The user can choose Careem.
4. The user can open Google Maps.

Figure 24 shows the getting-there sheet.

![Figure 24 - Getting there](images/screen-getting-there.png)

> Note: Add the screen image here later.

### X. Authentication Page

1. The user can switch between Sign In and Create Account.
2. The user can enter email and password.
3. The user can enter a name when creating an account.
4. The user can request password reset.
5. The user can continue as a guest when the flow allows it.
6. The application displays success or error messages when needed.

Figure 25 shows the authentication page.

![Figure 25 - Authentication](images/screen-auth.png)

> Note: Add the screen image here later.

### XI. Account Page

1. If the user is a guest, the page displays a sign-in or create-account prompt.
2. If the user is signed in, the page displays name and email.
3. The user can open My Tickets.
4. The user can view account settings.
5. The user can sign out.
6. The user can request account deletion.
7. Notifications, language, help, and privacy rows need functional wiring.

Figure 26 shows the account page.

![Figure 26 - Account page](images/screen-account.png)

> Note: Add the screen image here later.

### XII. Favorites Page

1. The user can view favorite destinations.
2. The user can open a favorite destination.
3. The user can remove a destination from favorites.
4. If no favorites exist, an empty state is shown.
5. If the user is a guest, a sign-in prompt is shown for sync.

Figure 27 shows the Favorites page.

![Figure 27 - Favorites](images/screen-favorites.png)

> Note: Add the screen image here later.

### XIII. Payment Page

1. The user can view secure checkout title and amount.
2. The user can view payment currency.
3. The user can use Apple Pay when available.
4. The user can enter card details.
5. The user can complete 3D Secure when needed.
6. The user can see payment success or failure messages.

Figure 28 shows the payment page.

![Figure 28 - Payment page](images/screen-payment.png)

> Note: Add the screen image here later.

### XIV. Tickets Page

1. The user can view the ticket wallet title and summary.
2. If the user is a guest, a sign-in gate is shown.
3. If no tickets exist, an empty state is shown.
4. If tickets exist, ticket cards are displayed.
5. Each ticket card shows image, status, title, validity, and QR action.

Figure 29 shows the Tickets page.

![Figure 29 - Tickets page](images/screen-ticket-wallet.png)

> Note: Add the screen image here later.

### XV. Ticket QR Sheet

1. The user can view ticket title.
2. The user can view ticket status and validity.
3. The user can view the QR code.
4. The user can refresh the QR code.
5. The user can close the sheet.

Figure 30 shows the ticket QR sheet.

![Figure 30 - Ticket QR](images/screen-ticket-qr.png)

> Note: Add the screen image here later.

### XVI. Scanner Staff Interface

1. Scanner staff can view the scanner role title and summary.
2. Scanner staff can start scanning tickets.
3. Scanner staff can sign out.
4. Normal visitor tabs are not shown in this interface.

Figure 31 shows the scanner staff interface.

![Figure 31 - Scanner staff interface](images/screen-scanner-role.png)

> Note: Add the screen image here later.

### XVII. Ticket Scanner Page

1. Scanner staff can start the camera.
2. Scanner staff can cancel scanning.
3. The camera view displays a scan area.
4. When a ticket is detected, the result is shown as accepted or not accepted.
5. Camera or permission errors are displayed clearly.

Figure 32 shows the ticket scanner page.

![Figure 32 - Ticket scanner](images/screen-ticket-scanner.png)

> Note: Add the screen image here later.

### XVIII. AI Concierge Page

1. The user can view the AI concierge title.
2. The user can read the welcome message.
3. The user can tap quick suggestions.
4. The user can type and send a question.
5. The assistant response is displayed in the conversation.
6. A typing indicator is shown while waiting for a response.

Figure 33 shows the AI concierge page.

![Figure 33 - AI concierge](images/screen-ai-concierge.png)

> Note: Add the screen image here later.

### XIX. Travel Essentials Page

1. The user can view the page title and summary.
2. The user can view important contact actions.
3. The user can open My Booking.
4. The user can open useful apps and websites.
5. The user can open travel guides.
6. The user can open mobile provider and weather links.

Figure 34 shows the Travel Essentials page.

![Figure 34 - Travel essentials](images/screen-essentials.png)

> Note: Add the screen image here later.

### XX. Essentials Detail Pages

1. The user can view the detail page title.
2. The user can read a short introduction.
3. The user can view external links with title and description.
4. The user can open each external link.
5. If a link fails, the application displays an error.

Figure 35 shows the essentials detail pages.

![Figure 35 - Essentials detail](images/screen-essentials-detail.png)

> Note: Add the screen image here later.

### XXI. Placeholder Pages

1. A placeholder page may appear when an unknown navigation route key is received.
2. The page may show an icon, title, and subtitle where available.
3. This state should be hidden or prevented in production.

Figure 36 shows a placeholder page.

![Figure 36 - Placeholder page](images/screen-placeholder.png)

> Note: Add the screen image here later.

---

## Appendix III

### Short Traceability Matrix

| Area | Related Requirements | Overall Status |
|---|---|---|
| Product identity and market | BR-001, BR-002 | Implemented |
| Partnerships and revenue | BR-003, BR-004 | Planned |
| Startup and app shell | FR-001 to FR-004 | Implemented with splash not wired |
| Navigation and top app bar | FR-005 to FR-012 | Implemented |
| Language and copy | FR-013, FR-014, NFR-009 | Partially implemented with gaps |
| Home page | FR-015 to FR-017 | Partially implemented and planned |
| Destinations and details | FR-018 to FR-027 | Implemented with improvements needed |
| Favorites | FR-028 | Implemented locally |
| Account | FR-029 to FR-035 | Implemented with settings and deletion gaps |
| Booking and payment | FR-036 to FR-044 | Implemented with Apple Pay verification needed |
| Tickets | FR-045 to FR-049 | Implemented with data improvements needed |
| Scanner operations | FR-050 to FR-053, SEC-005 | Implemented with backend permission verification needed |
| AI concierge | FR-054 to FR-056 | UI implemented, production backend incomplete |
| Essentials and external links | FR-057 to FR-059 | Implemented |
| Governance and future features | FR-060 to FR-064, OPS-003, OPS-004 | Planned |
| Data and cache | DR-001 to DR-005 | Implemented with detail-cache gaps |
| Security | SEC-001 to SEC-005 | Implemented with scanner backend verification needed |
| Testing | NFR-008 | Gap |
| Deployment | NFR-006, NFR-007 | Build support implemented; live deployment requires verification |

### Current Release Notes

- The user-facing app name is **Visit Sharqia**.
- Some internal class names still use legacy naming but do not affect the user-facing label.
- The application currently starts from the main shell, not the splash screen.
- The home page is content-rich, but not all sections are connected to final listing pages.
- Free booking, paid booking, ticket wallet, and QR scanning are key capabilities of the current release.
- Project context files reference a planned completion target of **June 15, 2026**.

### Pre-Approval Checklist

- Decide whether to wire or remove the splash screen.
- Display opening hours in destination detail.
- Move full home content to production backend CMS.
- Replace prepared-action messages with real pages or hide the actions.
- Deploy the production AI concierge backend.
- Wire account settings rows to real actions.
- Complete Arabic and English localization for all core journeys.
- Verify account deletion through backend.
- Verify scanner permission enforcement in backend.
- Add automated tests for payments, tickets, scanner, auth, and localization.
- Verify Apple Pay configuration.
- Source-control or document all required Supabase functions.
