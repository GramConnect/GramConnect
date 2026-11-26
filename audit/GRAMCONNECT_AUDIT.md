# GramConnect application audit

**26 November 2026 · Existing Flutter Android project**

The audit identified **25 issues** and implemented fixes for the offline demo. Severity reflects the impact on the intended resident and Panchayat workflows.

| Severity | Count |
| --- | ---: |
| Critical | 2 |
| High | 9 |
| Medium | 10 |
| Low | 4 |
| **Total** | **25** |

The review covered the Dart source, app-level Android manifest, README, civic design system and all 12 Stitch HTML exports. The design system also references component sticker sheets, which were absent from this checkout. The edits retain the civic green palette, alert colors, Stitch typefaces and core layout patterns. Resident registration, filtered notice results and administrator profile are new screens that complete existing workflows.

## Findings and fixes

| ID | Severity | Issue and impact | Root cause | Implemented fix |
| --- | --- | --- | --- | --- |
| 01 | Critical | Login opened the Panchayat dashboard without verifying an administrator. Reproduced on the original APK. | The administrator link navigated straight to an unrestricted route. | The link opens a separate sign-in flow. Administrator routes require a verified demo administrator session. |
| 02 | Critical | A resident could open administrator views from their profile, and notice operations accepted calls without an ownership check. | Role switches were navigation shortcuts, and the shared service exposed unguarded notice writes. | Account switching signs out and requires fresh verification. The notice service checks the current role and Panchayat for create, edit and delete. |
| 03 | High | Resident sign-in accepted prefilled values and continued without verification. | The login button ignored the phone and code controllers. | Validate and normalize the demo number, request a four-digit code, and enforce code expiry, a retry limit and a role match. |
| 04 | High | New residents could neither register nor choose a community. | Screens relied on one hard-coded resident and display names for geography. | Add verified registration, stable Panchayat and village IDs, a dependent village selector and two sample Panchayats for isolation checks. |
| 05 | High | The apparent sign-out and role switches only changed screens. | The app had no session state or role-specific root. | Track the active account in memory, invalidate verification on sign-out, and reset protected route history at sign-in and sign-out. |
| 06 | High | An invalid notice link opened an unrelated notice. Detail and list reads had no common audience check. | Missing IDs fell back to the first record, and each screen read the same global list. | Apply common Panchayat, village and publication checks. Missing, expired, draft and out-of-scope details show an unavailable state for residents. |
| 07 | High | Draft saving only displayed a success message. Editing and resuming a draft opened a blank form. Deletion was unavailable. | No persisted editor record, edit identifier or lifecycle operations existed. | Save partial drafts with their IDs and planned dates, reopen them, publish or schedule, edit within the original audience, and confirm deletion. |
| 08 | High | Blank notices could publish. The dashboard showed 14 active notices while Manage listed four, including already expired items. | Publish skipped validation. Date controls, notice status and dashboard totals used fixed fixtures. | Validate title, body, audience and dates. Derive status and dashboard totals from publication and the inclusive last valid day in India time. Refresh at transitions and on app resume. |
| 09 | High | Confirmation and dashboard implied that app and SMS messages had been sent. The notification feed never received published notices. | The UI printed delivery labels from flags, while notifications were a separate fixture list. | Build local in-app alerts from scope, priority and preferences. Show alert options and explicitly label SMS requests as simulated. The board remains available regardless of optional channels. |
| 10 | High | Notices and changes disappeared after restarting the app. | Data lived in mutable process-wide fixtures. | Persist notices, residents, preferences and alert receipts in app-private storage. Serialize writes, replace the data file atomically and surface load or save failures. |
| 11 | High | Preference changes reset on reopening and did not govern new alerts. | Preferences lived in widget fields disconnected from the resident account. | Save routine in-app and SMS choices per resident. Apply them to future alerts. Preserve always-on emergency in-app alerts from the Stitch design. |
| 12 | Medium | Category cards opened a default notice. Shortcut results and counts did not correspond to the selected category. | Cards used a fallback detail route and count labels were hard-coded. | Open a scoped category result list and derive counts from visible active notices. Show explicit empty results. |
| 13 | Medium | Search left the emergency banner visible regardless of the query, and “View all” went to categories. | Filtering applied to part of the home list, while the action pointed to the categories route. | Search all visible notice titles, messages and categories. Add clear search, no-results feedback and an all-notices entry. |
| 14 | Medium | Notification unread indicators never changed and could disagree with the header. | Unread flags and badges were seeded as static text. | Store each resident’s read status, compute display counts and keep notification settings available from the header. |
| 15 | Medium | The profile edit action was a placeholder. Language choices implied an interface translation. | Name and language controls operated on transient values and login toggled only its own label. | Save profile name and preferred language, refresh greetings, and label the demo as English while retaining the language preference. |
| 16 | Medium | Repeated tab changes stacked duplicate routes. Administrator Profile opened the resident page. | Both tab bars pushed every route and shared the wrong profile destination. | Keep a role-specific home as the back destination for tabs and give administrators a scoped profile. Details and editors preserve their expected return path. |
| 17 | Medium | The sharing action claimed it copied a link without writing to the clipboard. | Only a success toast was implemented. | Copy the notice text, attribution, audience and validity to Android’s clipboard. Label the copy as demo content and show success only when the operation succeeds. |
| 18 | Medium | Fixed rows and heights could clip long labels, priority badges and controls. The Android accessibility tree also grouped login controls into the mobile input's touch area. | Layouts assumed the design viewport, and card-level semantics merged distinct form controls. | Add wrapping metadata and navigation, an adaptive category grid, safe-area padding and independent accessibility targets for sign-in controls. |
| 19 | Medium | Back and tab changes could discard edits without asking. Publish and delete actions needed clear confirmation. | The editor did not track changes, and navigation ignored form state. | Prompt before discarding changes, preview publication and audience, confirm deletion, and guard against repeat saves. |
| 20 | Medium | The resident profile displayed a full seeded phone number, and persisted demo data needed backup protection. | The profile printed the raw fixture value and the app inherited Android backup defaults. | Mask displayed phone numbers, keep session secrets in memory, and exclude local app data from Android backup and device transfer. |
| 21 | Medium | The design depended on runtime font downloads, making offline rendering inconsistent. | Stitch fonts were requested through a network font package. | Bundle Afacad Flux, Instrument Sans, Spline Sans Mono and their licenses. Apply local fonts through the theme. |
| 22 | Low | Android displayed the generic launcher icon and an unformatted app name. | The manifest retained Flutter template branding. | Apply the GramConnect label and a civic-green Panchayat icon. |
| 23 | Low | Duplicate bottom navigation and unused helpers made fixes easy to apply inconsistently. | Stub widgets, models, constants and dependencies remained from the initial screen port. | Share bottom navigation and feedback components, remove retired code and drop unused direct dependencies. Retain `material_ui`, the installed Flutter SDK’s supported Material package. |
| 24 | Low | The README gave no demo sign-in or verification instructions and described a generic project. | The initial Flutter README was still present. | Document the accounts, workflows, data scope, run commands and link to the audit. |
| 25 | Low | Existing widget tests expected the bypass to work and left key state transitions untested. | Tests followed clickable mock screens without verifying validation, authorization or persistence. | Replace bypass expectations with service, widget and Android integration regression tests. |

