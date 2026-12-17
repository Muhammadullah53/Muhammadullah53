![Muhammad Ullah — SharePoint and Power Platform Solution Architect. 6+ years of experience, 3 Microsoft certifications earned and 4 spoken languages.](./overview.svg)

<p align="center">
  <a href="https://www.linkedin.com/in/muhammad-ullah-81b562195/"><strong>LinkedIn ↗</strong></a> &nbsp; · &nbsp;
  <a href="https://github.com/Muhammadullah53?tab=repositories"><strong>Repositories ↗</strong></a> &nbsp; · &nbsp;
  <a href="#selected-work">Selected work</a> &nbsp; · &nbsp;
  <a href="#architecture">Architecture</a> &nbsp; · &nbsp;
  <a href="#advanced-tools">Tools</a> &nbsp; · &nbsp;
  <a href="#microsoft-certifications">Credentials</a> &nbsp; · &nbsp;
  <a href="#languages">Languages</a>
</p>

I build business applications for banks, government agencies and energy companies across Oman and the Gulf. My focus is on the handoffs between teams, from the first request to the final decision.

## Selected work

![Four project areas: banking applications, SharePoint portals and documents, workflow automation, and reporting and integration.](./selected-work.svg)

<details>
<summary><strong>💼  Case study · Who owns the deadline after a transfer?</strong></summary>

![Case C-104 is received Monday at 09:00 and reassigned at 15:00. It remains due Tuesday at 09:00.](./case.svg)

**The design question** · If a complaint changes hands, which team owns the next action, and does the deadline move?

For this example, assume a **24-hour elapsed-time target** with no pauses. At 15:00, the case moves from Customer Service to Operations. Six hours have passed. Operations inherits **18 hours**, even if the transfer happens twice.

| Decision | Implementation | Acceptance test |
| --- | --- | --- |
| Keep one deadline | Store `ReceivedAt` and `DueAt` on the case. A transfer changes only the current owner. | Transfer at 15:00. The due time stays at 09:00 Tuesday. |
| Preserve accountability | Write each handoff to a history table with the previous team, new team, timestamp and reason. | Reconstruct ownership at noon and at 16:00. |
| Avoid duplicate escalations | Use a unique case, deadline and reminder-type key. Recheck status before sending. | Replay the reminder job. A second escalation is not created. |

**What a manager sees** · One open case in the current team’s queue, plus a timeline of how long each team held it. A separate report can group complaints by the team that received them.

*Illustrative case with fictional data. A working-hours target would also need a service calendar, time zone and holiday rules.*

#### What happens when two events arrive at once?

At 08:59 on Tuesday an agent closes C-104 while the escalation worker is checking the queue. A read followed by an unconditional write can send an unnecessary alert.

| Event | Condition for accepting it | Evidence to retain |
| --- | --- | --- |
| Assign a case | The case is open and the submitted row version still matches. | Previous team, new team, reason and event ID |
| Queue an escalation | The deadline has passed, the case is open and no reminder exists for this deadline. | Unique reminder key, due time and case version |
| Close the case | The worker has permission and supplies a resolution. | Resolution, closing team and timestamp |

**Implementation sketch** · Put the state change and its history entry in the same transaction. Write pending notifications to an outbox table. A separate worker claims each pending item, rechecks the case and skips it if the case has closed. Pass the reminder key to a delivery service that supports duplicate detection.

**Recovery test** · Stop the worker just after delivery but before it records success. On restart, reconcile the existing delivery reference before retrying. A unique database row alone cannot guarantee that an external email is sent only once.

</details>

## Architecture

Three sample designs for document publishing, procurement and employee self-service.

### 01 · SharePoint document publishing

![SharePoint stores the draft and metadata. Power Automate routes it for approval. An SPFx web part displays approved documents.](./sharepoint.svg)

**How can staff read the current policy while the next version is under review?** I’d enable versioning and content approval in a SharePoint Online library. Readers see the last approved version while authors and reviewers work on the draft.

<details>
<summary><strong>📄  Version control · What if the draft changes mid-approval?</strong></summary>

![Readers see version 2.0 while an approval for draft 2.1 is outstanding and the author creates 2.2.](./publishing.svg)

**Failure to prevent** · A reviewer opens draft 2.1 on Monday. The author changes a policy limit on Tuesday. The reviewer clicks Approve in Monday’s email.

