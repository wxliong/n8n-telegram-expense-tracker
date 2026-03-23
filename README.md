# 💸 Telegram Expense Tracker (COGS) — n8n Automation

A self-hosted, AI-powered COGS expense tracking system built with **n8n**, enabling multi-line item expense logging via a Telegram bot interface. The system manages complex multi-turn conversation state through Airtable session management, guiding users through a structured item-by-item approval flow before finalising entries to Google Sheets.

---

## Workflow Overview

<!-- Replace with your actual screenshot -->
<img src="screenshots/cogs-workflow-1.png" width="280" height="510"/>
<img src="screenshots/cogs-workflow-2.png" width="300" height="510"/>

---

## Tech Stack

| Component | Details |
|---|---|
| Workflow Automation | n8n (self-hosted on Raspberry Pi) |
| Bot Interface | Telegram Bot API |
| AI Agent | Google Gemini Flash (via LangChain) |
| Session Management | Airtable |
| Reporting | Google Sheets |
| Language | JavaScript (n8n Code nodes) |

---

## How It Works

### Overview
The workflow handles multi-line item COGS expenses submitted via Telegram. As Telegram bots are stateless, Airtable is used as a session store to maintain conversation context across multiple user interactions. Each callback from the user reloads the session, processes the action, and updates state before responding.

### Step-by-Step Flow

**1. Expense Submission**
- User sends a natural language expense message to the Telegram bot
- AI Agent (Gemini Flash) parses the input and extracts structured line items and permanent details (vendor, date, etc.)
- A new Airtable session is created to store the parsed data and track progress

**2. Permanent Details Confirmation**
- Bot presents the extracted permanent details (vendor, date, etc.) to the user via Telegram inline buttons
- User can **approve** or **edit** the details
- On edit, user submits updated values and only changed fields are applied via delta filtering

**3. Item-by-Item Review**
- Bot presents each line item one at a time for review
- User can **approve**, **edit**, or **discard** each item individually
- On edit, updated item details are diffed against the original and only changes are applied
- Session state is updated in Airtable after each action, tracking which item is currently being reviewed

**4. Finalisation**
- Once all items are reviewed, approved items are appended to Google Sheets
- Airtable session and temporary records are cleaned up
- A summary message is sent to the user via Telegram

---

## Workflow Architecture

```
Telegram Message
      │
      ▼
AI Agent (Gemini Flash)
  └─ Parses natural language
  └─ Extracts line items + permanent details
      │
      ▼
Airtable Session Created
  └─ Stores full state across callbacks
      │
      ▼
Telegram: Confirm Permanent Details
  ├─ Approve → proceed to items
  └─ Edit → delta filter → update → re-confirm
      │
      ▼
Telegram: Item-by-Item Review Loop
  ├─ Approve → next item
  ├─ Edit → delta filter → update → re-present
  └─ Discard → next item
      │
      ▼
All Items Reviewed
      │
      ▼
Google Sheets ← Append approved items
Airtable ← Clean up session records
Telegram ← Send summary to user
```

---

## Key Engineering Decisions

**Airtable as session store**: since n8n workflows are stateless between Telegram webhook calls, Airtable acts as a lightweight database to persist session state (current item index, parsed expense data, approval status) across the full multi-turn conversation.

**Delta filtering on edits**: rather than replacing entire records on edit, the `Filter New Item Details` and `Filter New Permanent Details` code nodes diff the original vs updated values and apply only changed fields, reducing unnecessary Airtable writes.

**Switch-based state machine**: three Switch nodes (`Check Status`, `Check Process`, `Check Telegram's Action`) implement a state machine that routes each Telegram callback to the correct handler based on session state, enabling a clean separation of concerns across the workflow.

---

## 📁 Repository Structure

```
.
├── workflows/
│   └── COGS_Expense.json       # Full COGS expense workflow (44 nodes)
├── screenshots/
│   └── cogs-workflow.png       # n8n canvas screenshot
└── README.md
```

---

## Setup

1. Import `COGS_Expense.json` into your n8n instance via **Workflows → Import from file**
2. Configure the following credentials in n8n:
   - `Telegram Bot API` — create a bot via [@BotFather](https://t.me/BotFather)
   - `Google Gemini API` — obtain from [Google AI Studio](https://aistudio.google.com)
   - `Airtable API` — obtain from your Airtable account settings
   - `Google Sheets OAuth2` — set up via Google Cloud Console
3. Update the Airtable base ID and table names in the relevant nodes
4. Update the Google Sheets spreadsheet ID in the append nodes
5. Activate the workflow

---

## Security Notes

All API keys, bot tokens, and credentials are managed via n8n's built-in credentials manager and are not stored in the workflow JSON file.