## Screen review

| Original Stitch screen | Reviewed behavior |
| --- | --- |
| Splash | Start action, hardware back from login, offline wording and scaling |
| Login | Empty or invalid mobile number, code entry, failed verification and administrator eligibility |
| Resident home | Community and resident name, emergency banner, search and scoped feed |
| Notice categories | Scoped counts, responsive grid, category targeting and empty state |
| Notice details | Record lookup, audience, India-time date display, clipboard and back |
| Notifications | Scoped alerts, unread state, settings access and empty state |
| Resident profile | Masked identity, profile edit, language preference and account switch |
| Notification preferences | Per-priority settings, saving, reopening and emergency behavior |
| Panchayat dashboard | Scoped counts and recent notices, create and manage actions |
| Create notice | Validation, draft, review, date rules, delivery options and discard |
| Manage notices | Active, scheduled, expired and draft filters, edit, continue draft and delete |
| Publication confirmation | Saved title, audience, date, alert options and return actions |

## Modified files

- App and theme. `lib/main.dart`, `lib/app/app.dart`, `lib/app/app_scope.dart`, `lib/app/routes.dart`, and `lib/app/theme/{app_colors,app_theme,app_typography}.dart`.
- Demo state and models. `lib/core/services/{demo_fixtures,local_demo_storage,mock_auth_service,mock_data_service}.dart`, `lib/core/utils/date_formatter.dart` and `lib/models/{notice,notice_category,resident_user}.dart`.
- Screens. `lib/screens/auth/{login_screen,registration_screen}.dart`, `lib/screens/splash/splash_screen.dart`, `lib/screens/resident/{notice_categories_screen,notice_details_screen,notification_preferences_screen,notifications_screen,resident_home_screen,resident_profile_screen}.dart` and `lib/screens/panchayat/{admin_profile_screen,create_notice_screen,manage_notices_screen,notice_published_confirmation_screen,panchayat_dashboard_screen}.dart`.
- Shared UI. `lib/widgets/cards/{category_card,notice_card}.dart`, `lib/widgets/common/{custom_button,custom_chip,screen_feedback,status_badge}.dart`, `lib/widgets/headers/{admin_header,resident_header}.dart` and `lib/widgets/navigation/{admin_bottom_nav,civic_bottom_nav,resident_bottom_nav}.dart`.
- Removed obsolete Dart files. `lib/core/constants/{app_constants,app_strings}.dart`, `lib/models/{notification_item,panchayat_stats}.dart`, `lib/widgets/cards/emergency_alert_card.dart` and `lib/widgets/common/custom_text_field.dart`.
- Android app resources. `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/drawable/ic_gramconnect.xml` and `android/app/src/main/res/xml/gramconnect_data_extraction.xml`.
- Dependencies, assets, tests and reports. `pubspec.yaml`, `pubspec.lock`, `assets/fonts/`, `test/{mock_data_service_test,widget_test}.dart`, `integration_test/gramconnect_flow_test.dart`, `README.md` and `audit/`.

