# Security Policy

## Reporting a vulnerability

Please **do not** open a public issue for security vulnerabilities.

Report them privately via the GitHub Security Advisory tab of this
repository (Security → Report a vulnerability), or email the maintainers
at the address listed on the repository profile.

You should receive a response within 5 business days. If the issue is
confirmed, a fix and coordinated disclosure will be prepared before public
disclosure.

## Scope

- The Dart plugin API and its MethodChannel transport (`lib/`)
- The Android native implementation (`android/`)
- The example app and CI workflow

## Out of scope

- The upstream NewPipe Extractor library (`org.schabi.newpipe.extractor`)
  — report issues there to
  [TeamNewPipe/NewPipeExtractor](https://github.com/TeamNewPipe/NewPipeExtractor)
- Vulnerabilities in the services the library extracts from
