# Team Agreement

## Members and ownership

Partner identity was not included in the supplied request. Replace the placeholders below before submission; no partner, email, contribution, or ownership is assumed here.

| Member | GitHub / email | Feature ownership | Reviewer |
|---|---|---|---|
| Bekzat Zhumamurat (repository Git identity) | BekaZhumamurat77@gmail.com | Feature ownership not verified | Partner to be named |
| [Partner name required] | [GitHub and email required] | Feature ownership not verified | Bekzat Zhumamurat |

Feature ownership and reviewer assignments remain unconfirmed. Assign one named owner and one other reviewer to every folder under `lib/` and `test/` before defence.

## Workflow

Use `feature/<short-name>` branches. Open a pull request for every change to `main`; the other member reviews it, leaves a substantive comment, and merges only after checks pass. The current repository history is preserved. Populate the contribution section from `git shortlog -sn` on the defence date; do not estimate percentages.

## APIs

- Catalogue: Open Library Search API, `https://openlibrary.org/search.json`.
- Collection: MockAPI.io resource, `https://<project-id>.mockapi.io/books` (project not provisioned). Set `COLLECTION_HOST` to the actual project host. Until that is configured, use fake mode.
- Login: DummyJSON demo login endpoint `https://dummyjson.com/auth/login`; credentials are for its public demo only. Fake mode uses a local demo session.

No MockAPI project, API key, response capture, or Postman screenshot has been created. Create the resource with `id`, `title`, `author`, `description`, `status`, `totalPages`, `pagesRead`, `rating`, `review`, and `dateAdded`, then save genuine request/response captures in `docs/`.

## Architecture decisions

Decision owners are pending the team discussion. These statements describe current implementation choices, not attributed contributions.

| Decision | Owner |
|---|---|
| Open Library supplies a searchable public book catalogue. | [Assign member] |
| Collection entries use a separate CRUD resource. | [Assign member] |
| `ApiClient` centralizes HTTPS, status mapping and bearer headers. | [Assign member] |
| Repositories separate wire data from ChangeNotifier state. | [Assign member] |
| Fake repositories support offline defence and deterministic tests. | [Assign member] |
| Only a network failure enables catalogue cache fallback. | [Assign member] |
| Secure storage holds the authentication token; preferences hold display settings. | [Assign member] |
| Application documents storage holds the catalogue cache. | [Assign member] |

## Contributions and reviews

No pair contributions, review comments, PRs, or GitHub releases are claimed in this file. Add dated evidence from GitHub and `git shortlog -sn` after it exists.
