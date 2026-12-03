# API setup and Postman capture instructions

## Public catalogue

- Search: `GET https://openlibrary.org/search.json?q=pride%20and%20prejudice&limit=24`
- Detail link: `https://openlibrary.org/works/OL...W` (use the `key` returned by the search response).
- Catalogue reads are public. Do not add the saved Bearer token to this request.

In Postman, send the GET search above. Capture a screenshot showing the request URL, `200 OK`, and a response excerpt containing `docs`, `author_name`, and `subject`. Save it as `docs/open-library-search.png`.

## Personal collection backend

The MockAPI project is not provisioned yet. Create a project and a resource named `books`; set `COLLECTION_HOST` to its project host, which has the form `<project-id>.mockapi.io`. The application uses `/books` and does not add `/api/v1`.

Create these resource fields: `title` (string), `author` (string), `description` (string), `status` (string), `totalPages` (number), `pagesRead` (number), `rating` (number), `review` (string), and `dateAdded` (ISO date string). The service supplies `id`.

Postman requests after provisioning:

1. `GET https://<project-id>.mockapi.io/books`
2. `GET https://<project-id>.mockapi.io/books/<id>`
3. `POST https://<project-id>.mockapi.io/books` with `Content-Type: application/json` and this example body:

```json
{
  "title": "The Hobbit",
  "author": "J. R. R. Tolkien",
  "description": "A fantasy novel",
  "status": "Want to read",
  "totalPages": 310,
  "pagesRead": 0,
  "rating": 0,
  "review": "",
  "dateAdded": "2026-12-03T00:00:00.000Z"
}
```

4. `PUT https://<project-id>.mockapi.io/books/<id>` with the complete updated JSON body.
5. `DELETE https://<project-id>.mockapi.io/books/<id>`.

Capture genuine screenshots of the create response (`201`) and delete response (`200` or `204`), plus a GET showing server-stored data. Save as `docs/mockapi-create.png`, `docs/mockapi-delete.png`, and `docs/mockapi-list.png`. Do not create placeholder images or claim screenshots before running these requests.

Update both environment JSON files and `TEAM.md` with the real host. Never add a personal API key or password to Git.
