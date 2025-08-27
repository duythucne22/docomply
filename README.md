# Docomply

**Local-first Agentic Document Intelligence for reviewable, evidence-backed document workflows.**

Docomply is a desktop-first document intelligence platform for teams that process sensitive PDFs, scans, forms, tables, and handwritten documents. It combines agentic OCR, provider routing, validation, bounded repair loops, risk triage, human review, and evidence-backed export so documents can move from intake to business action with control.

![Docomply invoice review workspace](docs/assets/docomply/invoice-review.png)

---

## Why Docomply

Document-heavy teams in finance, healthcare, legal, compliance, and enterprise operations are caught between manual data entry and black-box OCR or AI services. Traditional OCR can read characters, but production document workflows need more:

- Layout, table, and field structure
- Schema-aligned extraction with confidence scores
- Business-rule validation
- Risk signals (mismatched totals, missing fields, low confidence)
- Human approval before data enters downstream systems
- Full audit trails for reviews, repairs, revisions, and exports

Docomply treats OCR as one step inside a governed document workflow. The goal is to surface the right evidence, uncertainty, and review tasks so operators can make controlled decisions.

---

## Agentic OCR Workflow

Docomply's pipeline is governed orchestration, not unbounded automation. Every step has inputs, outputs, artifacts, stop policies, review gates, and audit events.

```mermaid
flowchart TD
    A["📄 Document Intake\nImport PDF, scan, image"] --> B["🔍 Fast Probe\nClassify type, quality,\nlayout, routing hints"]
    B --> C{"Routing\nDecision"}

    C -->|"Printed text"| D["印刷 OCR\nPrinted Text OCR"]
    C -->|"Scanned image"| E["🖼️ Image OCR"]
    C -->|"Handwritten"| F["✏️ Handwriting OCR"]
    C -->|"Tables present"| G["📊 Table Parser"]
    C -->|"Structured data"| H["📋 Structured Parser"]

    D --> I["📐 Layout Parser"]
    E --> I
    F --> I
    G --> I
    H --> I

    I --> J["🏷️ Field Extraction\nSchema-aligned\nfield mapping"]
    J --> K["✅ Validation\nBusiness rules,\nrequired fields,\nconfidence checks"]
    K --> L{"Validation\nResult"}

    L -->|"Pass"| M["🚀 Export\nJSON / Markdown /\nConnector Draft"]
    L -->|"Fail"| N["🔧 Bounded Repair\nAuto-fix fixable\nwarnings"]
    N --> O{"Repair\nOutcome"}

    O -->|"Fixed"| K
    O -->|"Remaining warnings"| P["👤 Human Review\nRisk triage,\nreview queue"]
    O -->|"Too risky"| Q["⛔ Block Export\nManual intervention\nrequired"]

    P --> R{"Reviewer\nDecision"}
    R -->|"Approve"| M
    R -->|"Reject"| Q
    R -->|"Edit field"| S["✏️ Field Edit\nHuman correction,\nrevision tracked"]
    S --> K

    M --> T["📦 Evidence Manifest\nArtifacts, approvals,\nrevision history"]

    style A fill:#1a1a2e,stroke:#0f3460,color:#e0e0e0
    style B fill:#16213e,stroke:#0f3460,color:#e0e0e0
    style C fill:#533483,stroke:#7b2d8e,color:#ffffff
    style J fill:#1a1a2e,stroke:#0f3460,color:#e0e0e0
    style K fill:#0f3460,stroke:#533483,color:#e0e0e0
    style L fill:#533483,stroke:#7b2d8e,color:#ffffff
    style N fill:#16213e,stroke:#0f3460,color:#e0e0e0
    style P fill:#e94560,stroke:#0f3460,color:#ffffff
    style Q fill:#c0392b,stroke:#922b21,color:#ffffff
    style M fill:#27ae60,stroke:#1e8449,color:#ffffff
    style T fill:#1a1a2e,stroke:#0f3460,color:#e0e0e0
```

