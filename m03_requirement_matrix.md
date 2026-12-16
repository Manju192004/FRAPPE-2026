=== Lab 03 requirement matrix (native anchors verified on site) ===
Lab 03 — Requirement Matrix Build (handbook Lab 03)

Positive verification on the current bench (site1.local):
- Recruitment DocTypes present in site DB (checked via MariaDB):
  tabJob Applicant, tabJob Opening, tabInterview, tabInterview Feedback,
  tabJob Offer, tabEmployee Onboarding exist. Employee is ERPNext-owned
  (HRMS extends it). This matches the handbook's native anchors.

Five core rows + three extra use cases (handbook asks for 8 rows total):

1. Lost applicants
   - Requirement: 100% of submissions land as Job Applicant records quickly.
   - Native anchor: published web form -> Job Applicant (verified web_form artifact present in app boot/json).
   - PeopleDesk gap: source analytics (PROPOSAL).

2. No status visibility
   - Requirement: applicant full history viewable in <=2 clicks.
   - Native anchor: Desk list + applicant history.
   - PeopleDesk gap: timeline view (PROPOSAL).

3. Manual emails
   - Requirement: acknowledgement + interview invites sent automatically with delivery evidence.
   - Native anchor: framework email engine (sendmail -> Email Queue).
   - PeopleDesk gap: AI-drafted comms (PROPOSAL).

4. Slow screening
   - Requirement: screen <=8 min/CV.
   - Native anchor: None natively (no AI screening).
   - PeopleDesk gap: AI screening + rubric (PROPOSAL).

5. No funnel data
   - Requirement: weekly stage/source conversion report.
   - Native anchor: native reports/dashboards (partial).
   - PeopleDesk gap: analytics layer (PROPOSAL).

6. Agency inflow (extra)
   - Requirement: capture agency-submitted applicants with source attribution.
   - Native anchor: source/source_name fields on Job Applicant.
   - PeopleDesk gap: agency SLA dashboard (PROPOSAL).

7. Referral programme (extra)
   - Requirement: attribute applicants to referring employees.
   - Native anchor: employee_referral + job_applicant_source (verified fields).
   - PeopleDesk gap: referral rewards workflow (PROPOSAL).

8. Background checks (extra)
   - Requirement: track background check status before offer.
   - Native anchor: notes/custom step on Job Offer/Onboarding (configurable).
   - PeopleDesk gap: automated check tracking + escalation (PROPOSAL).

Note: HRMS version on this bench is 15.64.12 (handbook targets v17 at 39f01f6).
Fields/artifacts verified by presence here; exact field lists should be re-checked
against the installed version's JSON if exact parity is required.
