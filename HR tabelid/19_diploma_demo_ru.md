# Diploma Defense Demo

## Project idea
This project demonstrates an HR and payroll system for an Estonian staff leasing company. The system tracks working time, calculates payroll, taxes, net salary, advances, deductions, invoicing, and project margin.

## Suggested demo flow
1. Open 01_projects.csv and explain the staff leasing business model.
2. Open 02_employees.csv and show that the system contains 50 fictional employees in multiple professions.
3. Open 03_timesheet_detailed_2026-04.csv and show daily hour tracking, sick leave, and overtime.
4. Open 11_payroll_taxes_2026-04.csv and explain the split between gross pay, employee taxes, and employer cost.
5. Open 14_payroll_net_2026-04.csv and show the final payable net salary.
6. Open 15_executive_dashboard_2026-04.csv and explain that management can see monthly KPIs in one row.
7. Open 16_invoice_summary_2026-04.csv and show billing, cost, and margin by client project.
8. Open 17_risk_alerts_2026-04.csv and show that the system automatically detects risks such as absences, advances, deductions, overtime, and low margin.
9. Show 06_hr_agent_prompt.md and 18_payroll_audit_agent_prompt.md as two AI agents working on top of the same HR system.

## Value statement
- HR sees timesheets and payroll in one process.
- Management sees KPI, cost, revenue, and margin.
- AI agents help not only with calculations, but also with controls and decision support.
- The system scales to a new month with one PowerShell generator run.

## Live demo questions
- Which employees received an advance this month?
- Which project has the lowest margin and why?
- Which employees had sick leave and how did it affect payroll?
- How much does the company pay as employer cost above gross salary?
- Which payroll risks were detected before month-end close?

## Closing idea
The result is a full cycle system from timesheet to management control, showing how AI can be embedded into HR and payroll workflows.