### Pipeline Steps

| Step | Description |
|------|-------------|
| **Intake** | Import PDFs, scans, and image-based documents into the local-first workspace |
| **Fast Probe** | Classify document type, quality, layout complexity, and routing hints |
| **Provider Execution** | Route to the right OCR, layout, table, handwriting, or VLM/LLM provider |
| **Field Extraction** | Extract fields against domain schemas (finance, healthcare, enterprise) |
| **Validation** | Check business logic, required fields, and confidence thresholds |
| **Bounded Repair** | Run auto-fix passes on fixable warnings (e.g., low-confidence fields) |
| **Human Review** | Risk triage and human approval for documents that need oversight |
| **Export** | Produce JSON, Markdown, or connector-draft artifacts with evidence manifests |

---

## Run State Machine

Every document run follows a governed state machine. Transitions are validated -- you cannot skip states or move backwards.

```mermaid
stateDiagram-v2
    [*] --> created : Document registered
    created --> queued : Pipeline scheduled

    queued --> running : Execution starts
    queued --> canceled : User cancels
    queued --> failed : Error during queue

    running --> needs_review : Warnings found
    running --> completed : Clean pass (no review needed)
    running --> failed : Unrecoverable error
    running --> canceled : User cancels

    needs_review --> approved : Reviewer approves
    needs_review --> running : Re-run after edits
    needs_review --> rejected : Reviewer rejects
    needs_review --> failed : Timeout or error
    needs_review --> canceled : User cancels

    approved --> completed : Export delivered

    completed --> [*]
    rejected --> [*]
    failed --> [*]
    canceled --> [*]
```

---

## Evidence-Backed Extraction

Every extracted field carries more than a final value. Docomply separates observed, normalized, inferred, generated, and human-approved information so reviewers can understand how a result was produced.

![Evidence-backed field extraction](docs/assets/docomply/evidence-backed-field-extraction.png)

Each field tracks:

| Attribute | Purpose |
|-----------|---------|
| **Observed value** | Raw text as extracted by the provider |
| **Normalized value** | Cleaned and formatted value |
| **Confidence score** | Provider-assigned confidence (0-1) |
| **Source artifact** | Reference to the source document/page |
| **Bounding region** | Spatial coordinates on the page |
| **Validation result** | Pass/fail against business rules |
| **Repair history** | Auto-fix attempts and outcomes |
| **Human approval** | Reviewer decision and timestamp |
| **Export revision** | Final value committed to export |

---

## Validation, Repair, and Human Review

Docomply does not silently auto-correct consequential data. The validation-repair-review loop is governed:

```mermaid
flowchart LR
    A["Extracted\nFields"] --> B{"Validate\nRules"}
    B -->|"✅ All pass"| C["Ready for\nExport"]
    B -->|"⚠️ Warnings"| D{"Classify\nWarning"}

    D -->|"LOW_CONFIDENCE\n(auto-fixable)"| E["🔧 Repair\nPass"]
    D -->|"TOTAL_SUM_MISMATCH\n(structural)"| F["👤 Human\nReview"]
    D -->|"APPROVAL_REQUIRED\n(policy gate)"| F
    D -->|"Missing required\nfield"| G["⛔ Block\nExport"]

    E -->|"Improved"| B
    E -->|"Still failing"| F

    F -->|"Approve"| C
    F -->|"Edit & fix"| H["✏️ Field Edit\n+ Revision"]
    H --> B
    F -->|"Reject"| G

    style A fill:#1a1a2e,stroke:#0f3460,color:#e0e0e0
    style B fill:#0f3460,stroke:#533483,color:#e0e0e0
    style C fill:#27ae60,stroke:#1e8449,color:#ffffff
    style D fill:#533483,stroke:#7b2d8e,color:#ffffff
    style E fill:#16213e,stroke:#0f3460,color:#e0e0e0
    style F fill:#e94560,stroke:#0f3460,color:#ffffff
    style G fill:#c0392b,stroke:#922b21,color:#ffffff
    style H fill:#1a1a2e,stroke:#0f3460,color:#e0e0e0
```

