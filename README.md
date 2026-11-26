# GramConnect

GramConnect is an offline Android demo of a village notice board. Residents browse notices for their village and set their alert preferences. Panchayat administrators draft, publish, schedule, edit and delete notices for their own Panchayat.

## Run the demo

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d emulator-5554
flutter test integration_test/gramconnect_flow_test.dart -d emulator-5554
```

Use the installed Flutter SDK with Dart 3.14 or later and a configured Android emulator. The device ID in the example is the one used for the audit.

## Demo accounts

| Account | Demo mobile number |
| --- | --- |
| Ramesh Verma, Rampur resident | `9000000001` |
| Sunita Devi, Sundarpur administrator | `9000000002` |
| Meera Singh, Anandpur administrator | `9000000003` |

Choose the appropriate sign-in screen, request a demo code and enter the four digits shown on screen. A different valid fictional number opens resident registration after verification. Choose a Panchayat and a village to finish. Administrator accounts come from the demo fixtures.

Use fictional details. The code appears on the device and demonstrates the sign-in flow. GramConnect does not contact these numbers. Notices, resident profiles and preferences persist in this app installation. A fresh app process requires sign-in. In-app alerts are entries in the app’s Notifications screen. SMS selections record an option for demonstration.

Publication dates and expiry use India time. A future publication date starts at midnight IST. The “Valid through” date is inclusive. Published notices appear on the notice board even if optional alerts are off.

## Project structure

- `lib/app` owns the app entry, route checks and themed components.
- `lib/core/services` contains demo verification, scoped notice operations, sample data and local storage.
- `lib/screens` contains the resident and administrator workflows.
- `test` and `integration_test` cover service, widget and Android behavior.
- `gramconnect_design_system.md` and the 12 Stitch HTML exports are the design references.

See the [audit report](audit/GRAMCONNECT_AUDIT.md) for verification details and the Firebase work required before a field pilot.
