# AI Incident Commander

**A real-time, AI-assisted incident bridge that turns live voice conversations into a structured, evidence-auditable command picture.**

The AI Incident Commander joins your operational voice channel on **Agora**, listens to the live conversation, and continuously extracts the signal that matters — confirmed facts, competing hypotheses, field decisions, action items, conflicts and open questions — into a live, human-in-the-loop command dashboard. It keeps humans in charge: the AI organizes evidence, surfaces disagreement, and flags critical decisions, but it never declares a root cause and never executes a destructive action without explicit authorization.

Built for **Agora EchoSphere 2026**, this prototype is fully functional end-to-end: real-time voice rooms, conversational-AI voice agent, live typed and spoken transcription, structured incident state, SLA-aware metrics, and automated post-mortems.

---

## Table of Contents

- [Problem Statement](#problem-statement)
- [Proposed Solution](#proposed-solution)
- [Key Features](#key-features)
- [Planned Utilization of Agora Technologies](#planned-utilization-of-agora-technologies)
- [Expected Impact](#expected-impact)
- [Technical Architecture](#technical-architecture)
- [Demo & Screenshots](#demo--screenshots)
- [Folder & Component Structure](#folder--component-structure)
- [API Reference](#api-reference)
- [Getting Started](#getting-started)
- [Environment Variables](#environment-variables)
- [Free Deployment (Vercel + Neon)](#free-deployment-vercel--neon)
- [Testing](#testing)
- [Hackathon Evaluation Alignment](#hackathon-evaluation-alignment)
- [Documentation](#documentation)
- [Roadmap](#roadmap)

---

## Problem Statement

During an active incident, responders coordinate over real-time voice channels. Critical information is scattered: facts are stated and retracted, hypotheses compete, decisions are made in seconds, and action items are shouted into the air. The result is:

- **Information loss** — no reliable record of what was said, decided, or promised.
- **Conflicting narratives** — different responders leave a call with different mental models of the same incident.
- **Slow triage** — key facts are buried in a wall of talk; MTTA/recovery goals slip.
- **Low accountability** — action items lack owners, deadlines, and follow-through.
- **Post-incident drift** — the post-mortem is reconstructed from memory, not from evidence.

Bridge teams need someone to *listen to the entire channel*, continuously organize what is known, and keep every human accountable — without ever overriding their judgment.

## Proposed Solution

**AI Incident Commander** is an AI co-commander that lives inside the live voice room:

1. **It joins the call.** An Agora-powered, conversational-AI voice agent (and a browser-level AI speaker) attends the incident bridge alongside the team.
2. **It listens everywhere.** Live transcription (browser Web Speech by default, or a pluggable streaming STT server) captures every spoken word; the typed chat channel and the AI agent's own dialogue are also ingested.
3. **It structures the bridge.** An LLM-driven state engine continuously extracts **facts**, **hypotheses**, **decisions**, **action items**, **conflicts**, and **open questions** into a shared, real-time command picture.
4. **It speaks back.** The AI summarizes progress, raises conflicts, asks clarifying questions, and reminds owners of due actions — using the same voice channel humans are already in.
5. **It protects operations.** The AI surfaces disagreement instead of picking a winner, requires human approval before any *critical* action executes, and logs every inference and edit to an immutable audit trail.
6. **It writes the history.** An SLA-aware metrics engine and automated post-mortem generator turn the conversation into a timestamped, evidence-backed incident timeline and a shareable Markdown/JSON report — instantly, after the call ends.

## Key Features

### Real-Time Voice Bridge (Agora RTC)
- Live voice rooms with dynamic audio waveform visualizers and full participant grid.
- Mic mute/unmute, hand-raise, participant presence — and **separate mute/unmute control for the AI's voice**.
- Local track publishing and remote track subscription with automatic participant lifecycle handling.
- Resilient sandbox-simulation fallback so the demo flows even without network credentials.

### AI Incident Commander (Conversational AI Voice Agent)
- A real cloud **Conversational AI agent** that joins the room, listens to the bridge, and responds out loud (Agora Conversational AI with reseller STT/LLM/TTS billed to the Agora project).
- Human-style summary, conflict surfacing, and question asking — audible in the live channel.
- Invite, stop, and voice-mute controls right from the room toolbar.

### AI-Powered Live Analysis
- **Facts** with confidence scoring and explicit verification workflow.
- **Hypotheses** ranked and verifiable — the AI actively *disputes* rather than decides.
- **Decisions** captured with timestamps and rationales.
- **Action items** with owners, deadlines, status transitions, reassignment, and reminders.
- **Conflicts** detected and resolvable; **open questions** tracked to closure.
- Provider-agnostic LLM layer (OpenAI-compatible): works with Groq, Gemini, or any OpenAI-compatible endpoint — or a local Ollama model.

### Command Center UI
- Incident list with search, filters, and status cards.
- Live incident workspace with evidence feeds, timeline, action board, and chat.
- Role-based views with authentication (NextAuth v5 credentials, bcrypt, email + password).
- AI Speaker panel with mute/unmute toggle and speaking activity visualization.

### Safety-First Design
- **No independent root cause** — the AI organizes evidence and lists hypotheses only.
- **Human in the loop** — critical/destructive actions are classified by the AI but require explicit commander authorization before execution, with a full approval workflow.

### Observability, SLA & Post-Mortem
- SLA/health metrics: triage velocity, MTTA, risk scoring (`src/lib/metrics.ts`, SLA monitor).
- Number-label/uncertainty tracking with explanations (`uncertainty` engine).
- Audit log + immutable timeline (`auditLog`, `incidentTimelineEngine`, `eventHub`).
- Automated **post-mortem** generation and **export** to Markdown and JSON.
- Notifications (voice/text) and optional Slack/Jira/PagerDuty integration interfaces.

## Planned Utilization of Agora Technologies

| Agora technology | How AI Incident Commander uses it |
|---|---|
| **Agora RTC SDK** (`agora-rtc-sdk-ng`) | Live voice rooms — participants join real channels; local mic tracks published; remote tracks subscribed and rendered with waveform visualizers; mute/unmute controls for humans and AI. |
| **Agora RTM SDK** (`agora-rtm`) | Presence and real-time signaling for the Conversational AI agent (online state, transcript/event delivery) in near-real time. |
| **Agora Conversational AI** (`agora-agents` + `agora-agent-client-toolkit`) | A fully-formed AI "Commander" agent joins the voice channel, hears the bridge, and speaks back — reseller STT/LLM/TTS pipeline billed to the Agora project, no self-hosted STT/TTS required. |
| **Agora Token Service** (`agora-token`) | Server-side generation of RTC/RTM tokens (`/api/agora/token`, per-incident `/api/incidents/[id]/agora-token`) with provided App ID + certificate — credentials never touch the browser. |
| **Agora Realtime / real-time fabric** | Powers the live voice + agent + transcription stream inside a single incident room. |

## Expected Impact

- **Faster triage**: key facts surface in seconds instead of being re-derived after the call; MTTA reduces because the command picture is complete and current.
- **Fewer conflicts**: disputed claims are detected and resolved *while people are still in the room*, not weeks later.
- **Better accountability**: every action item has an owner, a deadline, and a traceable audit trail — nothing falls through the cracks.
- **Evidence-backed post-mortems**: reports are generated from the actual conversation, eliminating memory-based reconstruction and enabling real RCA discussions.
- **Safety by design**: an AI co-pilot that never overrides human judgment, making real-time intelligence adoptable in high-stakes operational environments (on-call engineering, emergency response, NOC/SOC operations).

## Technical Architecture

### Pipeline

```
  Voice channel (Agora RTC) + Typed chat
                 │
                 ▼
 Live Transcript streams ───────────────▶ Optional streaming STT server
                 │                             (WebSocket, browser Web Speech fallback)
                 ▼
 AI Incident State Engine ───────────────▶ LLM layer (Groq / Gemini / OpenAI-compatible)
  facts · hypotheses · decisions ·            ·
  actions · conflicts · open questions        ▼
                 │                    Structured, validated JSON (Zod)
                 ▼
 Command Center (Next.js) ────▶ PostgreSQL (Prisma) ---- Agora Conversational AI agent
  live timeline · action board ·            │                 (speaks in the room)
  approvals · SLA metrics                   ▼
                                    Auto post-mortem (Markdown / JSON)
```

1. Users join an incident room and authenticate via **NextAuth v5** (credentials, bcrypt).
2. The browser joins an **Agora RTC** channel; mic tracks are published; a live waveform renders audio.
3. **Transcription** captures the bridge (Web Speech API by default, or a standalone WebSocket STT server for higher accuracy).
4. The **state engine** merges transcripts, typed chat, and agent dialogue, and queries the **LLM layer** with strict output schemas.
5. Structured results are validated (Zod), written to **PostgreSQL** via Prisma, and streamed to the UI through the event hub.
6. The **AI speakers** (cloud Conversational AI agent + local Edge-TTS speaker) verbalize summaries, conflicts, and questions back into the live voice channel.
7. **Approvals** gate critical actions; the command dashboard lets a human approve/deny with a click.
8. On resolution, the **post-mortem generator** and **SLA monitor** produce the final evidence-backed report.

### Stack

- **Frontend**: Next.js 16 (App Router), React 19, TypeScript, Tailwind CSS 4, Framer Motion, lucide-react
- **Realtime media**: Agora RTC SDK, Agora RTM, Agora Conversational AI (agent client toolkit + agents)
- **Persistence**: PostgreSQL + Prisma ORM
- **AI/LLM**: OpenAI SDK with provider-agnostic base URL (Groq / Gemini / Ollama), strict Zod-validated JSON
- **Voice**: msedge-tts (keyless), optional ttsai provider, browser Web Speech STT, pluggable WebSocket STT
- **Auth**: NextAuth v5 (credentials, bcrypt, route protection via proxy)
- **Validation**: Zod
- **Tests**: Jest + ts-jest (30 tests across state engine, uncertainty, approvals, action tracking, timeline, AI speaker)

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for the detailed architecture and pipeline diagrams. See [docs/USER_GUIDE.md](docs/USER_GUIDE.md) and [docs/API_REFERENCE.md](docs/API_REFERENCE.md) for usage and endpoint details.

## Demo & Screenshots

> Replace with your screenshots and embed your recorded demo video here.

- **Live demo**: https://your-app.vercel.app (deployed)
- **Repository**: https://github.com/scriptedbyshivam/voice-ai-incident-commander
- **Demo video**: <paste YouTube/Loom link>

1. Create an account and sign in.
2. Open the seeded sandbox incident ("Payment API Outage") or create a new one.
3. Join the room, unmute, and talk.
4. Watch facts/hypotheses/decisions/actions populate live from the bridge.
5. Look at the live timeline, watch SLA metrics, and (with credentials set) press **AI Incident Commander Assistant** to hear the AI join the call.
6. Resolve the incident and hit **Export** to generate the post-mortem.

## Folder & Component Structure

```
src/
├── app/                    # Next.js App Router
│   ├── (landing)/          # Marketing / landing experience
│   ├── incidents/          # Incident list, detail workspace, live voice room
│   ├── login/ signup/      # NextAuth credential flows
│   └── api/                # 40+ typed, validated endpoints (see below)
├── components/             # UI: AISpeakerPanel, AudioVisualizer, action/module panels, forms
├── hooks/                  # useLiveTranscription, useAISpeaker, useCommanderAgent, useMicBattery…
├── lib/                    # Agora voice participant, fixtures, metrics, client tools
├── services/               # Core engines (see list below)
├── server/                 # Standalone WebSocket transcription server
├── types/                  # Shared typings for incident state + realtime events
├── auth.ts                 # NextAuth v5 configuration (proxy-protected)
├── proxy.ts                # Route protection middleware
docs/
├── ARCHITECTURE.md         # Architecture + pipeline diagrams
├── USER_GUIDE.md           # Product walkthrough
└── API_REFERENCE.md        # Endpoint reference
```

**Core service engines** (`src/services/`): `incidentStateEngine`, `analysisEngine`, `fact`, `hypothesis`, `decision`, `actionTracking`, `conflict`, `openQuestion`, `uncertainty`, `timeline`, `incidentTimelineEngine`, `auditLog`, `approvalExecution`, `slaMonitor`, `postMortem`, `notification`, `ai` (LLM layer), `tts`, `aiSpeechEngine`, `aiSpeaker`, `agora` (tokens), `transcription`, `eventHub`, `participant`, plus Slack/Jira/PagerDuty integration interfaces (`integrations.ts`).

## API Reference

Key endpoint groups (full reference in [docs/API_REFERENCE.md](docs/API_REFERENCE.md)):

| Area | Endpoints |
|---|---|
| **Auth** | `/api/auth/[...nextauth]` |
| **Agora** | `/api/agora/token`, `/api/incidents/[id]/agora-token` |
| **Incidents** | `/api/incidents`, `/api/incidents/search`, `/api/incidents/[id]` |
| **Analysis** | `/api/incidents/[id]/analyze`, `/facts`, `/facts/verify`, `/hypotheses`, `/hypotheses/verify`, `/decisions`, `/conflicts`, `/conflicts/resolve`, `/questions`, `/uncertainty`, `/summary` |
| **Actions** | `/api/incidents/[id]/actions`, `/actions/update`, `/actions/reassign`, `/actions/transition`, `/actions/reminders`, `/actions/board` |
| **Approvals** | `/api/incidents/[id]/approvals`, `/api/approvals/[id]/approve`, `/api/approvals/[id]/reject` |
| **Timeline & audit** | `/api/incidents/[id]/timeline`, `/events`, `/audit`, `/transcripts` |
| **AI voice agent** | `/api/incidents/[id]/agent/invite`, `/agent/stop`, `/ai/state`, `/ai/speak`, `/ai/audio/[utteranceId]` |
| **Participants** | `/api/incidents/[id]/participants`, `/participants/join`, `/participants/leave` |
| **SLA & export** | `/api/incidents/[id]/sla`, `/export`, `/notify` |

## Getting Started

### Prerequisites

- Node.js v18+
- A PostgreSQL database (local, or free cloud Neon/Supabase)

### 1. Install and configure

```bash
npm install
cp .env.example .env   # fill in your credentials (see table below)
```

### 2. Initialize the database

```bash
npm run db:generate
npx prisma db push
```

### 3. Seed the sandbox incident

```bash
npm run db:seed
```

### 4. Run the app

```bash
npm run dev        # http://localhost:3000
```

Open an incident, **join the room**, and start talking — the AI Incident Commander builds the command picture live.

### Scripts

| Script | Purpose |
|---|---|
| `npm run dev` | Next.js dev server (http://localhost:3000) |
| `npm run build` / `npm run start` | Production build / run |
| `npm run lint` | ESLint |
| `npm run typecheck` | TypeScript static checks |
| `npm test` | Jest unit tests |
| `npm run db:generate` / `db:migrate` / `db:seed` | Prisma client / migrations / seed data |
| `npm run transcription:dev` | Standalone WebSocket STT server |

## Environment Variables

| Variable | Required | Description |
|---|---|---|
| `DATABASE_URL` | Yes | PostgreSQL connection string |
| `AUTH_SECRET` | Yes | NextAuth secret (generate with `openssl rand -base64 32`) |
| `NEXTAUTH_URL` | For prod | Canonical app URL |
| `AGORA_APP_ID` | For agent | Agora App ID |
| `AGORA_APP_CERTIFICATE` | For agent | Agora App Certificate (server-side only, never sent to the client) |
| `AGORA_AREA` / `AGORA_AGENT_UID` | For agent | Agora region and default agent UID |
| `CLOUD_LLM_API_KEY` | Yes* | Groq, Gemini, or another OpenAI-compatible key |
| `CLOUD_LLM_BASE_URL` | For cloud | e.g. `https://api.groq.com/openai/v1` |
| `CLOUD_LLM_MODEL` | For cloud | e.g. `llama-3.3-70b-versatile`, `gemini-2.0-flash`, or `openai/gpt-4o-mini` |
| `TTS_PROVIDER` | No | `edge` (keyless, default), `ttsai`, or `mock` |
| `TRANSCRIPTION_WS_URL` | Optional | URL of the standalone streaming STT server; unset → browser Web Speech API |
| `NEXT_PUBLIC_BASE_URL` | For prod | Public base URL for generated links |
| `OLLAMA_BASE_URL` | For local | Local Ollama endpoint (leave unset in production) |

## Free Deployment (Vercel + Neon)

Production-ready on **free tiers only** — no credit card. The project uses the official Agora Conversational AI reseller pipeline, a free cloud LLM, and the browser's Web Speech API, so **no separate STT license or paid LLM wallet is required**.

| Service | Purpose | Free tier |
|---|---|---|
| **Vercel** (vercel.com) | Hosts the Next.js app + API routes | Hobby (free) |
| **Neon** (neon.tech) / **Supabase** | Postgres database | Free (512 MB–1 GB) |
| **Agora** (console.agora.io) | App ID + certificate for the Conversational AI voice agent | Free signup credits |
| **Groq** / **Google Gemini** | Free cloud LLM for `/analyze` | Free API key |

1. **Database** — create a Neon project and copy the `postgresql://...?sslmode=require` connection string.
2. **Agora** — create a project in the Agora console, note the App ID, enable the App Certificate, and ensure Conversational AI / real-time fabric is available with billing/credits for the cloud agent.
3. **LLM** — get a free Groq key (or Gemini key) for `/analyze`.
4. **Deploy** — push this repo to GitHub, import it in Vercel (Next.js is auto-detected; `vercel.json` runs `prisma generate && next build`), and set the environment variables from the table above.
5. After first deploy, push the schema once:
   ```bash
   DATABASE_URL="<your Neon URL>" npx prisma db push
   DATABASE_URL="<your Neon URL>" npx prisma db seed   # optional sandbox incident
   ```
6. Open the deployed URL, join a room, and press **AI Incident Commander Assistant** to hear the AI join the call.

> **No-cost choices:** with no `TRANSCRIPTION_WS_URL`, the browser's Web Speech API handles transcription for free; with `TTS_PROVIDER=edge`, the local AI speaker is keyless. Leave `OLLAMA_BASE_URL` unset in production.

## Testing

```bash
npm test
```

The suite (30 tests) covers the core engines and realtime logic: **incident state engine, uncertainty tracking, action tracking, timeline, AI speaker, and the approval workflow**.

## Hackathon Evaluation Alignment

| Evaluation criterion | How AI Incident Commander addresses it |
|---|---|
| **Innovation** | An AI co-commander that *lives inside the live voice channel* and structures it in real time — not a chatbot bolted onto a dashboard. |
| **Technical implementation** | Production-grade Next.js app: typed state engines, validated LLM output (Zod), immutable audit log, realtime event hub, 40+ API endpoints, and a full test suite. |
| **Effective use of Agora technologies** | Uses RTC (rooms/audio), RTM (presence/signaling), Conversational AI (the voice agent itself), and a secure server-side token service — the full Agora platform, end to end. |
| **Product functionality** | Every core workflow is functional: signup/login, incident creation, live voice rooms, AI analysis, approvals, SLA metrics, and post-mortem export. |
| **User experience** | Command-center grade UI with live waveforms, speaking indicators, mute controls, and an at-a-glance incident picture — polished with Tailwind + Framer Motion. |
| **Scalability & business potential** | Multi-tenant, auth-scoped design on Postgres + Next.js; directly addressable markets in on-call engineering, NOC/SOC, and emergency response. |
| **Real-world impact** | Faster triage, fewer conflicts, airtight accountability, and evidence-backed post-mortems — real pain points on every incident bridge. |

## Documentation

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — architecture and pipeline diagrams
- [docs/USER_GUIDE.md](docs/USER_GUIDE.md) — product walkthrough
- [docs/API_REFERENCE.md](docs/API_REFERENCE.md) — full API reference

## Roadmap

- One-click Slack/Jira/PagerDuty sync for actions and approvals (interfaces are already defined).
- Higher-accuracy streaming STT (Deepgram/AssemblyAI ephemeral) via the standalone server.
- Voice-driven commands (e.g. "give me that timeline") using the Conversational AI agent's tool-calling loop.
- Extended scenarios and fixtures for the sandbox simulations.
- Role-based approval escalation and paging rules.
- Cloud LLM fine-tuned off-historical-incident corpora for domain-specific triage hints.