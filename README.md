![Muhammad Ullah — SharePoint and Power Platform Solution Architect. 6+ years of experience, 3 Microsoft certifications earned and 4 spoken languages.](./overview.svg)

<p align="center">
  <a href="https://www.linkedin.com/in/muhammad-ullah-81b562195/"><strong>LinkedIn ↗</strong></a> &nbsp; · &nbsp;
  <a href="https://github.com/Muhammadullah53?tab=repositories"><strong>Repositories ↗</strong></a> &nbsp; · &nbsp;
  <a href="#selected-work">Selected work</a> &nbsp; · &nbsp;
  <a href="#architecture-example">Architecture</a> &nbsp; · &nbsp;
  <a href="#microsoft-certifications">Credentials</a>
</p>

I build business applications for banks, government agencies and energy companies across Oman and the Gulf. My focus is on the handoffs between teams, from the first request to the final decision.

## Selected work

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

## Architecture example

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

## Microsoft certifications

| Credential earned in 2024 | Level |
| --- | --- |
| Power Platform Solution Architect | **Expert** |
| Power Platform Developer | Associate |
| Power BI Data Analyst | Associate |

**Languages** &nbsp; English, Pashto and Urdu (fluent) · Arabic (basic)
