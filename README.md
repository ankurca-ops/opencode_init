# CPA NY Document Generator

A browser-based document generator for CPA workflows in New York, USA.

## Features

- Generate client-ready CPA documents from editable templates:
  - Engagement Letter
  - Invoice
  - Tax Organizer Checklist
- Fill core fields (firm, CPA, client, address, tax year, fee, due date)
- Add optional custom clauses/notes
- Instant preview before export
- Export generated document to:
  - `.txt`
  - `.json` (payload + rendered content)

## Run

Open `index.html` directly in a browser.

Optional local server:

```bash
python -m http.server 8000
```

Then open `http://localhost:8000`.

## Notes

- This generator provides editable templates and is not legal advice.
- Review all generated content for your firm policies and NY/US regulatory needs before sending.