### Example Warning Codes

| Code | Trigger | Severity |
|------|---------|----------|
| `TOTAL_SUM_MISMATCH` | Invoice total ≠ sum of line items | medium |
| `LOW_CONFIDENCE_FIELD` | Field confidence < 0.85 | medium |
| `APPROVAL_REQUIRED` | Schema workflow requires human approval | medium |
| `MISSING_REQUIRED_FIELD` | Mandatory field is empty | high |
| `DUPLICATE_IDENTIFIER` | Same ID across documents | high |

---

## Provider Routing

Not every document needs the same model. Docomply's provider registry selects the right provider based on privacy, cost, latency, document type, confidence, and capability.

```mermaid
flowchart TD
    DOC["📄 Document"] --> ROUTER{"Provider\nRouter"}

    ROUTER -->|"Printed text"| OCR_P["🖨️ Printed OCR\nProvider"]
    ROUTER -->|"Scanned image"| OCR_I["🖼️ Image OCR\nProvider"]
    ROUTER -->|"Handwritten"| OCR_H["✏️ Handwriting OCR\nProvider"]
    ROUTER -->|"Page layout"| LP["📐 Layout Parser"]
    ROUTER -->|"Tables"| TP["📊 Table Parser"]
    ROUTER -->|"Structured data"| SP["📋 Structured Parser"]
    ROUTER -->|"Complex reasoning"| VLM["🧠 VLM/LLM\nProvider"]

    OCR_P --> RESULT["Combined\nExtraction\nResult"]
    OCR_I --> RESULT
    OCR_H --> RESULT
    LP --> RESULT
    TP --> RESULT
    SP --> RESULT
    VLM --> RESULT

    RESULT --> FIELDS["🏷️ Schema-Aligned\nFields + Evidence"]

    style DOC fill:#1a1a2e,stroke:#0f3460,color:#e0e0e0
    style ROUTER fill:#533483,stroke:#7b2d8e,color:#ffffff
    style RESULT fill:#0f3460,stroke:#533483,color:#e0e0e0
    style FIELDS fill:#27ae60,stroke:#1e8449,color:#ffffff
    style OCR_P fill:#16213e,stroke:#0f3460,color:#e0e0e0
    style OCR_I fill:#16213e,stroke:#0f3460,color:#e0e0e0
    style OCR_H fill:#16213e,stroke:#0f3460,color:#e0e0e0
    style LP fill:#16213e,stroke:#0f3460,color:#e0e0e0
    style TP fill:#16213e,stroke:#0f3460,color:#e0e0e0
    style SP fill:#16213e,stroke:#0f3460,color:#e0e0e0
    style VLM fill:#16213e,stroke:#0f3460,color:#e0e0e0
```

### Routing Targets

| Category | Providers |
|----------|-----------|
| **OCR** | Printed OCR, image OCR, handwriting OCR |
| **Parsing** | Layout parser, table parser, structured parser |
| **AI** | VLM/LLM providers, local models (sensitive data), cloud models (high-reasoning) |

---

## Local-First Runtime Architecture

Docomply uses a layered local-first architecture. The desktop shell orchestrates a Python runtime via a Rust kernel, with shared TypeScript contracts governing all data flow.

