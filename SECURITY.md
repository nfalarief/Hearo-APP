# Hearo AI Security Policy

## Report a vulnerability privately

Open the repository’s [Security tab](https://github.com/nfalarief/Hearo-APP/security). If **Report a vulnerability** is available, use it to send a private report to the maintainers.

If the button is unavailable, use an existing private channel with a project maintainer. If you do not have one, open a [GitHub issue](https://github.com/nfalarief/Hearo-APP/issues/new) asking for a private reporting channel. A message such as “I’d like to report a security issue privately. How can I reach a maintainer?” is enough. Reserve technical details and attachments for the private conversation.

## What to include

- The affected component or directory, such as `mobile/backend/` for the mobile API or `web/backend/` for the web API.
- The branch and commit SHA. Run `git rev-parse HEAD` from your checkout to identify the revision.
- The account role and setup involved, such as a test student account in a local web class.
- What you expected, what you observed, and which data or users could be affected.
- A minimal example using accounts and data you control. Remove credentials and personal information from logs, screenshots, and recordings.

## Scope

| Component | Examples of issues to report |
| --- | --- |
| Flutter app and mobile API | Exposure of access or refresh tokens, unauthorized profile changes, or access to another user’s chat history or learning progress. |
| Web frontend and Laravel API | Access to another class’s materials or quiz results, or access to a student’s records without an approved parent link. |
| BISINDO detection service | Unintended disclosure of camera images submitted for recognition. |
| AI chatbot | Exposure of user prompts or provider credentials, or unauthorized use of a paid model service. |
| Setup and deployment | Exposed database credentials, publicly accessible debug interfaces, or demo accounts active in a public deployment. |

## Protect user data during testing

Use your own test accounts, synthetic messages, sample images, and fictional student records. For a report about parent access, for example, use test parent and student accounts and describe whether the teacher approved the link.

If you encounter someone else’s data unexpectedly, stop the test. Report the affected component and the type of information you saw. Keep the person’s records, camera images, and conversation history out of the report.

## Handle credentials and service access

- Store database credentials, JWT signing secrets, Laravel application keys, and AI provider keys in the relevant server environment. Values bundled into Flutter or exposed through Vite client variables are visible to users.
- Generate fresh secrets for each deployment. Use the documented demo accounts and seeded passwords only in a disposable local environment.
- If a key or token is exposed, revoke or rotate it with its issuer and review its recent use.
- The Android setup guide uses HTTP and USB port forwarding for local development. Use HTTPS for public endpoints and restrict access to databases, debug interfaces, and model services.

Coordinate public disclosure with the maintainers through the private report so affected users can receive remediation guidance.
