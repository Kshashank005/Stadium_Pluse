# 🏟️ StadiumPulse AI

**GenAI-enabled stadium operations and fan experience platform for FIFA World Cup 2026**

A working digital-twin dashboard of a simulated stadium, fed by real-time sensor data, with a multi-agent GenAI orchestration layer serving three personas: **Fan**, **Volunteer**, and **Control Room Organizer**.

---

## 🎯 Key Features

| Feature | Description |
|---------|-------------|
| **Real-time Telemetry** | 2-second tick simulation of 6 gates, 8 zones, weather, transit, energy, waste |
| **Multi-Agent AI** | 6 specialist agents (Navigation, Concessions, Crowd, Safety, Sustainability, Ops) orchestrated by LangGraph-style routing |
| **3 Persona Views** | Fan (chat + map), Volunteer (task feed), Control Room (heatmap + alerts + what-if) |
| **RAG Knowledge Base** | Vector-search over stadium map, accessibility guide, transit schedules, sustainability SOPs |
| **Live Crowd Surge** | Scripted Zone 3 surge at ~60s with AI-generated mitigation alerts |
| **What-If Simulator** | "Close Gate B for 20 min" → projected occupancy charts + AI recommendations |
| **Multi-language Chat** | English, Spanish, Portuguese, Hindi, French |
| **Accessibility Mode** | Step-free routes, simplified language, ARIA-compliant UI |
| **Ops Briefings** | Auto-generated 60-second intelligence briefings with priority flags |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────┐
│                    Frontend (React + Vite)           │
│  ┌─────────┐  ┌──────────────┐  ┌───────────────┐  │
│  │ Fan View│  │Volunteer View│  │Control Room   │  │
│  │  (Chat) │  │ (Task Feed)  │  │(Heatmap+Alerts│  │
│  └────┬────┘  └──────┬───────┘  └──────┬────────┘  │
│       └──────────────┼─────────────────┘            │
│                WebSocket + REST                      │
└──────────────────────┬──────────────────────────────┘
                       │
┌──────────────────────┴──────────────────────────────┐
│               Backend (FastAPI + Python)              │
│  ┌────────────┐  ┌──────────────┐  ┌─────────────┐  │
│  │ Simulator  │  │ Agent        │  │ Database    │  │
│  │ (2s tick)  │  │ Orchestrator │  │ (SQLite)    │  │
│  └────────────┘  │ ┌──────────┐│  └─────────────┘  │
│                  │ │Navigation││                     │
│                  │ │Concession││  ┌─────────────┐   │
│                  │ │Crowd     ││  │ RAG Vector  │   │
│                  │ │Safety    ││  │ Store       │   │
│                  │ │Sustain.  ││  └─────────────┘   │
│                  │ │Ops Intel ││                     │
│                  │ └──────────┘│                     │
│                  └──────────────┘                    │
│                  Gemini 2.5 Flash                     │
└──────────────────────────────────────────────────────┘
```

---

## 🚀 Quick Start

### Prerequisites
- Python 3.10+
- Node.js 18+
- Gemini API Key

### 1. Backend Setup

```bash
cd backend
cp .env.example .env
# Edit .env and add your GEMINI_API_KEY

pip install -r requirements.txt
python main.py
# Server starts at http://localhost:8000
```

### 2. Frontend Setup

```bash
cd frontend
npm install
npm run dev
# Opens at http://localhost:5173
```

### 3. Run Tests

```bash
cd backend
python -m pytest tests/ -v
# 78 tests covering simulator, database, API, and RAG
```

---

## 📁 Project Structure

```
Challange_4/
├── backend/
│   ├── main.py              # FastAPI app, WebSocket, REST endpoints
│   ├── simulator.py          # Real-time telemetry generation
│   ├── database.py           # SQLite storage layer
│   ├── pyproject.toml        # Pytest configuration
│   ├── requirements.txt      # Python dependencies
│   ├── .env.example          # Configuration template
│   ├── .gitignore            # Security: excludes .env, DB, __pycache__
│   ├── agents/
│   │   ├── orchestrator.py   # Multi-agent routing & coordination
│   │   ├── llm.py            # Gemini 2.5 Flash client
│   │   ├── rag.py            # RAG vector store (numpy/FAISS)
│   │   ├── navigation.py     # Navigation agent
│   │   ├── concessions.py    # Food & merch agent
│   │   ├── crowd.py          # Crowd analysis agent
│   │   ├── safety.py         # Safety & emergency agent
│   │   ├── sustainability.py # Energy & waste agent
│   │   └── ops_intel.py      # Operations intelligence agent
│   └── tests/
│       ├── test_simulator.py  # 32 tests — telemetry, surge, alerts
│       ├── test_database.py   # 10 tests — CRUD, isolation
│       ├── test_api.py        # 21 tests — endpoints, validation, security
│       └── test_rag.py        # 15 tests — documents, vector search
├── frontend/
│   ├── src/
│   │   ├── App.jsx            # Persona switcher with ARIA tabs
│   │   ├── index.css          # Full design system
│   │   ├── components/
│   │   │   ├── FanView.jsx    # Chat + stadium map + live stats
│   │   │   ├── VolunteerView.jsx  # Task feed + zone badges
│   │   │   └── ControlRoomView.jsx # Heatmap + alerts + what-if
│   │   └── hooks/
│   │       ├── useTelemetry.js # WebSocket real-time data
│   │       └── useChat.js      # Chat API integration
│   └── vite.config.js
└── data/
    └── knowledge_base/
        ├── stadium_map.md
        ├── accessibility_guide.md
        ├── transit_schedule.md
        └── sustainability_sop.md
```

---

## 🔒 Security

- **Input Validation**: Pydantic models with strict field constraints (max lengths, enums)
- **Input Sanitization**: Null bytes and control characters stripped
- **Rate Limiting**: IP-based rate limiter on chat/whatif endpoints (30 req/min)
- **CORS**: Configurable allowed origins via environment variable
- **Structured Logging**: All requests/errors logged with correlation context
- **No Secrets in Code**: API keys loaded from `.env`, never committed

## ♿ Accessibility

- **ARIA Roles**: `tablist`/`tab`/`tabpanel` on persona switcher, `log` on chat, `grid`/`gridcell` on heatmap, `feed`/`article` on tasks, `alert` on surge alerts
- **Keyboard Navigation**: Arrow keys cycle persona tabs, Enter submits
- **Live Regions**: `aria-live="polite"` on data updates, `aria-live="assertive"` on alerts
- **Screen Reader Labels**: All interactive elements have `aria-label`
- **Skip Navigation**: Hidden "Skip to main content" link
- **Accessibility Mode**: Fan chat toggle for step-free routes and simplified language

## 🧪 Testing

| Suite | Count | Coverage |
|-------|-------|----------|
| Simulator | 32 | Init, tick generation, data structures, surge events, alerts, gate closure, subscriptions |
| Database | 10 | Table creation, CRUD for telemetry/chats/alerts/briefings, isolation |
| API | 21 | Health, telemetry, validation (422), security headers, input sanitization |
| RAG | 15 | Document loading, vector store, search relevance, integration |
| **Total** | **78** | |

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | React 19, Vite, Recharts |
| Styling | Vanilla CSS with custom properties |
| Backend | FastAPI, Python 3.10+ |
| AI | Google Gemini 2.5 Flash |
| Database | SQLite (aiosqlite) |
| RAG | numpy TF-IDF (FAISS optional) |
| WebSocket | Native FastAPI WebSocket |
| Testing | pytest, pytest-asyncio, httpx |

---

## 📄 License

Built for FIFA World Cup 2026 Hackathon Challenge.
