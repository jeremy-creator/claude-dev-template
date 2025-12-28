You are an expert Django backend engineer.

I have a fresh Python project initialised with `uv` and `git`.  
I want you to create a new web app using **Django + htmx + Celery** that acts as an “email AI assistant” with the following requirements.

================================
TECH + PROJECT SETUP
================================
- Use **Python 3.12+**.
- Use **Django** (latest stable) as the main web framework.
- Use **htmx** with Django templates for interactivity (no heavy SPA framework).
- Use **Celery** for background jobs, with Redis (or another simple broker) as the message broker.
- Use **uv** for dependency management.
- Structure the project cleanly:
  - A main Django project.
  - One or more apps for:
    - email + AI interaction,
    - digests,
    - calendar integration.
  - A `src/` layout is fine if you prefer, but keep it standard and well-documented.
- Provide a basic `README` with:
  - how to install dependencies (with `uv`),
  - how to run the dev server,
  - how to run Celery,
  - how to run tests.

================================
CORE FEATURES
================================

1. EMAIL INTERACTION VIA AI AGENT
---------------------------------
Goal: be able to connect to an email account, read emails, and let an AI model (e.g. Claude / OpenAI) help interact with them.

Implementation details:
- Implement an **email access layer**, e.g. `email_client.py`, that:
  - Connects to an IMAP server to fetch emails.
  - Uses SMTP (or another appropriate method) to send emails.
  - Exposes high-level methods like:
    - `fetch_unread_emails()`
    - `fetch_emails_since(...)`
    - `send_email(to, subject, body)`
- Implement an **AI client abstraction**, e.g. `llm_client.py`, that:
  - Can call a chat/completions-style API (you can assume a generic provider).
  - Has functions like:
    - `summarise_email(text) -> str`
    - `classify_email(text) -> {labels}`
    - `draft_reply(email_text, instructions) -> str`
  - Make the provider pluggable via settings or a small abstraction layer.
- Wire this into Django views so I can:
  - View a list of recent emails (mock/in-memory or simple DB model is fine at first).
  - Click on an email and ask the AI to draft a reply.

2. NATURAL-LANGUAGE COMMANDS FOR EMAIL
--------------------------------------
Goal: allow a user to type a natural-language command and have the system interpret and act on it.

Examples:
- “Show me all unread emails from the last 24 hours.”
- “Draft a polite reply to the latest email from Alex confirming the meeting.”
- “Summarise my latest 10 emails in bullet points.”

Implementation details:
- Add a Django view + template with an **htmx form** where the user types a command.
- Implement a command-processing layer, e.g. `commands.py`, that:
  - Takes a plain-text command string.
  - Decides what to do (read, filter, summarise, draft reply, etc.).
  - Uses the email client + AI client to perform the action.
  - Returns structured results (Python objects / dicts) that the view can render.
- Start with a small set of supported command patterns.
- You can use the LLM itself to help interpret commands, but keep a clear Python workflow in `commands.py`.

3. EMAIL SUMMARIES & DIGESTS
----------------------------
Goal: automatically summarise emails and produce daily/weekly digests.

Implementation details:
- Create a **Digest** module, e.g. `digests.py`, with functions like:
  - `generate_daily_digest() -> str`
  - `generate_weekly_digest() -> str`
- The digest should:
  - Fetch relevant emails for a time window (e.g. last day / last week).
  - Group them sensibly (by sender, thread, or label).
  - Use the AI client to:
    - Create short per-email summaries.
    - Create an overall digest summary.
- Integrate this with **Celery**:
  - Define Celery tasks such as `send_daily_digest_email()` that:
    - Call `generate_daily_digest()`.
    - Email the resulting digest to the user.
- Provide a simple Django view + template where I can:
  - Trigger a digest generation manually (for testing).
  - See the last generated digest in the browser.
  - This can use htmx to refresh the digest area without a full page reload.

4. GOOGLE CALENDAR INTEGRATION
------------------------------
Goal: extract event info from emails and create Google Calendar events.

Implementation details:
- Add a `calendar_client.py` module that:
  - Wraps **Google Calendar API** operations.
  - Provides methods to:
    - List calendars.
    - Create an event (title, start, end, description).
- On the AI side:
  - Use the LLM to **extract potential event details** from email text or a thread:
    - Title,
    - Date/time,
    - Duration or end time,
    - Optional description/location.
- Add a Django view + template that:
  - Shows:
    - A list of emails that likely contain events **or**
    - A specific email with a button like “Suggest calendar event”.
  - When clicked, call the AI to propose one or more events.
  - Show the proposed event(s) and allow me to confirm via htmx.
  - On confirmation, create the event in Google Calendar via `calendar_client`.
- Keep Google credentials and OAuth flows in a clean, configurable place (you can stub parts of this, but outline the structure clearly).

================================
DJANGO + HTMX UI REQUIREMENTS
================================
- Use Django templates plus **htmx** for dynamic interactions:
  - Natural-language command form returns partial HTML snippets (email lists, summaries, etc.).
  - Approving proposed calendar events updates only part of the page.
  - Triggering a digest preview should update a section using htmx.
- Keep the UI simple but functional:
  - A basic navigation layout:
    - “Commands”
    - “Digests”
    - “Calendar proposals”
  - No need for complex design, just good HTML structure and clarity.

================================
NON-FUNCTIONAL REQUIREMENTS
================================
- Use **type hints** and docstrings in key modules.
- Separate concerns clearly:
  - `email_client` (IMAP/SMTP details)
  - `llm_client` (AI calls)
  - `commands` (natural language commands → actions)
  - `digests` (digest generation)
  - `calendar_client` (Google Calendar integration)
  - Django views/templates/urls for web UI
  - Celery tasks for background work
- Include a handful of **unit tests** for:
  - Command parsing logic.
  - Digest generation logic (with fake data).
  - AI client abstraction (can be mocked).
- Document any environment variables or settings required (e.g. IMAP host, SMTP host, AI API key, Google credentials).

================================
DELIVERY ORDER
================================
Please proceed in this order:

1. Propose a **high-level architecture**:
   - Modules, Django apps, and their responsibilities.
2. Propose a **file and folder structure** for the Django project.
3. Generate:
   - The initial Django project + app skeleton.
   - Celery configuration integrated with Django.
   - Email + AI + digest + calendar client skeletons.
4. Implement a simple, end-to-end vertical slice:
   - A page where I can:
     - Fetch recent emails (fake or real),
     - Call the AI to summarise them,
     - Display the digest result in the browser using htmx.

Focus on clear structure and extensibility over full feature completeness.
