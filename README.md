<p align="center">
  <img src="docs/design/screenshots/redesign/icon.png" width="96" alt="PrivNote icon">
</p>

<h1 align="center">PrivNote</h1>

<p align="center">
  <b>Chat with your own documents, offline, on your own machine.</b><br>
  A native macOS and Windows research app with grounded answers and inline citations.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-14%2B-black.svg" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Windows-10%2F11-0078D6.svg" alt="Windows 10/11">
  <img src="https://img.shields.io/badge/Swift-6-F05138.svg" alt="Swift 6">
  <img src="https://img.shields.io/badge/.NET-10-512BD4.svg" alt=".NET 10">
</p>

---

PrivNote is a desktop app for asking questions about your own files. Add PDFs, Word, PowerPoint and Excel documents, Markdown, plain text or web pages. PrivNote chunks and embeds them locally, finds the passages that answer your question, and streams back an answer. Every claim has a clickable `[N]` citation that opens the exact source excerpt.

With a local model running through [Ollama](https://ollama.com), nothing you add ever leaves your computer. No account, no upload, no telemetry, no subscription.

## Why PrivNote

Cloud research assistants are convenient, but they are the wrong tool for confidential material like contracts, medical records, interview transcripts, unpublished research and internal reports. Once you drop those into a browser, they live on someone else's server.

PrivNote keeps the same workflow (a notebook of sources, a chat on top, citations you can verify) with three hard rules:

1. **Local by default.** Parsing, chunking, embedding, retrieval, storage and generation all run on your device.
2. **No answer without evidence.** Every statement is tied to a retrieved passage you can open and read.
3. **Native, not a browser in a box.** It uses SwiftUI on macOS and WinUI 3 on Windows, so it starts fast and feels like part of the operating system.

## Screenshots

| Chat with `[N]` citations | Sources panel |
| --- | --- |
| ![Chat workspace](docs/design/screenshots/redesign/chat-light.png) | ![Sources panel](docs/design/screenshots/redesign/sources.png) |

| Notes as full documents | Settings |
| --- | --- |
| ![Note editor](docs/design/screenshots/redesign/note-editor.png) | ![Settings](docs/design/screenshots/redesign/settings.png) |

More screenshots, in light and dark mode, are in `docs/design/screenshots/`.

## Features

**Notebooks and sources**
- Separate notebooks per project, each with its own sources, chats and notes.
- Ingests PDF, TXT, Markdown, DOCX, PPTX, XLSX and live web URLs.
- Excel workbooks are read as sheet names plus cell coordinates (`A1: …`). Cached formula results and date serials are kept as annotated values. Formulas are not evaluated, and scanned PDFs are not OCR'd.
- **Folder sources:** add a directory once and it stays part of the notebook. PrivNote can watch it for changes, rescan it on demand ("Scan now" / "Verify all") and reconcile it after a restart. Per-folder rules control included file types, ignored paths, extraction limits and a Windows-1250 fallback for legacy text files.
- The coverage view separates searchable files from pending, failed, skipped and missing ones, so you always know what the model can actually see.

**Retrieval**
- Hybrid search: cosine similarity over local embeddings, combined with SQLite FTS5 / BM25 keyword search using Reciprocal Rank Fusion. Results match on meaning and on exact strings like names, part numbers and error codes.
- Each search branch pulls a wider candidate pool (`fetchK = 32`), then the context is trimmed to the passages that fit (`topK = 16`).
- You set the chat scope: the whole notebook, specific folders, a saved source set or a few individual files.
- If you re-index with a different embedding model, the new index builds in the background while the current one keeps answering queries.

**Answers you can check**
- Answers stream in as Markdown with inline `[N]` chips. Clicking one shows the cited excerpt and jumps to the source.
- Saved citations keep the full excerpt and the document revision they came from. They stay readable after a restart, after the file changes, and after it is deleted.
- Before you send a question, the context preview shows exactly what the model will receive: scope and coverage, a relative-path map of folder sources, the cited excerpts labelled by language, your instructions and the question.
- Suggested follow-up questions and a one-line summary for each source.

**Notes and transformations**
- WYSIWYG note editor with autosave, version history and file attachments. Save any AI answer as a note in one click.
- Notes are indexed and searched alongside your sources, so your own writing becomes usable context.
- Transformations run a prompt template over a source and save the output as a note. Built-in templates cover Summary, Key points and Entities, and you can add your own. Batch runs and history are included.
- Export a note to Markdown or PDF, export a notebook as a ZIP archive, or back up and restore the whole database.

**Models**
- Run models locally with Ollama, or bring your own key for Anthropic or OpenAI. You can also use any OpenAI-compatible endpoint (LM Studio, vLLM, OpenRouter, Groq, Mistral, Together) or an OpenWebUI server on your network.
- Embeddings only use embedding-capable providers (Ollama, OpenAI, OpenAI-compatible). Anthropic and OpenWebUI are chat-only. Changing the chat provider never silently changes the embedding provider behind your index.
- Enter model IDs manually for servers that can't list their models, and set context and output-token limits per model.
- API keys are stored in the operating system's credential vault (macOS Keychain, Windows Credential Manager), never in the database or in plain-text files.

**Also in the box**
- Global search across every notebook, tags on sources, reusable source sets, and personas (saved presets of instructions, sources and model).
- Local language detection for Czech, Slovak, English and German using a small bundled model, with no network call.
- Opt-in web search. Results are added to the user message rather than the system prompt to reduce the risk of prompt injection.
- English and Czech interface, independent of the languages in your documents.
- Keyboard shortcuts: `⌘N` / `Ctrl+N` new chat, `⌘K` / `Ctrl+K` search, `⌘,` settings.

## How it works

```text
file / URL
   ↓  extract        PDF, Office, HTML, Markdown, text → plain text + structure
   ↓  chunk          overlapping windows, per-source metadata and revision id
   ↓  embed          local embedding model (default: nomic-embed-text)
   ↓  store          single SQLite database: chunks, vectors, FTS5 index, notes, chats

question
   ↓  retrieve       vector search (fetchK 32) ⊕ BM25 (fetchK 32) → RRF → topK 16
   ↓  pack           scope + coverage + path map + excerpts + instructions + question
   ↓  generate       Ollama / Anthropic / OpenAI / compatible endpoint, streamed
   ↓  cite           answer spans mapped back to chunk ids → [N] chips
```

## Install

Download the latest build from [Releases](../../releases), or build from source using the steps below.

**macOS 14 (Sonoma) or later**
1. Open the `.dmg` and drag **PrivNote** to Applications.
2. On first launch, PrivNote detects Ollama and helps you download the default models (`llama3.2:3b` + `nomic-embed-text`, about 5 GB).

**Windows 10 (1809+) or Windows 11**
1. Run the setup `.exe`. The build is self-contained and installs the WebView2 runtime if it is missing.
2. For local AI, install [Ollama](https://ollama.com). For cloud AI, add an API key in Settings.

### First-launch warnings

Releases are not signed with a paid Apple or Microsoft developer certificate, so your operating system shows a warning the first time you open the app.

- **macOS:** right-click PrivNote in Applications → **Open** → **Open**. If there is no Open button, go to System Settings → Privacy & Security and click **Open Anyway**. If the quarantine flag won't clear, run:

```bash
xattr -dr com.apple.quarantine "/Applications/PrivNote.app"
```

- **Windows:** when SmartScreen shows "Windows protected your PC", click **More info** → **Run anyway**.

Every release file includes a GitHub build-provenance attestation, signed through Sigstore and recorded in a public transparency log. Use it to confirm the file was built by this repository's release workflow:

```bash
gh attestation verify PrivNote-v0.15.0-macos.dmg --repo Meghpatel005/Privnote
```

## Build from source

**macOS** requires Xcode 16+ (Swift 6).

```bash
swift run PrivNoteApp          # run the app
swift test                     # unit tests

# retrieval evaluation harness
mkdir -p artifacts/baseline
swift run privnote-eval --embedder lexical --out artifacts/baseline/retrieval-lexical.md
```

If Command Line Tools is your selected toolchain, put `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` in front of each command.

To package the app, run `tools/macos/build-app.sh`, then `tools/macos/build-dmg.sh`.

**Windows** requires the .NET 10 SDK and the Windows App SDK / WinUI 3 workload.

```bash
dotnet restore windows/PrivNote.sln --locked-mode
dotnet build  windows/PrivNote.sln -c Release
```

NuGet dependencies are pinned in `packages.lock.json`. Restoring in locked mode makes the build fail if the lockfile drifts, instead of upgrading packages silently. Installer packaging is covered in `docs/windows-build.md`.

## Architecture

Both platforms share one design and one data model, each built natively.

| | macOS | Windows |
| --- | --- | --- |
| UI | SwiftUI (`PrivNoteApp`) | WinUI 3 |
| Core | `PrivNoteCore` Swift package | .NET 10 class library |
| Storage | SQLite via GRDB | SQLite |
| Tooling | `privnote-eval` CLI | same eval fixtures |
| Database | `~/Library/Application Support/PrivNote/db.sqlite` | `%LOCALAPPDATA%\PrivNote\db.sqlite` |

On each platform, the core layer handles storage, ingestion, embedding, hybrid retrieval, the chat engine, transformations and provider clients. The UI layer is deliberately thin, which keeps both platforms in sync on features and interface text.

Retrieval quality notes and the evaluation method are in `docs/eval/README.md`. Release checklists are in `docs/release/`, and the roadmap is in `docs/roadmap.md`.

## Privacy

- Source text, chunks, embeddings, notes and chat history are stored in one local SQLite file. Nothing is synced.
- API keys are stored in the operating system's credential vault, not in the database.
- PrivNote only goes online when you ask it to: fetching a web URL you add as a source, an optional daily update check against `api.github.com` (you can turn it off, and it sends no personal data), optional web search, and calls to a cloud or network provider you set up yourself.
- With Ollama as the provider, PrivNote makes no AI calls outside your device.
- No analytics, no crash reporting, no account.

## Roadmap

- OCR for scanned PDFs and image sources.
- Chat across notebooks, with answers showing which notebook each source came from.
- A reranking step on top of RRF, measured against the existing evaluation set.
- Exports that keep citations: notes that carry their sources into Markdown and PDF.
- More interface languages.

## Contributing

Issues and pull requests are welcome. Before you open a PR:

1. Run `swift test` (macOS) and `dotnet test` (Windows), and make sure both pass.
2. Keep the platforms in sync: a user-visible change on one platform needs a matching issue or implementation for the other.
3. If you change retrieval, include before-and-after numbers from `privnote-eval` in the PR description.
4. Follow the existing code style. Don't add a new third-party dependency without a short explanation in the PR.

Bug reports are most useful when they include your OS version, the provider and model you're using, and whether the source was a file, a folder or a URL.
