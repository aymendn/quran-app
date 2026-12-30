# background_downloader 9.8.1, patched

A copy of [background_downloader](https://pub.dev/packages/background_downloader)
9.8.1 (BSD license, see `LICENSE`) without its examples, docs and tests.

**Why:** when a resumed download can't connect, the original forgets what was
already downloaded and starts from zero. Losing the connection for a few seconds
at 90% of a 250 MB file means downloading all of it again.

**What changed:** search for `PATCH(quran-app)`

- `android/.../DownloadTaskRunner.kt`, `prepResumeAfterFailure`
- `lib/src/desktop/download_isolate.dart`, `doDownloadTask`

iOS is not affected; the system resumes downloads itself there.

`integration_test/downloads_test.dart` covers it ("a longer outage does not lose
progress"). Once a release fixes this, go back to the pub.dev version in
`pubspec.yaml` and delete this folder.
