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

1. **Submit in Power Apps.** Save the request in Dataverse and assign a revision number.
2. **Review in Power Automate.** Record the decision against that revision. If the reviewer requests changes, return their comments to the owner and start a new revision on resubmission.
3. **Report in Power BI.** Show time spent in review separately from time spent revising the request.

The key design choice is to keep the same request ID across revisions. That way, a manager can count one purchase request accurately even if it took three rounds of review.

## Microsoft certifications earned in 2024

- Power Platform Solution Architect Expert
- Power Platform Developer Associate
- Power BI Data Analyst Associate

[LinkedIn](https://www.linkedin.com/in/muhammad-ullah-81b562195/) · [Public repositories](https://github.com/Muhammadullah53?tab=repositories)