## Verification

| Check | Result |
| --- | --- |
| `flutter pub get` | Passed on Flutter 3.50.1 and Dart 3.14.0. |
| `flutter analyze --no-pub` | Passed with zero issues. |
| `flutter test --no-pub --reporter expanded` | All 21 passed, including 10 service tests and 11 widget tests. |
| `flutter test integration_test/gramconnect_flow_test.dart -d emulator-5554 --no-pub --reporter expanded` | Passed on Android. Verified administrator eligibility, publication, resident receipt, the Android clipboard, and saved preferences and read status after restarting. The subsequent dashboard badge correction passed the host suite and was checked separately on the final emulator build. |
| `flutter run -d emulator-5554 --no-resident` | Built, installed and launched the final normal debug app on the Pixel 7 emulator. |

The widget suite exercised every original screen at 320 logical pixels wide with 200% text, including scrolling. Tests cover a second Panchayat, village targeting, invalid or inaccessible notice IDs, scheduled activation and expiry, draft recovery, confirmed deletion, and persistence failure recovery. Physical devices, TalkBack interaction, Android backup restoration and external delivery were outside this verification pass.

ADB reproduced the original sign-in bypass. In the corrected build it confirmed separate Android touch bounds for the mobile field, denial when verifying the resident number as an administrator, and dashboard access after verifying the administrator number. An administrator published a test notice, then the resident account saw it on Home and in Notifications. The final build still showed the notice after restart. The audit then deleted that notice through Manage and visually confirmed the red emergency badge on the final dashboard. The Gradle settings, project and app build files, wrapper properties and local SDK configuration matched the sibling baseline copy by file hash.

### Emulator screenshots

| Screen or workflow | Original APK | Corrected build |
| --- | --- | --- |
| Welcome | [Splash](screenshots/before-splash.png) | [Splash](screenshots/after-splash.png) |
| Resident login | [Prefilled login](screenshots/before-login.png) | [Resident sign-in](screenshots/after-login.png) |
| Administrator access | [Dashboard opened from login](screenshots/before-admin-bypass.png) | [Separate administrator sign-in](screenshots/after-admin-sign-in.png) · [Resident number denied](screenshots/after-admin-denied.png) · [Verified administrator dashboard](screenshots/after-dashboard.png) |
| Create notice | [Prefilled form and fixed dates](screenshots/before-create.png) | [Notice editor](screenshots/after-create.png) |
| Manage notices | [Original list](screenshots/before-manage.png) | [Scoped management list](screenshots/after-manage.png) |

The publication walkthrough captures the [review dialog](screenshots/after-review.png), [publication confirmation](screenshots/after-published.png), [resident home](screenshots/after-resident-home.png), [notifications](screenshots/after-notifications.png), [notice details](screenshots/after-details.png) and [preferences](screenshots/after-preferences.png).

## Remaining work before a field pilot

1. **Identity and authorization.** Use Firebase Authentication for phone ownership verification, with appropriate sign-in abuse controls and a stronger administrator sign-in policy. Grant and revoke administrator access through a trusted backend using verified Panchayat membership. Use Firebase user IDs for data ownership. Keep village and Panchayat assignments server-controlled and require reauthentication when appropriate. [Firebase phone authentication](https://firebase.google.com/docs/auth/flutter/phone-auth) · [Firebase custom claims](https://firebase.google.com/docs/auth/admin/custom-claims)
2. **Shared notice data and enforcement.** Add Firestore rules that enforce account ownership, Panchayat and village boundaries, and role-specific reads. Deny client changes to role and membership fields. Authorize and validate every sensitive write in the trusted service, use server timestamps and immutable publication records, and record an audit trail for changes and removals. Enforce service-account IAM for server SDK access and test allow and deny cases with the Firebase emulator. [Firestore rule conditions](https://firebase.google.com/docs/firestore/security/rules-conditions) · [Security Rules testing](https://firebase.google.com/docs/rules/unit-tests)
3. **Delivery and scheduling.** Add a server scheduler with retry and duplicate protection for activation and expiry. Connect FCM to authorized recipient devices and integrate an approved SMS provider with consent, delivery-status callbacks and failure handling. Confirm emergency delivery policy with the Panchayat before enabling real dispatch. Keep push payloads free of private information. [FCM for Flutter](https://firebase.google.com/docs/cloud-messaging/flutter/get-started)
4. **Data protection and usability.** Add App Check as a complement to identity and rules. Define retention, deletion and incident response for real resident data. Translate interface and civic content with regional reviewers, then check TalkBack and low-cost physical Android devices. The demo saves a preferred language, displays English and uses the device clock and local sample data. [Firebase App Check](https://firebase.google.com/docs/app-check)
5. **Android release.** Assign the production application ID and configure production signing when packaging for distribution. The existing Gradle files use a sample application ID and debug signing. The audit used the debug build.

Firebase, FCM, SMS and cross-device synchronization are outside the offline phase. The on-screen code and local role checks demonstrate the workflow. They cannot establish real identity, Panchayat membership or production authorization.
