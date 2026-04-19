# HR Tabelid

Private HR timesheet and payroll workspace for a staff leasing model.

## Included
- project master list,
- employee master list,
- monthly detailed timesheet,
- monthly hour summary,
- gross payroll tables,
- payroll rules,
- payroll settings,
- tax breakdown,
- advances,
- deductions,
- net pay tables,
- executive KPI dashboard,
- invoice and margin summary,
- payroll risk alerts,
- HR agent prompt,
- payroll audit agent prompt,
- diploma demo walkthrough,
- PowerShell generator for future months.

## Main file
- `generate_hr_tables.ps1`

## Create a new month
```powershell
powershell -ExecutionPolicy Bypass -File .\generate_hr_tables.ps1 -TargetMonth 2026-05
```

## Notes
- Client companies are real Estonian businesses.
- Employee names and staffing assignments are fictional demo data.
- Payroll rules in this repository are a demo model and should be verified before real-world use.
