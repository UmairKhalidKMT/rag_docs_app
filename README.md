# RAG Docs

[![Flutter Web](https://img.shields.io/badge/Flutter-Web-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![State: GetX](https://img.shields.io/badge/State-GetX-6366F1)](https://pub.dev/packages/get)

**A Flutter web client for a document Q&A (RAG) API.** Pick an indexed PDF, ask a question in plain language, and get an answer with the pages it came from, or a clear "no answer found".

It talks to the [RAG Document QA API](https://github.com/UmairKhalidKMT/rag-document-qa) and scopes every question to the document you picked.

## Demo

[![Watch the demo on YouTube](docs/screenshots/answer.png)](https://youtu.be/EosABjfRU80)

There is no public hosted API, so the demo shows the app running against a local backend.

**Screenshots**

| Documents | Answer with sources | No answer found |
|---|---|---|
| ![Document list](docs/screenshots/documents.png) | ![Answer with sources](docs/screenshots/answer.png) | ![No answer found](docs/screenshots/abstained.png) |

## What it does

- **Lists the indexed documents** with the number of chunks and pages the API has stored for each.
- **Scopes every question to one document.** The app sends the document's filename with each query, so answers come only from the text you picked.
- **Shows where an answer came from** as page chips, so you can open the PDF and check the claim.
- **Says "I don't know" honestly.** When the document has no answer, you see that plainly instead of a made-up one.
- **Keeps working when parts of the system fail.** Each failure mode has its own state (see below).
- **Adapts to the screen.** On wide screens the document details and the question panel sit side by side. On narrow screens they stack.

## Every kind of answer has its own look

| API status | What you see |
|---|---|
| `ok` | The answer text, followed by the pages it was retrieved from |
| `abstained` | An amber banner: "No answer found in this document" |
| `degraded` | An amber banner: "Answer generation is unavailable", plus the most relevant pages |
| Network or server error | A red banner with a readable message (for example, "Cannot reach the server") |

Choosing a different document clears the previous answer, so you never see a reply next to the wrong document.

## Quick start

**You need:** the Flutter SDK (stable channel, Dart 3 or newer) and a running copy of the API.

**1. Start the API.** Follow the setup in the [API repository](https://github.com/UmairKhalidKMT/rag-document-qa). It needs a Gemini API key in its `.env`. Locally it is usually:

```powershell
uvicorn src.api.main:app --reload
```

Open `http://localhost:8000/documents` in a browser. A fresh clone of the API indexes only a small sample handbook, so you will see one document. The screenshots use `WHS_Accident_incidentReportingInvestigation.pdf`, which is not included in either repository. To add your own PDF, upload it with `POST /ingest` on the API's Swagger page (`/docs`), sending an `X-API-Key` header if the API has `INGEST_API_KEY` set.

**2. Run the app.**

```powershell
flutter pub get
flutter run -d chrome
```

By default the app talks to `http://localhost:8000`. The fonts (Sora and DM Sans) load from Google Fonts, so the first start needs an internet connection.

**3. Use it from another device on your network (optional).** Start the API so it listens on your network, then point the app at your computer's address:

```powershell
uvicorn src.api.main:app --host 0.0.0.0
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 5000 --dart-define=API_BASE_URL=http://192.168.x.x:8000
```

Replace `192.168.x.x` with your computer's local IP address (find it with `ipconfig`), then open `http://192.168.x.x:5000` on the phone. The address is set at build time, with no trailing slash. Only do this on a network you trust, because the query endpoint has no login.

The API must allow your app's origin (CORS). The API repository allows any origin by default and can be restricted with its `CORS_ORIGINS` setting.

**4. Build for the web.**

```powershell
flutter build web --dart-define=API_BASE_URL=http://localhost:8000
```

## How it's built

The app is split into small layers, and each file has one job:

```
lib/
  main.dart                     App entry, routes
  core/
    config/api_config.dart      API base URL (--dart-define)
    theme/                      Colours, typography, dark theme
  models/                       DocumentItem, QueryResult, QueryStatus
  repositories/rag_repository.dart   The only code that talks to the API
  controllers/                  GetX state: documents, asking a question
  bindings/app_binding.dart     Dependency wiring
  screens/                      Document list, document detail
  widgets/                      Ask panel, answer view, status banner, chips
test/                           Repository tests with a mocked HTTP client
```

- **Models → repository → controllers → bindings → screens.** Screens only draw what the controllers expose. Controllers only talk to the repository.
- **One place for networking.** `RagRepository` turns HTTP responses and failures into typed results and a single `ApiException` with a human-readable message.
- **Reactive state with GetX.** Observable fields drive the UI, and a worker (`ever`) resets the answer when the selected document changes.
- **No secrets in the client.** The app never holds the Gemini key or the ingest key. It only reads documents and asks questions.

### The API it uses

| Endpoint | Purpose |
|---|---|
| `GET /documents` | List indexed documents: `filename`, `chunks`, `indexed_pages` |
| `POST /query` | Ask a question. Body: `question`, `filename`, `top_k`. Returns `answer`, `sources`, `status`, `message` |

## Testing

```powershell
flutter analyze
flutter test
```

The tests exercise `RagRepository` against a mocked HTTP client: parsing documents, mapping the `ok`, `abstained` and `degraded` statuses, sending the question with its document scope, turning API errors into readable messages, and handling an unreachable server.

## Limitations

- **Source chips show retrieved pages, not cited pages.** They list the pages the search retrieved for the question. The answer may not use every one of them.
- **An answer is only as good as retrieval.** If the right passage isn't among the retrieved chunks, the answer can be incomplete or the app will report that nothing was found. Retrieval quality is measured in the API repository.
- **Read-only.** The app doesn't upload documents. Indexing happens through the API.
- **Web only for now.** The project was created for Flutter web.
- **No public hosted API.** Run the backend locally (see Quick start). The demo video shows it working.

## Roadmap

- A setting for how many passages to retrieve (`top_k`)
- Document upload with an API key
- Bundled fonts for fully offline use
- Widget tests for the answer and banner states

## Related

- [rag-document-qa](https://github.com/UmairKhalidKMT/rag-document-qa): the FastAPI, ChromaDB and Gemini service this app talks to, including its evaluation harness.

## License

MIT. See `LICENSE`.

## Author

Built by [Umair Khalid](https://github.com/UmairKhalidKMT).