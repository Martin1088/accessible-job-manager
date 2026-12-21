# Changelog

All notable changes to this project are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
maintained by hand — an entry belongs in the same commit as the change it
describes. Versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html); a released version
is a git tag `vX.Y.Z`, and `./release.sh` is what creates one.

**Nothing has been released yet.** `[Unreleased]` is what the first tag will
publish. Everything below it, under *Project history*, predates this file and
was reconstructed from the git log afterwards — grouped by month and by theme
rather than by version, because there were no versions. It is there for
orientation, not as a record of releases that happened.

## [Unreleased]

### Added

### Changed

### Fixed

## [0.2.1] - 2026-12-21

### Changed

- The Scaleway pilot sets `LLM_MAX_OUTPUT_TOKENS` (new variable `llm_max_output_tokens`,
  default 1500). The app's default of 300 cut off the model's answer on longer postings.

### Removed

- The Scaleway pilot no longer defines the two Serverless SQL databases left over from
  the move to Managed PostgreSQL; applying it deletes them if they still exist.

### Fixed

- Buttons whose spoken name did not contain their visible text now start with it, in all
  four languages (WCAG 2.5.3, Label in Name). Voice control users can say what they see,
  e.g. "click Send as email", which previously matched nothing because the button was
  announced as "Send the application to … by email". Affects the application list's
  status, preview, download and email buttons, the document defaults and review sharing,
  the posting suggestions in the company form, link insertion in cover letters, and the
  date filter reset.

## [0.2.0] - 2026-11-06

### Added

- Legal documents can be read from an object-storage bucket instead of a directory
  (`LEGAL_DOCUMENTS_S3_BUCKET`, optional `LEGAL_DOCUMENTS_S3_PREFIX`), for platforms that
  cannot mount files into a container, such as Scaleway Serverless Containers. Setting both
  sources fails startup. Edits are picked up within `reload-interval` without a restart.
- The bundled imprint and privacy policy name whoever runs the deployment, from
  `LEGAL_OPERATOR_NAME`, `LEGAL_OPERATOR_EMAIL` and `LEGAL_OPERATOR_ADDRESS` (Helm:
  `legal.operator`). Unset, both pages say "not provided" and the log warns, so the
  application can be tried out without writing an imprint first. Own documents may use
  the same `{{operator.name}}`, `{{operator.email}}` and `{{operator.address}}`
  placeholders.
- The profile page downloads every archived job posting as one ZIP
  (`GET /api/export/job-postings`), one folder per company, each PDF named by position,
  date and label. A posting whose stored file cannot be read is listed in `MISSING.txt`
  instead of failing the download.
- "Send as email" in the Applications list sends the whole application through the
  user's own mail app: recipient, subject, the letter as text, the letter as a PDF and
  every enclosed document. The attachments are assembled in the browser and never stored
  or sent by the server. Three routes, the one this device supports best offered first:
  the system share sheet (Web Share API with files), a downloadable `.eml` draft
  (`X-Unsent`, so classic Outlook opens it ready to send; Apple Mail and Thunderbird
  need "Send again" / "Edit as new"), or `mailto:` with the files downloaded to attach
  by hand. The email draft endpoints return a `shortBody` for `mailto:`, which a full
  letter would overflow. The bundled privacy policy says how this works.
- `GOTENBERG_AUTH_TOKEN` is sent to Gotenberg as `X-Auth-Token`, so a Gotenberg behind
  Scaleway's IAM (a private Serverless Container) can be called. Unset, no header is sent.
- `JOB_POSTING_LLM_PROVIDER=openai` talks to any OpenAI-compatible `/chat/completions`
  endpoint in structured-output mode, e.g. Scaleway Generative APIs. Configured with
  `OPENAI_BASE_URL`, `OPENAI_MODEL` and `OPENAI_API_KEY` (bearer token); the CV matching
  inherits them or takes its own `CV_MATCHING_OPENAI_*`. Until now `openai` was an unknown
  provider and failed startup.