```mermaid
flowchart TB
    subgraph DESKTOP["🖥️ Desktop Shell — Tauri 2 + React"]
        UI["React Workspace\nInbox | Quick OCR | Workspace\nDocuments | Model Registry | Settings"]
    end

    subgraph KERNEL["⚙️ Rust Desktop Kernel"]
        CMD["Tauri Commands"]
        EVT["Event Bus"]
        GW["Runtime Gateway\nSpawns & manages\nPython runtime"]
        ST["Local Storage\nSQLite + Artifacts"]
    end

    subgraph RUNTIME["🐍 Python Local Runtime (HTTP on 127.0.0.1:47821)"]
        direction TB
        APP["Runtime App (FastAPI)"]

        subgraph PROVIDERS["Provider Layer"]
            PR["Provider Registry"]
            O_P["Printed OCR"]
            O_I["Image OCR"]
            O_H["Handwriting OCR"]
            LP["Layout Parser"]
            TP["Table Parser"]
            SP["Structured Parser"]
            VLM["VLM/LLM"]
        end

        subgraph PIPELINE["Pipeline Engine"]
            RUNNER["Runner\nOrchestrates\nfull pipeline"]
            EXTRACT["Field Extraction\nSchema mapping"]
            VALID["Validation Engine\nBusiness rules"]
            REPAIR["Repair Engine\nBounded auto-fix"]
            REVIEW["Review System\nTasks, edits,\napproval audit"]
        end

        subgraph EXPORT["Export Layer"]
            JE["JSON Exporter"]
            ME["Markdown Exporter"]
            CE["Connector Draft\nEnterprise stubs"]
        end
    end

    subgraph CONTRACTS["📜 Shared Contracts — TypeScript"]
        C_DOC["Document Schema"]
        C_FIELD["Field Schema"]
        C_EVID["Evidence Schema"]
        C_PIPE["Pipeline Schema"]
        C_PROV["Provider Schema"]
        C_REV["Review Schema"]
    end

    subgraph DOMAINS["📦 Domain Packs"]
        FIN["Finance\nInvoices, totals, line items"]
        HLTH["Healthcare\nForms, records, required fields"]
        ENT["Enterprise\nScans, tables, approvals"]
    end

    UI <-->|"Tauri IPC"| CMD
    CMD <--> EVT
    CMD <--> GW
    GW <-->|"HTTP / JSON"| APP
    ST <--> CMD

    APP --> RUNNER
    RUNNER --> PR
    RUNNER --> EXTRACT
    EXTRACT --> VALID
    VALID --> REPAIR
    REPAIR --> REVIEW
    RUNNER --> EXPORT

    PR --> O_P
    PR --> O_I
    PR --> O_H
    PR --> LP
    PR --> TP
    PR --> SP
    PR --> VLM

    RUNNER -.->|"governed by"| CONTRACTS
    DOMAINS -.->|"schema packs"| EXTRACT

    style DESKTOP fill:#0f3460,stroke:#533483,color:#e0e0e0
    style KERNEL fill:#16213e,stroke:#0f3460,color:#e0e0e0
    style RUNTIME fill:#1a1a2e,stroke:#533483,color:#e0e0e0
    style CONTRACTS fill:#533483,stroke:#7b2d8e,color:#ffffff
    style DOMAINS fill:#16213e,stroke:#0f3460,color:#e0e0e0
    style UI fill:#0f3460,stroke:#e94560,color:#ffffff
    style APP fill:#1a1a2e,stroke:#0f3460,color:#e0e0e0
    style RUNNER fill:#0f3460,stroke:#533483,color:#e0e0e0
    style EXPORT fill:#27ae60,stroke:#1e8449,color:#ffffff
```

### Architecture Layers

| Layer | Technology | Responsibility |
|-------|------------|----------------|
| **Desktop Shell** | Tauri 2 + React | UI, intake, workspace, settings |
| **Rust Kernel** | Tauri commands, events | IPC bridge, runtime lifecycle, local storage |
| **Python Runtime** | FastAPI (localhost:47821) | OCR, parsing, extraction, validation, repair, review, export |
| **Shared Contracts** | TypeScript (Zod schemas) | Canonical document, field, evidence, pipeline, provider, review schemas |
| **Domain Packs** | TypeScript fixtures | Finance, healthcare, enterprise schema definitions and sample data |

---

## Product Surface

The current desktop product foundation includes Inbox, Quick OCR, Processing Workspace, Documents, Model Registry, and Settings.

| Quick OCR | Processing Workspace |
| --- | --- |
| ![Quick OCR](docs/assets/docomply/quick-ocr.png) | ![Processing workspace](docs/assets/docomply/processing.png) |

