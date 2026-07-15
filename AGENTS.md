# Repository Agent Guide

## App boundaries
- This is a dependency-free browser app: `index.html` is the entrypoint, `app.js` owns all generation/export behavior, and `styles.css` owns the UI.
- There is no package manifest, build step, automated test suite, lint config, or CI workflow. Do not invent `npm` commands.
- `scripts/` and `SETUP-OPENCODE-BOOTSTRAP.md` are reusable OpenCode scaffolding utilities, not part of the CPA app runtime.

## Run and verify
- Run directly by opening `index.html`, or serve the root with `python -m http.server 8000` and open `http://localhost:8000`.
- Check JavaScript syntax with `node --check app.js`.
- For behavior changes, manually generate all three templates (engagement letter, invoice, organizer), then check required-field validation, preview, copy, `.txt` download, and `.json` download.

## Product constraints
- Generated documents are drafts, not legal advice. Preserve the README disclaimer and avoid claiming that templates guarantee NY/US legal, tax, or regulatory compliance.
- The current app is entirely client-side and makes no network requests or persistent client-data writes. Do not add transmission or storage of client information unless explicitly requested.
- Keep sample data fictional; never add real taxpayer identifiers or client records.

## Bootstrap scripts
- `scripts/new-oc-project.ps1` requires PowerShell 5.1 and scaffolds OpenCode config/context files. Existing files are skipped unless `-Force` is passed.
- Do not run `new-oc-project -Force` in this repository without reviewing its embedded templates: it can overwrite `AGENTS.md` and other project instructions.
- `scripts/install-new-oc-project.ps1` modifies the user's PowerShell profile. Run it only when the user explicitly asks to install the global helper.