- An application records which documents go with it: CVs, certificates and other PDFs,
  chosen per application in the Applications list ("Documents" action). The list shows
  how many each application has. When the panel opens for an application with nothing
  enclosed yet, the default CV and certificate in the position's language are
  preselected; nothing is stored until "Save documents". Endpoints:
  `GET /api/applications/documents`, `PUT /api/applications/{id}/documents`. Deleting a
  document or an application removes the link (new table `application_documents`, both
  foreign keys `ON DELETE CASCADE`).
- A cover letter lists the documents enclosed with its application under "Enclosures",
  after any lines written in the letter form; a label already among those lines is not
  repeated. The text preview, the PDF and the email draft show the same list. HTML
  templates only - a Word template has no enclosures field.
- "Application PDF" in the Applications list: the cover letter followed by the enclosed
  documents in reading order (CV, certificates, others), as one PDF to attach to a mail
  or upload to an application form. Works for HTML and Word templates alike
  (`POST /api/html/cover-letter/{applicationId}/bundle/{templateId}`,
  `POST /api/word/cover-letter/{applicationId}/fill/{documentId}/bundle`). An encrypted
  or unreadable enclosure is refused with its name rather than failing the whole request.

- A position has an application deadline. The deadline a job posting states
  (`validThrough`) is carried from the import into the company form, can be edited
  there, and is shown in the position's details and copied along with an advisor's
  suggestion. It is stored in a new `date` column, `application_deadline`; the old,
  never-written `deadline` timestamp column on `company_positions` can be dropped by
  hand (`ALTER TABLE company_positions DROP COLUMN deadline;`).
- "Check my fit" holds the user's CV against a job posting and lists, requirement by
  requirement, what the CV covers and which skills are missing, each with the posting's
  wording, the CV passage that shows it, an assessment and a suggestion
  (`POST /api/matching`, `POST /api/matching/text`). Quotes the model did not take
  word for word from the posting or the CV are left out rather than shown as theirs.
  The demo answers with a fixed example result.
- The CV matching can use its own model, configured under `cv-matching` in
  `application.yml` (`CV_MATCHING_MODEL`, `CV_MATCHING_LLM_PROVIDER`, …). Every value
  falls back to the job posting extraction's, so nothing has to be set; a larger model
  than the 3B default judges a CV noticeably better, and the provider may differ
  (Ollama for the extraction, Azure OpenAI for the matching, or the other way round).
  Read timeout, output tokens and Ollama's context window (`num_ctx`, 16384) have
  their own defaults. The Helm chart takes `llm.ollama.matchingModel` and pulls it
  alongside the extraction's model.
- The new-company form has a "Create and apply" button next to "Create": it saves the company
  and opens the application form for its first position.
- A document can be marked as the default CV, certificate or cover letter template for
  its language - one default of each per language (`GET /api/documents/defaults`,
  `PUT`/`DELETE /api/documents/{id}/default`). Deleting the document, or changing its
  type or language, removes it as a default. On the Documents page each CV,
  certificate and Word template has a "Make default" / "Remove default" action and a
  Default column. The default CV in the interface language is preselected when
  checking your fit for a job, and the default Word template in the language a
  position is applied in is preselected in the applications' cover letter picker.
- In Companies and Applications, a company's name now opens its details: locations,
  contact, email, website, how and in which language to apply, and notes. Only the
  fields that are filled in are shown.
- The header now has an accessibility button (the universal-access symbol) on every
  page. It opens the display & accessibility settings directly, so reaching them no
  longer takes a trip through the account menu.
- The requested OIDC scopes are configurable via `OIDC_SCOPE` (default unchanged:
  `openid, email, profile`), so identity providers such as Pocket ID that only emit the
  `groups` claim for a `groups` scope can be used. A local Pocket ID stack
  (`dev/pocket-id.yml`) sits alongside the Authentik one for testing.
- Users can share a `.docx` cover letter template with one of their active reviewers
  directly from My Documents, via a new "Share for review" action.