1. **Capture the submission.** Store the file identifier, version label and ETag (SharePoint’s change marker) with the approval request. Give the reviewer access to the submitted version.
2. **Check the response.** Compare the current file with the saved submission. If the ETag changed, mark the decision as superseded and route the new version for review.
3. **Guard the final write.** Pass the submitted ETag to the content approval action. Treat a version conflict as a new review. Never retry an old decision using a fresh ETag.

| Test | Expected result |
| --- | --- |
| Reviewer approves 2.1 after 2.2 exists | The published policy remains 2.0. The reviewer receives a fresh request for 2.2. |
| Reader follows a direct link to a restricted draft | Library permissions and draft visibility still apply outside the SPFx portal. |
| Reviewer approves the unchanged current draft | The flow records the reviewer, decision and published version before notifying readers. |

[Microsoft Learn · SharePoint document approval](https://learn.microsoft.com/en-us/sharepoint/dev/business-apps/power-automate/guidance/require-doc-approval)

#### Separate editorial state from reader access

| Actor | Published policy | Draft under review | Approval action |
| --- | --- | --- | --- |
| Employee | Read | Hidden | None |
| Assigned author | Read | Edit own draft | Submit |
| Designated reviewer | Read | Read submitted version | Approve or return |
| Publishing process | Read | Compare submitted version | Apply the recorded decision |

This is the intended access model. Test it with separate accounts and direct file URLs. If policy requires independent review, check that the author and approver differ before recording an approval.

**Diagnostic example** · Record `DocumentID`, `SubmittedVersion`, `ObservedVersion`, `ApprovalID`, `Decision` and `RecordedAtUtc`. A stale response becomes a visible **Superseded** event. A transient connector failure remains **Pending** for reconciliation. Those two outcomes need different recovery actions.

</details>

### 02 · Procurement approvals

**How do you count one purchase request that goes through three reviews?**

![Submit a request in Power Apps and store it in Dataverse. Record each review with Power Automate. Compare review and revision time in Power BI.](./approvals.svg)

I’d keep one request ID and give each revision its own review record. That lets a dashboard count the purchase once and still show where the team spent time.

<details>
<summary><strong>📊  Power BI · Trace the numbers and inspect the DAX</strong></summary>

![A nine-hour request includes six hours of review and three hours of revisions.](./metrics.svg)

**Sample data** · PR-042 goes through three sequential reviews on the same day. The report needs to separate time spent with reviewers from time spent making changes.

| Revision | Submitted | Decided | Decision | Review time |
| --- | --- | --- | --- | ---: |
| 1 | 09:00 | 11:00 | Changes requested | 2 h |
| 2 | 12:00 | 13:00 | Changes requested | 1 h |
| 3 | 15:00 | 18:00 | Approved | 3 h |

**Model** · One row per purchase in `Requests`. One row per review in `Reviews`, with a unique `ReviewID`. Connect `Requests[RequestID]` to `Reviews[RequestID]` with a one-to-many relationship. Require a nonblank request ID and reject negative durations during import.

Create these measures separately in Power BI.

```dax
Requests Reviewed =
CALCULATE (
    DISTINCTCOUNT ( Reviews[RequestID] ),
    KEEPFILTERS ( NOT ISBLANK ( Reviews[DecidedAt] ) )
)
```

```dax
Completed Reviews =
COUNTROWS (
    FILTER ( Reviews, NOT ISBLANK ( Reviews[DecidedAt] ) )
)
```

```dax
Review Hours =
SUMX (
    FILTER (
        Reviews,
        NOT ISBLANK ( Reviews[SubmittedAt] )
            && NOT ISBLANK ( Reviews[DecidedAt] )
    ),
    24 * ( Reviews[DecidedAt] - Reviews[SubmittedAt] )
)
```

**Sanity check** · The unfiltered sample returns **1 request, 3 reviews and 6 review hours**. Filtering to Approved returns **1 request, 1 review and 3 hours**. The gaps from 11:00 to 12:00 and 13:00 to 15:00 account for the other three hours.

**Boundary condition** · Parallel reviews can overlap. For elapsed time, merge overlapping intervals before summing. A simple sum measures combined reviewer time.

#### Parallel reviews change the calculation

**[Open the runnable SQL example](./review-intervals.sql)** · The file creates synthetic rows within a single query and includes expected results. Tested with SQLite.

| Request | Review effort | Time under review | Gap | What the test catches |
| --- | ---: | ---: | ---: | --- |
| PR-042 | 360 min | 360 min | 180 min | Sequential reviews with two revisions |
| PR-043 | 330 min | 240 min | 0 min | Overlapping and nested reviews |
| PR-044 | 120 min | 120 min | 0 min | Adjacent reviews, one open record and one reversed interval |
| PR-045 | — | — | — | An open request with no completed reviews |

**Why a running maximum matters** · Suppose three reviews run from 09:00–12:00, 09:30–10:00 and 11:00–13:00. Looking only at the preceding row creates a fictitious gap at 10:00. The furthest end time already reached is 12:00, so the third review adds only 60 minutes of coverage.

Keep open and invalid counts visible. Use gaps to identify time outside completed reviews. Attribute a gap to someone only when the event log identifies the owner.

</details>

### 03 · Copilot Studio request assistant

![A Copilot Studio agent asks for the request ID. A .NET API checks access. Dataverse returns the status and next step.](./agent.svg)

**“Who needs to act on my request?”** I’d put a Copilot Studio agent in Teams and use a custom connector to call a .NET API. The API would check the signed-in user’s access and return only the fields needed to answer.

<details>
<summary><strong>🛡️  API design · Test permissions and failure cases</strong></summary>

![The assistant checks the caller’s access to PR-042 and returns only permitted fields.](./assistant.svg)

**Design rule** · The request number identifies the record. The signed-in user determines what the assistant may disclose.

Use a connector authenticated as the person asking the question. The API validates the caller, checks access to that request and returns a small set of permitted fields. The agent never needs the full case history.

**Example response for an authorized requester**

```json
{
  "requestId": "PR-042",
  "status": "ChangesRequested",
  "nextActor": "Requester",
  "nextAction": "Attach the revised quotation"
}
```

**What the user sees** · “PR-042 needs your input. Attach the revised quotation and resubmit it for review.”

| Test case | Expected behavior |
| --- | --- |
| A colleague enters the same ID without access | Return the same neutral message used for an unknown ID. Omit names, amounts and status. |
| The lookup times out | Say the current status could not be retrieved. Offer a retry and a support reference. |
| A comment asks the agent to reveal another record | Treat the comment as text. Keep record selection and permissions in the API. |
| The user asks the agent to approve the request | Explain that this tool is read-only and direct the user to the approval application. |

[Microsoft Learn · Copilot Studio tool authentication](https://learn.microsoft.com/microsoft-copilot-studio/configure-enduser-authentication)

#### Decide whether to retry, stop or hand off

| API outcome | Agent behavior | Operational signal |
| --- | --- | --- |
| Success | Present the permitted fields and the time of the lookup. | Response time and correlation ID |
| Session expired | Ask the caller to sign in again. | Authentication failure count |
| Access denied or unknown record | Give the same user-facing response for both. | Distinct reason codes in restricted logs |
| Throttled | Respect the server’s retry delay when it fits the conversation timeout. | Retry count and delay |
| Service unavailable | Stop after the retry budget and offer a support reference. | Dependency failure and correlation ID |

**Acceptance test** · Start a conversation as the requester, revoke access, then ask the same question again. Recheck permissions on the second lookup. A previously successful response must never serve as an authorization decision.

**AI boundary** · Keep permissions, status and action selection in application logic. A language model can summarize permitted text, but a summary cannot grant access or change a record.

</details>

## Advanced tools

![Technology stack grouped by Microsoft 365, Power Platform, data and analytics, AI and agents, development, and integration. Platform selection guide below.](./technologies.svg)

<details>
<summary><strong>⚙️  Decision guide · Compare platforms and plan a release</strong></summary>

![Example architecture with documents in SharePoint, cases in Dataverse and source ERP records in SQL Server.](./decisions.svg)

**Design brief** · A procurement team needs to manage supplier cases, store quotations and check supplier information in an existing ERP. Which system should own each record?

| Decision | Starting point | When I’d change it |
| --- | --- | --- |
| Case tracking | Use Microsoft Lists for a straightforward team register. | Choose Dataverse when cases have related reviews, multiple teams and different access rules. |
| Application interface | Use a model-driven app for case queues, related records and search. | Use a canvas app for a guided inspection or mobile capture. Evaluate Power Pages for external suppliers. |
| Files | Use SharePoint for quotations, versions and metadata. Save the document identifier against the case. | If file access must follow a case assignment, design and test the permission changes in both systems. |
| Integration | Use a standard connector where it covers the operation. | Put shared business rules in a C#/.NET API and expose a stable contract through a custom connector. |
| Reporting | Read supplier data from the existing ERP through an approved interface. | Use a dated snapshot when the report must reproduce the supplier details at approval time. |

**Release checklist**

- Package app and flow changes in a solution. Set environment variables and connection references for each target environment.
- Deploy to test with a managed solution. Run the same transaction as a requester, reviewer and unrelated user.
- Reconcile case counts and document links before release. Test a recovery plan for both application changes and migrated data.

**Additional experience** · SharePoint Server 2013–2019, Nintex workflows, ASP.NET MVC, JavaScript and SharePoint migrations.

#### Migration rehearsal and release decisions

Consider a SharePoint Server workflow moving from Nintex to Power Automate. The difficult part is preserving in-flight decisions while the new process starts.

| Stage | Evidence required | Stop condition |
| --- | --- | --- |
| Inventory | Source IDs, workflow owners, open tasks, permissions and dependencies | An active workflow has no accountable owner. |
| Rehearsal | Source-to-target ID map, attachment counts, sample file checksums and role tests | A restricted file can be opened by an unrelated user. |
| Cutover | A record of which engine owns each open task and the last synchronized change | Both engines can notify an approver for the same task. |
| Recovery | A tested way to pause new processing and reconcile writes made after cutover | The team cannot identify which decisions would be lost. |

**Rollback rule** · Keep the original system readable during reconciliation. If users have already approved items in the new system, preserve those decisions and resolve conflicts before reopening the old workflow.

</details>

## Microsoft certifications

**Certification history** · These three credentials were earned in 2024 and expired in 2025. Select a title below to open my individual Microsoft Learn record.

![Microsoft certifications earned in 2024: Power Platform Solution Architect Expert, Power Platform Developer Associate, and Power BI Data Analyst Associate.](./certifications.svg)

| Microsoft Learn credential record | Earned | Expired |
| --- | --- | --- |
| [Power Platform Solution Architect Expert](https://learn.microsoft.com/en-us/users/muhammadullah-7163/credentials/497efc8441cc5863) | March 8, 2024 | March 9, 2025 |
| [Power Platform Developer Associate](https://learn.microsoft.com/en-us/users/muhammadullah-7163/credentials/d33fda9f8ee1d906) | February 16, 2024 | February 17, 2025 |
| [Power BI Data Analyst Associate](https://learn.microsoft.com/en-us/users/muhammadullah-7163/credentials/fa99cef389a9521e) | January 26, 2024 | January 27, 2025 |

<details>
<summary><strong>🎓  Applied skills · See three deliverables for one client brief</strong></summary>

![Solution architecture defines boundaries, development connects systems and analytics validates measures.](./credentials.svg)

**One scenario, three perspectives** · A purchasing team wants to reduce delays. Before choosing a tool, I’d agree on what the team needs to decide and what evidence would support that decision.

| Microsoft credential | Question I would ask | Deliverable |
| --- | --- | --- |
| [Power Platform Solution Architect Expert](https://learn.microsoft.com/en-us/credentials/certifications/power-platform-solution-architect-expert/) | Who owns the request, its attachments and the supplier record? | A system ownership map and access matrix for requester, reviewer and administrator. |
| [Power Platform Developer Associate](https://learn.microsoft.com/en-us/credentials/certifications/power-platform-developer-associate/) | What happens if a flow retries after the purchase was already created? | An API contract with a unique submission key and a test that proves a retry returns the original purchase ID. |
| [Power BI Data Analyst Associate](https://learn.microsoft.com/en-us/credentials/certifications/power-bi-data-analyst-associate/) | Are delays caused by review queues or repeated revisions? | A measure definition sheet with sample rows, expected totals and tests for open requests. |

**Reference guide** · The links in this table describe the Microsoft certification programs. My individual records are linked above.

#### How the disciplines fit together

| Decision | Implementation detail | Acceptance criterion |
| --- | --- | --- |
| Separate supplier ownership from purchasing | The ERP owns the supplier ID. Dataverse stores a reference and the approved quotation version. | A supplier name change leaves the historical approval traceable. |
| Handle a repeated submission | Save a unique submission key and a fingerprint of the request. A retry with the same content returns the original ID. | A reused key with different content is rejected for review. |
| Report approval performance | Keep the purchase, revision and individual review at separate levels of detail. | Adding a parallel reviewer increases effort without inflating the purchase count. |

**Areas assessed by Microsoft** · The architecture credential covers requirements, solution design and implementation. The development credential covers technical design, app extensions and integrations. The analytics credential covers data preparation, modeling, visualization and Power BI security.

</details>

## Languages

![English, Pashto and Urdu — fluent. Arabic — basic.](https://github.com/Muhammadullah53/Muhammadullah53/raw/fe70654a12c5a6d6c04eb24d8868b47b62037c9d/languages.svg)
