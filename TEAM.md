# Reading Tracker — team contract

## Owners

| Area | Implementation owner | Independent reviewer |
|---|---|---|
| `lib/features/catalogue`, `test/features/catalogue` | Daniyal | Not assigned |
| `lib/features/shelf`, `test/features/shelf` | Daniyal | Not assigned |
| `lib/features/account`, `test/features/account` | Daniyal | Not assigned |
| `lib/core/api`, `test/core/api`, `backend` | Daniyal | Not assigned |
| `lib/core/storage`, storage tests, shared widgets and routes | Daniyal | Not assigned |
| `lib/main.dart`, environment, platforms, signing and release | Daniyal | Not assigned |

This is the individual implementation. A second owner, their end-to-end feature, peer review and commit share require a real partner.

## Workflow

Implementation is on `feature/reading-tracker`. The review target is `main`; the peer reviews the feature diff and the author addresses the comments before merge. A release tag identifies the tested source even while its PR is open.

## Contributions

Run `git shortlog -sn HEAD` on defence day. All implementation commits currently have one author; the two-person 35% threshold is not met.

Snapshot after the 1.0.1 cache change:

```text
$ git shortlog -sn de8450b
     6  Daniyal
```

## Decisions

- **Catalogue:** Open Library, `https://openlibrary.org/search.json`; request work and edition fields together. — Daniyal
- **Shelf:** local `json-server` 1.0.0-beta.3, `http://127.0.0.1:3000/entries` on the laptop and `http://10.0.2.2:3000/entries` from an Android emulator in debug. — Daniyal
- Each shelf deployment is a single reader's mock workspace; it is not a multi-tenant account service. — Daniyal
- A physical phone uses the reader's HTTPS deployment of the same resource; no shared writable public workspace is shipped. — Daniyal
- Use demo sign-in and a random per-device session, and send that session only to the chosen shelf host. — Daniyal
- HTTP clients own wire errors; a widget does not inspect a response status or token. — Daniyal
- Search results go into Documents, the session into secure storage, appearance into preferences. — Daniyal
- The edit form waits for the saved representation, including the server-assigned ID. — Daniyal
- Keep per-version Dart symbols next to their APK, outside git. — Daniyal
