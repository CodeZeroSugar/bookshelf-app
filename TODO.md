# Follow-ups

## Migrate plugins to Built-in Kotlin (AGP 9)

Flutter will eventually fail builds whose plugins apply the Kotlin Gradle
Plugin (KGP). On Flutter 3.44 this is only a build warning, so it does not
block the near-term Play Store release.

Plugins currently applying KGP (resolved versions): file_picker 10.3.10,
mobile_scanner 7.4.0, package_info_plus 8.3.1, share_plus 12.0.2.

Do this once Flutter starts enforcing Built-in Kotlin and the newer plugin
majors are stable (after the first release):

1. Set `android.builtInKotlin=true` in `android/gradle.properties`.
2. Upgrade to built-in-Kotlin plugin majors:
   - file_picker 11.x (uses built-in Kotlin under AGP 9; requires step 1)
   - share_plus 13.x
   - package_info_plus 10.x
   - mobile_scanner — check for a newer release
3. Adjust the app module's Kotlin wiring (drop the KGP the Flutter template
   auto-applies once built-in Kotlin is enabled).
4. `flutter analyze`, full test suite, debug + release builds, manual pass.

Note: newer majors may change Dart APIs (file_picker 11 moved
`FilePicker.platform` to a static `FilePicker.pickFiles`).