- Reviewers can now upload a `.docx` review of a document they were given access to,
  from a new "Documents to Review" page; it is shared back to the document's owner as a
  separate, new document, visible under a new "Feedback from reviewers" section on the
  owner's My Documents page.
- Spanish is now a supported interface language, alongside English, German and Dutch,
  and a supported cover-letter/document language.

### Changed

- The Scaleway pilot infrastructure now uses one Managed Database for PostgreSQL (`DB-DEV-S`,
  no backups) in a Private Network instead of two always-warm Serverless SQL databases, which
  cost about €195 a month. This removes the cold start (SQLSTATE 57P03). It is a fresh start
  without data migration; see `docs/scaleway.md`.
- "Send as email" no longer sets the applied date by itself. After the hand-over it asks
  whether the application went out, and only "Yes, mark as sent" sets the date to today
  and a draft to `SENT`.
- "Check my fit" no longer asks which CV to compare. It always compares the default CV
  in the interface language, names it on the page, and follows a language switch. Without
  a default CV in that language it says so and links to Documents; it no longer falls
  back to a default in another language or to the newest upload.
- On the home page, the CV check is now opened from the posting import: "Check against
  my CV" sits next to "Use for new company" and shows the check on the page with the
  posting's link (or pasted text) already filled in. "Use for new company" is repeated
  under the check, so the company can be created from there. The check is no longer
  always shown in the demo, and the teaser link to `/matching` is gone (the page
  itself remains).
- Table column headings and captions are larger and easier to read, in every table and
  in the mobile card layout.
- Companies, Applications and Documents now list the most recently changed entry first.
  Clicking a column header a third time returns to that order.
- The privacy policy and legal notice are no longer built into the application. Each
  deployment publishes its own complete documents, per language, as structured YAML
  supplied through Helm values (`legal.documents`), a mounted directory
  (`LEGAL_DOCUMENTS_DIR`) or, on Azure Container Apps, the YAML files in
  `deploy/azure/legal/` — no rebuild, one image for every organisation. A deployment
  that supplies none keeps the documents bundled with the image, unchanged. Supplying any
  language of a document takes that document over completely: no language of it falls
  back to the bundled text, because that text names the upstream author rather than the
  operator. The pages are served from the new public `GET /api/legal/{slug}` and rendered
  by a template that fixes the accessible semantics, so no deployment can publish
  unstructured or unsafe markup.

- The Azure Container Apps deployment (`deploy/azure/main.bicep`) now publishes its own
  privacy policy and legal notice instead of the ones bundled in the image, which named
  Garage S3 and Authentik — neither of which that template deploys — and omitted Azure
  OpenAI, which receives the text of imported job postings. The new documents also carry
  the invite-only test instance's warning not to enter real personal data. Two
  placeholders (postal address, end of the test phase) must be filled before the link is
  shared.

- The reviewer dashboard now follows the advisor dashboard: the same DIN 5008
  correspondence design and reference line, a My Users table of everyone who
  linked you as their reviewer, and review requests you can accept or decline
  there. It also follows the dark and high-contrast themes.

### Fixed

- On the Documents page, choosing a file to upload, or editing a document, now moves
  focus to the form that has to be completed - scrolled to the top of the screen -
  and back to the button it came from once the form is saved or cancelled. Before,
  focus stayed on the upload button far down the page and the form opened unnoticed
  at the top. A PDF's form is titled "New document" / "Edit document" rather than
  "New template".
- On a phone, the posting import's result list pushed the home page about 45px
  sideways: a long website URL could not wrap. Values in the list now wrap anywhere.
- Uploading a document to Garage failed with `Invalid payload signature` (400) since
  the AWS SDK update to 2.55: the SDK now sends a CRC32 checksum on every upload as an
  `aws-chunked` body, which Garage does not accept. The S3 client sends checksums only
  where S3 requires them again (`requestChecksumCalculation`/`responseChecksumValidation`
  `WHEN_REQUIRED`).
