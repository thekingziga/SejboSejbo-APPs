# iOS app: from this repo to the App Store

Everything that can be prepared without a Mac is done. **Nothing here has been
built with Xcode since these changes (2026-12-24)**, so expect to fix a thing or
two on the first build. Tick the boxes as you go; whoever continues can see
where it stopped.

| | |
| --- | --- |
| Bundle ID | `fyi.sejbosejbo` (permanent once published; Android's differs on purpose) |
| Version | from `pubspec.yaml`, currently 1.18.4 (30) |
| Minimum iOS | 15.0, iPhone and iPad |
| Flutter | 3.47.7 |
| Branch | `live` for App Store builds |

## Already prepared

- Camera and photo permission texts. Without them iOS closes the app when
  someone taps the camera button.
- `sejbosejbo://` links, and `https://sejbosejbo.fyi/post/...` links for release
  builds (`ios/Runner/Runner.entitlements`).
- The export-compliance answer (only standard HTTPS), so App Store Connect does
  not ask on every upload.
- Tips: the app now sends Apple's transaction ID, which is what the server looks
  up. It used to send the whole receipt, so every iPhone tip would have failed.
- `tool/build_ios_release.sh`, which checks the setup and builds the `.ipa`.

## 1. What you need

- [ ] A Mac on macOS 15.6 or newer, with **Xcode 26 or newer** from the App
      Store. Apple refuses uploads from older versions.
- [ ] To try it on your own iPhone: any free Apple ID.
- [ ] For TestFlight, the App Store, notifications and post links: the **Apple
      Developer Program**, about 99 EUR a year. Approval can take days, so start
      with this.

## 2. Set up the Mac

Open Xcode once so it installs its parts, then in Terminal:

```bash
sudo xcode-select -s /Applications/Xcode.app
sudo xcodebuild -license accept
mkdir -p ~/dev && cd ~/dev
git clone --depth 1 --branch 3.47.7 https://github.com/flutter/flutter.git
echo 'export PATH="$HOME/dev/flutter/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
git clone --branch live https://github.com/thekingziga/SejboSejbo-APPs.git
cd SejboSejbo-APPs
flutter doctor
flutter pub get --enforce-lockfile
flutter test
```

- [ ] `flutter doctor` shows a tick for Xcode. Android warnings do not matter.
- [ ] If it asks for CocoaPods: `brew install cocoapods`. The plugins should all
      come through Swift packages, so it may not.

## 3. Run it

Simulator first; it needs no account:

```bash
open -a Simulator
flutter run --dart-define=API_BASE_URL=https://sejbosejbo.fyi
```

Without the `--dart-define` part the app shows sample posts.

Then your iPhone:

- [ ] Connect it by cable, tap Trust, and switch on Settings > Privacy &
      Security > Developer Mode.
- [ ] `open ios/Runner.xcworkspace`, then Settings > Accounts, and sign in.
- [ ] `cp ios/Flutter/Signing.xcconfig.example ios/Flutter/Signing.xcconfig` and
      put your Team ID in it. That file stays out of git.
- [ ] Run the same `flutter run` command and pick the iPhone. The first time,
      allow yourself under Settings > General > VPN & Device Management.

A free account can run debug builds only, and they expire after 7 days. Post
links and notifications need the paid account and a release build.

**Check on the iPhone:** camera and photo upload, video plays and seeks, voting,
comments, sharing, marketplace login and chat, Slovenian, and
`sejbosejbo://post/1` typed into Safari.

## 4. Register the app (paid account)

- [ ] developer.apple.com > Identifiers: add App ID `fyi.sejbosejbo` with **Push
      Notifications** and **Associated Domains** switched on.
- [ ] App Store Connect > My Apps: new app, iOS, that bundle ID.

**Post links.** On the website server, set `APPLE_TEAM_ID` to your Team ID in the
site's `.env` and recreate the container.

- [ ] `https://sejbosejbo.fyi/.well-known/apple-app-site-association` shows JSON
      (404 until then). Do this **before** installing the build: iPhones remember
      the answer.

**Notifications.** Apple delivers them through the same Firebase project.

- [ ] developer.apple.com > Keys: create an **APNs** key. The `.p8` file can be
      downloaded once. Keep it out of git.
- [ ] Firebase console > Project settings: add an iOS app with bundle ID
      `fyi.sejbosejbo`, and upload the `.p8` under Cloud Messaging.
- [ ] Download `GoogleService-Info.plist` and drag it onto the **Runner** folder
      *in Xcode*, with "Copy items" and the Runner target ticked. Copying it in
      Finder is not enough.

**Tips (optional, can come later).** Without this the tip screen stays hidden.
See the Apple part of `PAYMENTS_SETUP.md`. The website then needs
`APPLE_IAP_PRIVATE_KEY`, `APPLE_IAP_KEY_ID` and `APPLE_IAP_ISSUER_ID`. For
TestFlight purchases it also needs `APPLE_IAP_SANDBOX=true`, which must be
removed before the real release.

## 5. Build and upload

```bash
bash tool/build_ios_release.sh
```

If signing fails the first time, open `ios/Runner.xcworkspace`, select Runner >
Signing & Capabilities, and let Xcode create the profile. Then run it again.

- [ ] Upload `build/ios/ipa/*.ipa` with Apple's free **Transporter** app.
- [ ] After 10-30 minutes it appears under TestFlight. Install it and repeat the
      checks from step 3, plus a post link from Messages and a notification.

Every upload needs a higher build number: the `+30` in `pubspec.yaml`. It is
shared with Android.

## 6. Before sending it to review

- [ ] Screenshots for iPhone and iPad. Texts are in `STORE_LISTING.md`.
- [ ] Privacy policy `https://sejbosejbo.fyi/privacy`, support
      `https://sejbosejbo.fyi/support`.
- [ ] App Privacy form: email address, name and messages (marketplace), photos,
      videos and other user content, device ID, and purchases if tips are on. No
      tracking. Compare it with the privacy policy.
- [ ] Age rating: answer honestly that people post content nobody has seen first.

**Likely reasons for rejection:**

1. **The reviewer cannot log in.** Marketplace login sends a code by email, and
   reviewers cannot read it. Either give them an email account they can open, or
   attach a video of the marketplace and explain it in the notes.
2. **User content (guideline 1.2).** Apple wants filtering, reporting, blocking
   and a contact. Uploads are screened, everything can be reported, and
   marketplace users can be blocked. Posts are anonymous, so their authors
   cannot be blocked in the app. Mention the screening in the notes.
3. **Looks like a website (guideline 4.2).** Point out uploads with cropping,
   notifications and chat.

## Known gaps on iPhone

- Videos are picked from the Files app, not from Photos. Most iPhone videos are
  in Photos, so this is worth improving first.
- iPhones may not play WebM or OGG posts; the app then shows its error message.

## Doing it over SSH

On the Mac: System Settings > General > Sharing > **Remote Login**. Then most of
this can be run from another computer: `flutter pub get`, `flutter test`,
simulator builds and the release script.

These need someone at the Mac: installing Xcode, signing in with the Apple ID,
the first signing in Xcode, dragging in the plist, and trusting the iPhone.

Signing over SSH also needs the keychain open in that session. It asks for the
Mac password; type it yourself and never put it in a script:

```bash
security unlock-keychain ~/Library/Keychains/login.keychain-db
```
