# PrivNote

> A free, open-source, **offline alternative to Google NotebookLM** for
> **macOS** and **Windows**. Chat with your own PDFs, Office documents, and web
> pages and get answers with inline citations — privacy-first and local-first,
> with everything running on your machine. Powered by [Ollama](https://ollama.com).

![Platforms](https://img.shields.io/badge/platform-macOS%20%7C%20Windows-lightgrey)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

macOS `.dmg` · Windows `.exe`

If PrivNote is useful to you, please ⭐ **star the repo** — it helps others find it.

![PrivNote — chat with your own sources, fully on your machine](docs/screenshots/demo.gif)

---

## What is it?

PrivNote is a native desktop app for **grounded research over your own
sources**. Drop in PDFs, Office documents, web pages, and plain text; the app
chunks and embeds everything **locally**, then lets you ask questions and get
answers with inline `[N]` citations that link straight back to the exact
snippet they came from.

The core idea: a NotebookLM-style workflow where **your documents never leave
your machine unless you explicitly choose a cloud model**. Embeddings,
retrieval, notes, and the database are all local. Both platforms stay
local-first with Ollama, and can optionally connect a cloud provider
(Anthropic, OpenAI), any OpenAI-compatible endpoint (e.g. LM Studio), or an
OpenWebUI server on your network when you want a stronger model.

It ships as two native codebases sharing one design and data model:

| Platform | Stack | AI providers |
|---|---|---|
| **macOS** 14+ | Swift 6 · SwiftUI | Ollama (local) · Anthropic · OpenAI · any OpenAI-compatible endpoint · OpenWebUI |
| **Windows** 10/11 | .NET 10 · WinUI 3 | Ollama (local) · Anthropic · OpenAI · any OpenAI-compatible endpoint · OpenWebUI |

---

## Why PrivNote? (vs. Google NotebookLM)

|  | **PrivNote** | Google NotebookLM |
|---|---|---|
| Where it runs | Your machine (native desktop app) | Cloud / browser |
| Your documents | Never leave your device (with Ollama) | Uploaded to Google |
| Works offline | ✅ Yes | ❌ No |
| Cost | Free & open source (MIT) | Free tier, Google account required |
| AI model | Local (Ollama) or bring your own key | Google models only |
| Platforms | Native macOS & Windows | Web only |

If you want NotebookLM-style "chat with your sources, get citations" but
**without sending your files to the cloud**, PrivNote is built for that.

---

## Screenshots

*macOS app with the 0.15 redesign, showing demo notebooks (light mode; dark
mode and every surface in [`docs/design/screenshots/redesign/`](docs/design/screenshots/redesign/)).*

| Chat-first workspace with `[N]` citations | Right panel — Sources |
|:---:|:---:|
| ![Conversation](docs/design/screenshots/redesign/conversation-light.png) | ![Sources panel](docs/design/screenshots/redesign/panel-sources-light.png) |
| **Note as a document — editor, history, Markdown/PDF export** | **Settings window** |
| ![Note document](docs/design/screenshots/redesign/note-document-light.png) | ![Settings](docs/design/screenshots/redesign/settings-providers-light.png) |

---

## Features

- **Chat-first workspace (new in 0.15)** — a calm, Codex-style layout on both
  platforms: notebooks and their chats in the sidebar (⌘N / Ctrl+N new chat,
  ⌘K / Ctrl+K search), the conversation in the middle with Markdown answers
  and a composer card (+ menu, scope / persona / model chips, context
  preview, Send that turns into **Stop** while an answer streams), and a
  collapsible right panel for Sources, Notes, Context and Citations. Notes open
  as full documents, Settings is its own window (macOS, ⌘,) or page
  (Windows), and chats can be renamed from the sidebar or the title bar.
- **Notebooks** — organise research into separate projects.
- **Sources** — ingest PDF, TXT, Markdown, web URLs, and Word / PowerPoint /
  Excel, or add a whole folder (see below). Each source is chunked and
  embedded locally. Excel workbooks are read as sheet names plus cell
  coordinates (`A1: …`); cached formula results and date serials are kept as
  annotated values — formulas are not evaluated and there is no OCR for
  scanned PDFs.
- **Chat with citations** — ask questions across your sources; answers stream
  in with clickable `[N]` chips that reveal the cited excerpt. Scope a chat to
  the whole notebook, or to any mix of folders, source sets and individual
  files.
- **Hybrid retrieval** — semantic search (cosine similarity over local
  embeddings) fused with keyword search (SQLite FTS5 / BM25) via Reciprocal
  Rank Fusion, so both meaning and exact terms are matched. Each branch
  fetches its own wider candidate pool (`fetchK`, 32) before the answer is cut
  to the passages that fit (`topK`, 16).
- **Notes** — a TipTap WYSIWYG editor with autosave, version history, and file
  attachments. Write by hand or save any AI answer as a note. Notes are
  auto-indexed and searchable alongside sources.
- **Transformations ("AI tools")** — run a prompt template over a source and
  store the result as a note. Built-in templates (Summary, Key points,
  Entities) plus your own custom prompts, with batch runs and history.
- **Follow-up suggestions & per-source summaries** — the chat surfaces
  suggested follow-up questions and one-line summaries for each source.
- **Multi-provider AI** — chat through Ollama, Anthropic, OpenAI, any
  OpenAI-compatible server or an OpenWebUI server on your network.
  Embeddings use embedding-capable providers only (Ollama, OpenAI,
  OpenAI-compatible); Anthropic and OpenWebUI are chat-only, and switching the
  chat provider never silently changes the embedding provider. Presets for
  common OpenAI-compatible servers (LM Studio, vLLM, OpenRouter, Groq,
  Mistral, Together), a manual model ID when a server cannot list its models,
  and per-model context / output-token limits. Keys are stored in the OS
  credential vault (macOS Keychain / Windows Credential Manager), never in the
  database.
- **Optional web search** — opt-in web results injected as user-message
  context (kept out of the system prompt to limit prompt injection).
- **Export / import / backup** — export a single note to Markdown or a whole
  notebook to a ZIP archive; back up and restore the full database.
- **Global search, tags, source sets & personas** — search across all
  notebooks, tag sources, save reusable source sets for scoped chat, and keep
  named presets of instructions, sources and model.
- **Bilingual UI** — English and Czech. The app starts in English; switch the
  language in Settings. (UI language is independent of the document languages
  detected below.)

### Folder chat and multilingual evidence

Add a folder once and it stays part of the notebook: it can be watched for
changes, rescanned on demand ("Scan now" / "Verify all") and is reconciled
after a restart. Folder rules control included file types, ignored paths,
extraction limits and a Windows-1250 fallback for legacy Czech text files.
Coverage shows searchable files separately from pending or failed refreshes,
skipped and missing files, and the Sources list groups files under their
folder.

PrivNote detects **Czech, Slovak, English and German** locally (a small
bundled model, no network). Before each answer it prepares a *context pack*:
scope and coverage, a relative-path map of the folder, the cited excerpts
labelled with their language, your instructions and the question. The
**context preview** shows exactly what will be sent, and **Overview** gives an
explicitly sampled, excerpt-based view of a folder rather than an exhaustive
summary. Saved citations keep their full excerpt and document revision, so
they stay readable even after the source changes.
