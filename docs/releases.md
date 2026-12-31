# Releases

Open **Actions → Release → Run workflow** and select the branch to release.
Only a manual run publishes a release. The workflow uses the selected commit
and reads the full version from `pubspec.yaml`. For example, `2.0.0+2` becomes
tag `v2.0.0+2`. An existing tag stops the run.

After all four builds succeed, the workflow fills [the release page](../.github/release-notes.md)
with direct downloads, file sizes, Arabic and English instructions, and
GitHub’s changelog. The links and screenshots stay tied to that release.
The tag keeps the full version. Filenames use a hyphen in place of `+` to
keep download links predictable.
The Windows build has no publisher signature. The macOS app uses ad hoc
signing and is not notarized.

## Android signing

Before the first run, add these repository secrets under **Settings → Secrets
and variables → Actions**. Use the original signing key if this APK must
update an existing installation. Keep a secure backup outside the repository.

| Secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded release keystore |
| `ANDROID_STORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Signing key alias |
| `ANDROID_KEY_PASSWORD` | Signing key password |

From the repository root, upload the keystore without printing it, then
enter the remaining values at the prompts.

```sh
base64 < /path/to/release.jks | tr -d '\n' | gh secret set ANDROID_KEYSTORE_BASE64
gh secret set ANDROID_STORE_PASSWORD
gh secret set ANDROID_KEY_ALIAS
gh secret set ANDROID_KEY_PASSWORD
```

The workflow checks for all four secrets before starting builds. Local
release builds still use the debug key unless `RELEASE_KEYSTORE` points to
a signing file and the three password and alias variables are set.
