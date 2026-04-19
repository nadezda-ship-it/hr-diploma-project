# HR Agent Guide

## Created files
- 01_projects.csv: project and client directory.
- 02_employees.csv: employee master list with 50 fictional workers.
- 03_timesheet_detailed_2026-04.csv: daily tracking by employee and project.
- 04_monthly_summary_2026-04.csv: monthly totals by employee and project.
- 07_payroll_employee_2026-04.csv: gross payroll by employee.
- 08_payroll_project_summary_2026-04.csv: gross payroll totals by project.
- 09_payroll_rules_2026.md: fixed payroll and tax rules used by this workspace.
- 10_payroll_settings_2026-04.csv: employee payroll settings and assumptions.
- 11_payroll_taxes_2026-04.csv: employee and employer tax breakdown.
- 12_payroll_advances_2026-04.csv: salary advance tracking.
- 13_payroll_deductions_2026-04.csv: non-tax payroll deductions.
- 14_payroll_net_2026-04.csv: final net pay and remaining month-end payout.
- 15_executive_dashboard_2026-04.csv: one-line management KPI dashboard.
- 16_invoice_summary_2026-04.csv: client billing, employer cost, and margin by project.
- 17_risk_alerts_2026-04.csv: automated control and exception list for HR/payroll.
- 18_payroll_audit_agent_prompt.md: second AI agent for payroll control and anomaly review.
- 19_diploma_demo_ru.md: suggested diploma defense demo storyline in Russian.

## How the model is set up
- One employee is assigned to one active client project.
- The company provides staff leasing services.
- The daily timesheet stores planned hours, actual hours, overtime, status, shift, and note.
- Gross payroll is separated from taxes, advances, deductions, and net salary.
- Management KPIs, client invoicing, and risk alerts are generated automatically.
- Overtime uses multiplier 1.5.
- Sick leave is unpaid in this demo model.
- Estonian payroll tax assumptions are documented in 09_payroll_rules_2026.md.

## Recommended HR workflow
1. Update the detailed timesheet every day.
2. Change 02_employees.csv first if someone moves to another project.
3. Review 10_payroll_settings_2026-04.csv before payroll close.
4. Use 11_payroll_taxes_2026-04.csv for tax control and employer cost review.
5. Use 12_payroll_advances_2026-04.csv and 13_payroll_deductions_2026-04.csv before final payroll release.
6. Use 14_payroll_net_2026-04.csv to pay the final month-end net salary.
7. Use 15_executive_dashboard_2026-04.csv for management presentation and KPI review.
8. Use 16_invoice_summary_2026-04.csv for invoicing and margin discussion.
9. Use 17_risk_alerts_2026-04.csv as the control list before payroll release.
10. Use 18_payroll_audit_agent_prompt.md for AI-based audit and management questions.
11. Use 01_projects.csv billing rates together with actual hours for invoicing.
12. Create a new month with:
   powershell -ExecutionPolicy Bypass -File .\\generate_hr_tables.ps1 -TargetMonth 2026-05

## Note
Client companies are real Estonian businesses. Employees and assignments are fictional demo data.
