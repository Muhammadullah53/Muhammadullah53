![Muhammad Ullah — SharePoint and Power Platform Solution Architect. 6+ years of experience, 3 Microsoft certifications earned and 4 spoken languages.](./overview.svg)

<p align="center">
  <a href="https://www.linkedin.com/in/muhammad-ullah-81b562195/"><strong>LinkedIn ↗</strong></a> &nbsp; · &nbsp;
  <a href="https://github.com/Muhammadullah53?tab=repositories"><strong>Repositories ↗</strong></a> &nbsp; · &nbsp;
  <a href="#selected-work">Selected work</a> &nbsp; · &nbsp;
  <a href="#architecture">Architecture</a> &nbsp; · &nbsp;
  <a href="#advanced-tools">Tools</a> &nbsp; · &nbsp;
  <a href="#microsoft-certifications">Credentials</a>
</p>

I build business applications for banks, government agencies and energy companies across Oman and the Gulf. My focus is on the handoffs between teams, from the first request to the final decision.

## Selected work

![Four project areas: banking applications, SharePoint portals and documents, workflow automation, and reporting and integration.](./selected-work.svg)

<details>
<summary><strong>View project descriptions and technologies</strong></summary>

<table>
<tr>
<td width="50%" valign="top">

**Banking applications**

Built systems for loan requests, complaints and legal cases, with tools for tracking tasks and change requests.

<code>Power Apps</code> <code>SharePoint</code>

</td>
<td width="50%" valign="top">

**Portals and documents**

Developed a public website for a tender board, internal portals and document libraries with role-based access.

<code>SPFx</code> <code>React</code> <code>TypeScript</code>

</td>
</tr>
<tr>
<td width="50%" valign="top">

**Workflow automation**

Built approval flows and notifications for business teams. Connected apps to Dataverse, Teams and SharePoint Online.

<code>Power Automate</code> <code>Dataverse</code>

</td>
<td width="50%" valign="top">

**Reporting and integration**

Developed Power BI dashboards and connected SharePoint to business systems through Microsoft Graph and REST APIs.

<code>Power BI</code> <code>.NET</code> <code>SQL Server</code>

</td>
</tr>
</table>

</details>

## Architecture

Three sample designs for document publishing, procurement and employee self-service.

### 01 · SharePoint document publishing

![SharePoint stores the draft and metadata. Power Automate routes it for approval. An SPFx web part displays approved documents.](./sharepoint.svg)

**How can staff read the current policy while the next version is under review?** I’d enable versioning and content approval in a SharePoint Online library. Readers see the last approved version while authors and reviewers work on the draft.

<details>
<summary><strong>Explore the SharePoint configuration</strong></summary>

- **Document library** — Use a policy content type with an owner, department and review date. Restrict draft visibility to approvers and the author.
- **Power Automate** — Route the submitted version to its reviewer. If the file changes during review, request a fresh decision before publishing it.
- **SPFx and React** — Show policies by department in a web part that reads as the signed-in user. SharePoint permissions control access to the file, including through direct links.

</details>

### 02 · Procurement approvals

**How do you count one purchase request that goes through three reviews?**

![Submit a request in Power Apps and store it in Dataverse. Record each review with Power Automate. Compare review and revision time in Power BI.](./approvals.svg)

I’d keep one request ID and give each revision its own review record. That lets a dashboard count the purchase once and still show where the team spent time.

<details>
<summary><strong>Explore the data model and Power BI measures</strong></summary>

| Table | One row per | Key fields |
| --- | --- | --- |
| Requests | Purchase request | RequestID, Owner, CreatedAt, Status |
| Reviews | Review of a revision | ReviewID, RequestID, Revision, Reviewer, SubmittedAt, DecidedAt, Decision |

A one-to-many relationship links each request to its reviews. Counting distinct request IDs in the reviews table keeps the result scoped to the reviews selected in the report.

```dax
Requests Reviewed =
CALCULATE (
    DISTINCTCOUNT ( Reviews[RequestID] ),
    NOT ISBLANK ( Reviews[DecidedAt] )
)
```

```dax
Completed Reviews =
COUNT ( Reviews[DecidedAt] )
```

For one request with three completed reviews, the measures return **1 request** and **3 reviews**. Time from submission to decision belongs to the reviewer. Time from a request for changes to resubmission belongs to the revision cycle.

</details>

### 03 · Copilot Studio request assistant

![A Copilot Studio agent asks for the request ID. A .NET API checks access. Dataverse returns the status and next step.](./agent.svg)

**“Who needs to act on my request?”** I’d put a Copilot Studio agent in Teams and use a custom connector to call a .NET API. The API would check the signed-in user’s access and return only the fields needed to answer.

<details>
<summary><strong>Explore the response logic</strong></summary>

| Situation | Assistant response |
| --- | --- |
| A review is pending | Give the current stage and the next action. |
| Changes are requested | Show the feedback the requester can access and link to the form. |
| The record is unavailable or access is denied | Offer a support link without disclosing whether the record exists. |

An optional Azure OpenAI step could summarize long reviewer comments. The status and next action would always come from Dataverse.

</details>

## Advanced tools

![Technology stack grouped by Microsoft 365, Power Platform, data and analytics, AI and agents, development, and integration. Full list below.](./technologies.svg)

<details>
<summary><strong>View the full technology list</strong></summary>

| Area | Tools and technologies |
| --- | --- |
| **SharePoint** | SharePoint Online, SharePoint Server 2013–2019, SPFx, React, TypeScript, Nintex |
| **Business applications** | Power Apps (canvas and model-driven), Power Pages, Dataverse, Power Automate, Power BI |
| **AI and agents** | Copilot Studio, Microsoft Copilot, Azure OpenAI, GPT integration |
| **Development** | C#, .NET Core, ASP.NET MVC, JavaScript, SQL Server |
| **Integration** | Microsoft Graph, REST APIs, custom connectors, Teams, Microsoft Lists |
| **Delivery** | Power Platform application lifecycle management (ALM), SharePoint migration and administration |

</details>

## Microsoft certifications

![Microsoft certifications earned in 2024: Power Platform Solution Architect Expert, Power Platform Developer Associate, and Power BI Data Analyst Associate.](./certifications.svg)

<details>
<summary><strong>View certification details</strong></summary>

| Credential earned in 2024 | Level |
| --- | --- |
| Power Platform Solution Architect | **Expert** |
| Power Platform Developer | Associate |
| Power BI Data Analyst | Associate |

</details>

**Languages** &nbsp; English, Pashto and Urdu (fluent) · Arabic (basic)
