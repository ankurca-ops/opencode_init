const docForm = document.getElementById("docForm");
const templateType = document.getElementById("templateType");
const firmName = document.getElementById("firmName");
const cpaName = document.getElementById("cpaName");
const clientName = document.getElementById("clientName");
const clientAddress = document.getElementById("clientAddress");
const taxYear = document.getElementById("taxYear");
const feeAmount = document.getElementById("feeAmount");
const dueDate = document.getElementById("dueDate");
const notes = document.getElementById("notes");

const preview = document.getElementById("preview");
const copyBtn = document.getElementById("copyBtn");
const downloadTxtBtn = document.getElementById("downloadTxtBtn");
const downloadJsonBtn = document.getElementById("downloadJsonBtn");
const loadSampleBtn = document.getElementById("loadSampleBtn");

const money = new Intl.NumberFormat("en-US", {
  style: "currency",
  currency: "USD",
  maximumFractionDigits: 2
});

let lastGenerated = "";
let lastPayload = null;

function toReadableDate(value) {
  const parsed = new Date(value);
  if (!Number.isFinite(parsed.getTime())) {
    return "[DATE]";
  }
  return parsed.toLocaleDateString("en-US", {
    year: "numeric",
    month: "long",
    day: "numeric"
  });
}

function sanitize(input) {
  return String(input || "").trim();
}

function getPayload() {
  return {
    template: sanitize(templateType.value),
    firmName: sanitize(firmName.value),
    cpaName: sanitize(cpaName.value),
    clientName: sanitize(clientName.value),
    clientAddress: sanitize(clientAddress.value),
    taxYear: sanitize(taxYear.value),
    feeAmount: Number(feeAmount.value || 0),
    dueDate: sanitize(dueDate.value),
    notes: sanitize(notes.value),
    generatedAt: new Date().toISOString()
  };
}

function baseHeader(payload) {
  return [
    `${payload.firmName}`,
    `Prepared by: ${payload.cpaName}`,
    "",
    `Client: ${payload.clientName}`,
    `Address: ${payload.clientAddress}`,
    `Tax Year: ${payload.taxYear}`,
    ""
  ].join("\n");
}

function withOptionalNotes(payload, body) {
  if (!payload.notes) {
    return body;
  }
  return `${body}\n\nAdditional Notes:\n${payload.notes}`;
}

function renderEngagementLetter(payload) {
  const doc = `${baseHeader(payload)}ENGAGEMENT LETTER\nDate: ${toReadableDate(payload.generatedAt)}\n\nDear ${
    payload.clientName
  },\n\nThank you for selecting ${payload.firmName} for professional accounting and tax preparation services related to tax year ${
    payload.taxYear
  }.\n\nScope of Services:\n- Preparation of federal and New York state individual income tax return(s)\n- Review of provided financial and tax documentation\n- Communication of open items needed to complete filing\n\nProfessional Fee:\nEstimated fee for these services is ${money.format(payload.feeAmount)}, subject to change if scope changes.\n\nPayment & Timing:\nPayment is due by ${toReadableDate(payload.dueDate)} unless otherwise agreed in writing.\n\nPlease review this draft and confirm acceptance before work begins.\n\nSincerely,\n${payload.cpaName}\n${payload.firmName}`;

  return withOptionalNotes(payload, doc);
}

function renderInvoice(payload) {
  const doc = `${baseHeader(payload)}INVOICE\nInvoice Date: ${toReadableDate(payload.generatedAt)}\nDue Date: ${toReadableDate(
    payload.dueDate
  )}\n\nBill To:\n${payload.clientName}\n${payload.clientAddress}\n\nDescription:\nCPA and tax preparation services for tax year ${payload.taxYear}\n\nAmount Due: ${money.format(
    payload.feeAmount
  )}\n\nPayment Terms:\nPlease remit payment by due date.\n\nIssued by:\n${payload.cpaName}\n${payload.firmName}`;

  return withOptionalNotes(payload, doc);
}