- In the Applications table, a long status ("Vorstellungsgespräch geplant") and the
  edit/delete buttons are no longer cut off at high zoom. Columns now grow to fit their
  content, and a table too wide for the screen scrolls sideways; the scroll area can be
  reached and scrolled with the keyboard.
- The font chosen in the display & accessibility settings (sans-serif, serif,
  dyslexia-friendly) now applies on every screen. Headings, company names and labels on
  the user, advisor and reviewer pages used to keep the serif and monospace fonts
  regardless of the choice.
- Saving a cover letter template that was changed in the meantime - in another tab, say -
  no longer silently overwrites the newer version. The save is refused with a message
  asking to reload first (`PUT /api/html/cover-letter/template/{id}` answers 409 when
  the request's `version` is stale). A lost optimistic-locking race anywhere else now
  also answers 409 instead of 500.
- After creating or updating a cover letter template, the response carries the real
  `createdAt` and the new `version`; it used to return `createdAt: null` on creation
  and the previous version after an update.

## [0.1.0] - 2026-09-14

### Added

- Job posting import checks whether the PDF snapshot can be rendered right
  after a URL import succeeds. When it cannot (a consent wall, a page too heavy
  for Chromium, Gotenberg unreachable), the importer now says so and offers to
  attach a printed PDF, which is filed with the company as the posting record —
  previously that copy failed silently at company-creation time.
- Optional encryption at rest for the S3/Garage document store (SSE-C). With
  `S3_SSE_C_MODE=sse-c` and a 32-byte `S3_SSE_C_KEY`, Garage stores every
  document encrypted under a key it does not keep, so losing the key loses the
  documents. Off by default, and switching it on does not convert what is
  already in the bucket — those objects become unreadable. A missing or
  malformed key fails startup rather than the first upload. S3/Garage only; the
  `azure` provider is unaffected.

### Removed

- `POST /api/posting/extractors/test`, which reported each extractor tier's raw
  output for a URL, is no longer part of the deployed application. It was a
  manual development tool that no part of the frontend called, and it reached
  the same fetch `/full-chain` performs — so nothing that could be learned from
  it is now out of reach for an authenticated session. The tier-by-tier view it
  provided moved to a fixture harness in the test sources, which additionally
  covers the case the endpoint never could: a board like Indeed that answers 403
  to any server, whose page has to come from a browser regardless.

### Changed

- Upgraded to Spring Boot 4.1.1 (from 3.5.16, which reached end of life on
  2026-06-30 with no further patches). Brings Spring Framework 7, Spring
  Security 7 and Hibernate 7. REST JSON (de)serialization now runs on Jackson
  3 by default; the job posting extraction and LLM client code that
  constructs `com.fasterxml.jackson.databind.ObjectMapper` directly keeps
  working unchanged via the added `spring-boot-jackson2` compatibility
  module, which Spring ships for exactly this gradual-migration case.
  `AdzunaJobSearchSource`, which talks to `RestClient` directly rather than
  through an injected `ObjectMapper`, now reads its response with Jackson 3's
  own `JsonNode` instead, since `RestClient`'s default converter no longer
  understands the Jackson 2 type. Boot 4 also modularized what used to be one
  `spring-boot-autoconfigure` jar: `RestClient.Builder` autoconfiguration
  moved to its own starter (added as a main dependency, since nothing pulled
  it in transitively any more), `ErrorController` moved packages, and the
  `@WebMvcTest`/`@DataJpaTest` slices and their security autoconfiguration
  moved into separate test starters (added alongside the existing test
  starter). None of this changes application behavior; the OIDC login flow
  and CSRF handling were re-verified end to end against the dev Authentik
  stack.
- Importing a posting from a URL now reads the page as a browser renders it.
  `POST /api/posting/overview` prints the URL through Gotenberg's Chromium and
  extracts from that, instead of fetching HTML and reducing it to text — so a
  posting whose body is written by JavaScript imports instead of arriving empty,
  which is the case the importer has been recording as `JS_REQUIRED` all along.
  Nothing is given up: that path never read the page's markup, only its visible
  text. The full-chain extraction still fetches HTML, because its JSON-LD and
  microdata tiers cannot survive a PDF. If Gotenberg is unreachable the old
  fetch still runs, so a plain posting imports during an outage.
- Job posting snapshots are tagged, so the archived PDF carries a structure tree
  and reading order. They are deliberately not marked as PDF/UA-1: the structure
  comes from a third party's markup that nothing has checked, and claiming
  conformance for it would mislead the assistive technology that trusts the
  claim. The snapshot keeps rendering with print styles — a screen layout put on
  paper lands the site's cookie banner across the posting and cuts lines off at
  the right margin — while the new extraction render uses screen styles, where a
  banner costs only tokens and a print stylesheet hiding the body would cost the
  import.
- Renders are cached per user, URL and purpose for a couple of minutes. One
  import asks for the same URL up to four times across `/overview`,
  `/full-chain`, `/snapshot-validate` and `/snapshot`; this keeps that at the two
  Chromium renders it took before, rather than four.
- The build version comes from `git describe` instead of a hardcoded
  `0.0.1-SNAPSHOT`, so jar, tag and image tag are the same version. The image
  build passes it in with `-Pversion=`, having no `.git` of its own.

### Fixed

- A failed extraction says which failure it was. Every transport error from
  either model provider was reported as "extraction service unavailable" with
  the cause discarded, so a read timeout, a refused connection and the model
  answering an error were indistinguishable — and none of them reached a log,
  because only unhandled exceptions were logged. Timeouts and upstream errors
  now have their own messages, the cause is kept (which is what lets
  `FailureCategory` classify a timeout as one), a 5xx is logged with it, and a
  failed model call is recorded in the import diagnostics under
  `LLM_SERVICE_UNAVAILABLE`.
- The Azure extraction client had no connect or read timeout at all, so an
  endpoint that accepted the connection and never answered held the request open
  indefinitely. Both providers now read `job-posting.parser.connect-timeout-seconds`
  and `read-timeout-seconds`, as the Gotenberg client already did.
- SSRF hardening. The URL validator that guarded job posting fetches existed in
  two identical copies; it is now one `OutboundUrlGuard`, used by the parser, the
  snapshot service and the Oracle HCM extractor (which previously concatenated an
  unvalidated host out of the user's URL). It additionally rejects ranges the JDK
  predicates miss — CGNAT `100.64.0.0/10`, `198.18.0.0/15`, `192.0.0.0/24`, and
  IPv4 addresses arriving as IPv4-mapped IPv6 — and pins a positive DNS cache TTL
  so the address it approved is the one actually connected to.
- Gotenberg is on its own Docker network with no route to Postgres, Garage or
  Traefik. Its Chromium fetches job posting URLs itself and follows its own
  redirects, so application-side validation cannot constrain it; the production
  egress requirement is documented under "Gotenberg network isolation" in the
  Readme.
- Deleting a company no longer fails with a raw database error when it has a job
  posting snapshot. `CompanyPosition` owns no inverse collections, so the cascade
  from `Company` deleted positions out from under three uncascaded foreign keys —
  `documents`, `suggestions` and `applications`. Snapshots and suggestions are now
  removed with the company, including the stored files; applications instead
  block the delete with a readable 409 naming how many, matching the guard
  `updateCompany` has always had. Storage cleanup is best-effort, so an object
  already gone cannot make a company undeletable.
- Gotenberg now runs with `--chromium-deny-private-ips`, which refuses a private
  address inside the process that actually connects — so it applies to every
  redirect hop, which `OutboundUrlGuard` structurally cannot reach. It does not
  replace the guard: the guard still covers CGNAT, `198.18.0.0/15`,
  `192.0.0.0/24` and `0.0.0.0/8`, which the flag does not. Applied to the Compose
  stacks and the Azure template alike.
- Calls to Gotenberg have connect and read timeouts. All three call sites built
  their own client with none, so a Gotenberg that accepted a connection and then
  stopped answering held the request open indefinitely.
- `PersonioAdapter` validates the URL it builds. It is the one ATS adapter that
  puts a value taken from the user's URL in the *host* position; its siblings pin
  the host and pass their extracted values as path or query parameters, which
  cannot reach a different address.
- Document upload now verifies the file's actual bytes (PDF `%PDF-`, DOCX
  `PK\x03\x04`) instead of trusting the client's `Content-Type` header, and
  reduces the supplied filename to a safe token (`[A-Za-z0-9._-]`, no path
  segments, max 255) before storing it. The stored MIME type is the document
  type's own, no longer a client-controlled string.
- Downloading a document whose object is missing from the bucket (S3/Garage or
  Azure) no longer surfaces as an unhandled `NoSuchKeyException`/
  `BlobStorageException` and a bodyless 500. Both `StorageService`
  implementations now translate a missing key into the same `{status, error,
  message}` shape every other failure gets, with the original exception kept
  as the cause so it still shows up in the log.
  
## [Project history]

### 2026-09 — Advisor suggestions

- Advisors suggest a position to one of their users; the user accepts or
  declines. Accepting copies the company and the position into the user's own
  catalogue, together with the archived posting PDF, so the suggestion turns
  into something they own rather than a reference to the advisor's data.
- Advisor job import: the posting importer from the user's home page, with the
  advisor's ending — hand the extracted posting straight to one of their users.
- Job posting parser extended; failing tests around the advisor work fixed.

### 2026-08 — Cover letters, posting import, advisor role, public demo

- Cover letter generation in two providers side by side: mail-merge into a
  `.docx` template via docx4j, and a Thymeleaf → HTML → Gotenberg pipeline
  whose DIN 5008 geometry lives on the server and never reaches the frontend.
  The same assembled model renders the PDF and the linearized text preview.
- PDF/UA-1 conformance of the generated letter checked with veraPDF, and its
  DIN zones checked by reading text coordinates back with PDFBox.
- Job posting import: parse a posting from a URL through a local Ollama model,
  with a pasted-text and an uploaded-PDF fallback for boards that refuse the
  server, plus an archived snapshot of the posting filed against the position.
- Advisor role: assigned users, relationships between applicant, advisor and
  reviewer, and a job search against the Adzuna aggregator — off unless the
  operator configures their own key.
- Document sharing: a user grants a reviewer access to individual documents;
  revoking removes it from the reviewer's view while the document stays.
- Company and application overview export.
- Accessibility service and validation work; data tables retextured, given a
  card pattern on narrow screens and fixed dark-mode surfaces.
- A fully static demo build served from seed data on GitHub Pages, with a check
  that asserts the built bundle makes no `/api/` call at all.
- Authentik provisioned from a blueprint as the development identity provider;
  dev data kept in the workspace folder; DevPod and dev-environment docs.
- Login page, logo and mobile layout work.

### 2026-07 — Deployment, CI, i18n

- Runtime internationalisation (English, German, Dutch), account menu, and
  CRUD polish for applications and documents.
- User Guide page, legal pages, and a personalized cover letter template
  download on the user's home page.
- Storage abstraction behind one interface: Garage/S3 for development, Azure
  Blob for the deployed instance.
- Azure Container Apps deployment as a bicep template with OIDC wiring, moving
  from a self-hosted Postgres container to a managed Flexible Server.
- CI: Gradle build plus Angular Karma tests, Dependabot, and a container image
  pushed to GHCR on `main` and `develop`.
- Role mapping made deployment-independent: the identity provider's group names
  are configuration, so an Entra ID group GUID confers a role as readily as an
  Authentik group name.
- Job posting snapshot service; global exception handling with one place that
  maps exceptions to the API's error body.

### 2026-04 — 2026-06 — Domain model and first prototype

- Initial commit, the domain model around companies, positions and
  applications, and the first working build with S3-backed document storage.
- The three roles the application has ever since — applicant, advisor,
  reviewer — as a first prototype, with the navigation that carries them.