| Model Registry | Document Catalog |
| --- | --- |
| ![Model registry](docs/assets/docomply/models.png) | ![Document catalog](docs/assets/docomply/documents.png) |

---

## Domain Use Cases

Docomply is shaped around practical document operations rather than generic OCR demos.

| Domain | Focus Areas |
|--------|-------------|
| **Finance** | Invoices, totals, line items, amount mismatch detection |
| **Healthcare** | Forms, records, required fields, review gates |
| **Enterprise** | Scanned documents, tables, approvals, connector drafts |
| **Handwriting** | Fields requiring extra confidence handling |
| **Risk-Aware** | Documents that should not move straight through automation |

---

## Current Status

Docomply is an active product prototype and architecture exploration moving toward commercial pilots.

### Implemented Foundations

- Tauri 2 desktop shell with Rust kernel scaffold
- React desktop workspace for intake, Quick OCR, processing, documents, model registry, and settings
- Python local runtime for OCR, parse, validation, review, repair, and export flow
- Shared contracts for documents, fields, evidence, events, providers, pipeline state, and review
- Pipeline core with run planning, retry policy, state machine, and review gates
- Provider SDK and provider registry
- Domain packs for healthcare, finance, and enterprise fixtures
- Sample data and benchmark harness
- JSON, Markdown, and enterprise connector-draft exporters

Some commercial implementation details, pilot data, and partner-specific workflows may not be fully public in this repository.

---

## Workspace Layout

| Path | Description |
|------|-------------|
| `apps/desktop` | React + Tauri desktop app |
| `apps/desktop/src-tauri` | Rust desktop kernel |
| `apps/local-runtime` | Python local runtime |
| `packages/contracts` | Canonical shared contracts |
| `packages/pipeline-core` | Run planning, retry policy, state machine, review gates |
| `packages/provider-sdk` | Provider registration and adapter surfaces |
| `packages/domain-packs` | Healthcare, finance, and enterprise demo packs |
| `packages/sample-data` | Bundled fixtures and demo data |
| `tooling/benchmark` | Benchmark harness |
| `tooling/scripts` | Windows PowerShell developer workflow scripts |

---

## Prerequisites

- Node.js 24+
- pnpm 11+
- Python 3.11+
- Rust / Cargo
- Windows PowerShell

## Install

```powershell
pnpm install
```

## Core Commands

```powershell
# Run all JS/TS tests
pnpm test

# Type-check and lint
pnpm check

# Build all packages
pnpm build

# Run Python runtime tests
Push-Location apps/local-runtime
python -m pytest -q
Pop-Location
```

## Developer Scripts

```powershell
pnpm runtime         # Start Python runtime standalone
pnpm desktop         # Start React dev server
pnpm desktop:tauri   # Start full Tauri desktop app
pnpm benchmark       # Run benchmark suite
pnpm demo            # Run demo flow
pnpm test:all        # Run all tests (JS + Python)
```

## Local Runtime Notes

The Rust kernel starts the Python runtime on demand in Tauri mode. For direct runtime work:

```powershell
pnpm runtime
```

Environment variables set by the script:

| Variable | Value |
|----------|-------|
| `PYTHONPATH` | `src` |
| `DECOMPLY_RUNTIME_HOST` | `127.0.0.1` |
| `DECOMPLY_RUNTIME_PORT` | `47821` |
| `DECOMPLY_STATE_ROOT` | `<repo>/.docomply/runtime` |

## Demo Flow

1. Run `pnpm desktop:tauri`
2. Import a document from Inbox with **Pick from device** or use a bundled fixture
3. Run the local pipeline from the workspace
4. Review queued documents from **Reviewed** or browse imported files from **All Documents**
5. Approve/export and save the produced artifact to disk
6. Run `pnpm benchmark` to inspect the baseline fixture metrics

---

## License

This repository is currently maintained as a product prototype and technical case study. Licensing and commercial usage terms may change as the product moves toward pilots and deployment.
