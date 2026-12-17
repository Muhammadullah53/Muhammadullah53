# Muhammad Ullah

**SharePoint & Power Platform Solution Architect** · Pakistan

I build business applications for teams in banking, government and energy across Oman and the Gulf. For more than six years, I’ve worked on systems that help people track requests, review documents and decide what happens next.

I use **Power Apps** and **Dataverse** for business records, **SharePoint** for documents and portals, and **Power Automate** for approvals. When a process needs a custom interface or integration, I work with **SPFx**, **React**, **TypeScript** and **.NET**.

## Selected work

| Area | What I built |
| --- | --- |
| Banking | Applications for managing loan requests, complaints and legal cases, plus tools for tracking tasks and change requests. |
| Government | A public website and content management features for a tender board. |
| Enterprise collaboration | SharePoint Online and on-premises portals, custom web parts, document libraries and approval workflows. |
| Reporting and integration | Power BI dashboards and integrations connecting Microsoft 365 with business applications through Microsoft Graph, REST APIs and SQL Server. |

## An approval workflow I would design

A procurement request can come back for revision more than once. Keeping only the latest status makes it hard to explain what happened. I would separate the current request from its decision history.

```mermaid
flowchart TD
    A["Submit request in Power Apps"] --> B["Store request in Dataverse"]
    B --> C{"Review in Power Automate"}
    C -->|Changes requested| D["Log feedback and return to owner"]
    D -->|Resubmit| B
    C -->|Approved| E["Record approval and notify requester"]
    C -->|Rejected| F["Record reason and notify requester"]
```

Each review would record the request ID, revision, reviewer, decision, comments and timestamp. Power BI could then show both total turnaround time and time spent waiting for revisions.

## Microsoft certifications earned in 2024

- Power Platform Solution Architect Expert
- Power Platform Developer Associate
- Power BI Data Analyst Associate

[LinkedIn](https://www.linkedin.com/in/muhammad-ullah-81b562195/) · [Public repositories](https://github.com/Muhammadullah53?tab=repositories)
