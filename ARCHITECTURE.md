# StadiumPulse AI — Agent Orchestration Architecture

## Agent Flow Diagram

```mermaid
graph TB
    subgraph Input ["User Input"]
        USER["Fan / Volunteer / Operator<br/>Chat Message"]
    end

    subgraph Router ["Orchestrator Layer"]
        CLASSIFY["Intent Classification<br/>(Gemini LLM)"]
        INJECT["Telemetry Injection<br/>Live sensor data → context"]
    end

    subgraph Specialists ["Specialist Agents"]
        NAV["🧭 Navigation Agent<br/>Stadium map RAG<br/>+ live gate/zone occupancy"]
        CROWD["👥 Crowd Agent<br/>Occupancy analysis<br/>+ congestion prediction"]
        ACC["♿ Accessibility Agent<br/>Step-free routes RAG<br/>+ elevator wait estimates"]
        TRANS["🚌 Transport Agent<br/>Transit schedule RAG<br/>+ live arrival data"]
        SUST["🌱 Sustainability Agent<br/>SOP RAG<br/>+ live energy/waste data"]
        OPS["📋 Ops Intelligence<br/>Briefings + What-If<br/>+ Surge Alerts"]
    end

    subgraph CrossAgent ["Cross-Agent Communication"]
        HANDOFF["Navigation → Crowd<br/>Handoff"]
    end

    subgraph Background ["Background Processes"]
        SURGE["⚠️ Surge Rule Engine<br/>Zone >85% for >30s"]
        BRIEF["📊 60s Briefing Loop<br/>State-of-Stadium"]
    end

    subgraph Output ["Response"]
        RESP["Agent Response<br/>+ metadata badges"]
    end

    USER --> CLASSIFY
    CLASSIFY --> INJECT
    INJECT --> NAV & CROWD & ACC & TRANS & SUST & OPS

    NAV --> HANDOFF
    HANDOFF --> CROWD
    CROWD --> HANDOFF
    HANDOFF --> NAV

    NAV & CROWD & ACC & TRANS & SUST & OPS --> RESP

    SURGE --> OPS
    BRIEF --> OPS

    style CLASSIFY fill:#3b82f6,color:#fff
    style INJECT fill:#8b5cf6,color:#fff
    style NAV fill:#10b981,color:#fff
    style CROWD fill:#f59e0b,color:#000
    style ACC fill:#6366f1,color:#fff
    style TRANS fill:#06b6d4,color:#fff
    style SUST fill:#22c55e,color:#fff
    style OPS fill:#ef4444,color:#fff
    style HANDOFF fill:#fbbf24,color:#000
    style SURGE fill:#ef4444,color:#fff
    style BRIEF fill:#3b82f6,color:#fff
```

## Data Flow

```mermaid
sequenceDiagram
    participant S as Sensor Simulator
    participant WS as WebSocket
    participant FE as Frontend
    participant API as REST API
    participant O as Orchestrator
    participant N as Navigation Agent
    participant C as Crowd Agent
    participant RAG as RAG Store
    participant LLM as Gemini LLM

    Note over S: Every 2 seconds
    S->>WS: Telemetry snapshot
    WS->>FE: Push to all clients

    Note over FE: User asks "How do I get to Zone 3?"
    FE->>API: POST /api/chat {message, persona, language}
    API->>O: route_and_respond()
    O->>LLM: Classify intent → "navigation"
    O->>O: Inject current telemetry
    O->>N: run(message, telemetry)
    N->>C: get_crowd_state_summary(telemetry)
    C-->>N: "Zone 3 at 88% — CONGESTED, redirect"
    N->>RAG: retrieve("Zone 3 directions")
    RAG-->>N: Stadium map chunks
    N->>LLM: Generate response with telemetry + crowd + RAG
    LLM-->>N: "Zone 3 is busy. Go via Gate A..."
    N-->>O: {response, checked_live_crowd_data: true}
    O-->>API: Full response
    API-->>FE: {response, agent, badges}
```

## Agent Responsibilities

| Agent | Input Sources | Output | Key Feature |
|-------|--------------|--------|-------------|
| **Orchestrator** | User message, persona, language | Routed agent response | Intent classification, telemetry injection |
| **Navigation** | Stadium map RAG, live gates/zones, crowd state | Directions + route | Handoff to Crowd Agent |
| **Crowd** | Live zone occupancy, gate throughput | Congestion analysis | Provides state summary to other agents |
| **Accessibility** | Accessibility guide RAG, live elevator waits | Step-free directions | Substantively different routing |
| **Transport** | Transit schedule RAG, live arrivals | Transit info | Real-time countdown data |
| **Sustainability** | SOP RAG, live energy/waste | Green metrics | Threshold alerting |
| **Ops Intelligence** | All telemetry, all agents | Briefings, what-if, alerts | 60s auto-briefing, surge detection |

## Telemetry Schema

```json
{
  "timestamp": "2026-07-09T18:30:00Z",
  "elapsed_seconds": 120.5,
  "gates": {
    "A": {"count_this_tick": 45, "cumulative": 2340, "queue_length": 32}
  },
  "zones": {
    "1": {"occupancy_pct": 62.3, "current_count": 6417, "capacity": 10300}
  },
  "weather": {"temp_c": 28.5, "condition": "Sunny", "humidity_pct": 55.2},
  "transit": {
    "Metro Blue Line": {"next_arrival_sec": 180, "passengers_arriving": 0, "status": "En Route"}
  },
  "energy": {"1": {"kwh_consumed": 145.2, "solar_contribution_pct": 28.5}},
  "waste": {"1": {"total_kg": 85.3, "recycling_pct": 82.1, "bin_fill_pct": 42.0}}
}
```

## Surge Alert Flow

```mermaid
flowchart LR
    A["Zone >85%<br/>sustained >30s"] -->|Rule Engine| B["Generate Alert<br/>(Gemini LLM)"]
    B --> C["Store in SQLite"]
    B --> D["Push via WebSocket"]
    D --> E["Control Room<br/>Alert Feed"]
    D --> F["Volunteer<br/>Task Feed"]
    B --> G["Generate<br/>Mitigation Action"]
```