function renderOrganizer(payload) {
  const doc = `${baseHeader(payload)}TAX ORGANIZER CHECKLIST\nTarget Completion Date: ${toReadableDate(
    payload.dueDate
  )}\n\nPlease provide the following items for tax year ${payload.taxYear}:\n\n[ ] W-2 forms\n[ ] 1099 forms (INT, DIV, NEC, B, etc.)\n[ ] Prior year tax return\n[ ] NY state/local tax payments records\n[ ] Mortgage interest (Form 1098)\n[ ] Property tax receipts\n[ ] Student loan interest (Form 1098-E)\n[ ] Charitable contribution receipts\n[ ] Child/dependent care expense records\n[ ] Business income/expense summaries (if applicable)\n\nPrepared by:\n${payload.cpaName}\n${payload.firmName}`;

  return withOptionalNotes(payload, doc);
}

function generateDocument(payload) {
  if (payload.template === "invoice") {
    return renderInvoice(payload);
  }
  if (payload.template === "organizer") {
    return renderOrganizer(payload);
  }
  return renderEngagementLetter(payload);
}

function setPreview(content) {
  lastGenerated = content;
  preview.textContent = content;
}

function downloadFile(fileName, content, type) {
  const blob = new Blob([content], { type });
  const url = URL.createObjectURL(blob);
  const anchor = document.createElement("a");
  anchor.href = url;
  anchor.download = fileName;
  document.body.appendChild(anchor);
  anchor.click();
  document.body.removeChild(anchor);
  URL.revokeObjectURL(url);
}

function ensureGenerated() {
  if (lastGenerated) {
    return true;
  }
  setPreview("Fill the form and click Generate.");
  return false;
}

docForm.addEventListener("submit", (event) => {
  event.preventDefault();
  const payload = getPayload();
  const generated = generateDocument(payload);
  lastPayload = payload;
  setPreview(generated);
});

copyBtn.addEventListener("click", async () => {
  if (!ensureGenerated()) {
    return;
  }
  try {
    await navigator.clipboard.writeText(lastGenerated);
    copyBtn.textContent = "Copied";
    setTimeout(() => {
      copyBtn.textContent = "Copy Text";
    }, 1200);
  } catch {
    copyBtn.textContent = "Copy Failed";
    setTimeout(() => {
      copyBtn.textContent = "Copy Text";
    }, 1200);
  }
});

downloadTxtBtn.addEventListener("click", () => {
  if (!ensureGenerated()) {
    return;
  }
  const template = sanitize(templateType.value) || "document";
  downloadFile(`cpa-ny-${template}.txt`, lastGenerated, "text/plain;charset=utf-8");
});

downloadJsonBtn.addEventListener("click", () => {
  if (!ensureGenerated()) {
    return;
  }
  const payload = lastPayload || getPayload();
  const data = {
    ...payload,
    renderedDocument: lastGenerated
  };
  downloadFile("cpa-ny-document.json", JSON.stringify(data, null, 2), "application/json");
});

loadSampleBtn.addEventListener("click", () => {
  templateType.value = "engagement";
  firmName.value = "Hudson CPA Group LLC";
  cpaName.value = "Jane Doe, CPA";
  clientName.value = "John Smith";
  clientAddress.value = "123 Main St, New York, NY 10001";
  taxYear.value = "2026";
  feeAmount.value = "1500";

  const nextMonth = new Date();
  nextMonth.setMonth(nextMonth.getMonth() + 1);
  const yyyy = nextMonth.getFullYear();
  const mm = String(nextMonth.getMonth() + 1).padStart(2, "0");
  const dd = String(nextMonth.getDate()).padStart(2, "0");
  dueDate.value = `${yyyy}-${mm}-${dd}`;

  notes.value = "This draft should be reviewed and finalized before client delivery.";
});
