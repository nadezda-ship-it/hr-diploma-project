# Payroll Rules 2026

## Scope
- Country model: Estonia.
- Rule set date used in this workspace: 2026-04-16.
- These files are a demo payroll model for fictional employees.

## Official payroll tax rates used
- Withheld income tax: 22%.
- Employee unemployment insurance premium: 1.6%.
- Employer unemployment insurance premium: 0.8%.
- Social tax: 33%.
- Standard monthly basic exemption used in this demo: 700.00 EUR when the employee has filed an application.
- Mandatory funded pension contribution options used in this demo: 0%, 2%, 4%, or 6%, depending on employee settings.
- Minimum monthly social tax base used in this demo: 886.00 EUR.

## Company payroll policy used in this demo
- Overtime is paid with multiplier 1.5.
- Sick leave is treated as unpaid in this demo model.
- Salary advance is optional and, when enabled, is 25% of the employee's gross monthly pay preview.
- Other deductions are company-policy demo deductions and must be reviewed for legal basis before real use.

## Calculation sequence
1. Gross regular pay = Regular hours x Hourly pay.
2. Gross overtime pay = Overtime hours x Hourly pay x Overtime multiplier.
3. Gross total pay = Gross regular pay + Gross overtime pay.
4. Employee unemployment = Gross total pay x 1.6%.
5. Funded pension = Gross total pay x employee funded pension rate.
6. Income tax base = Gross total pay - employee unemployment - funded pension - basic exemption used.
7. Withheld income tax = Income tax base x 22%, but not below zero.
8. Net pay total = Gross total pay - employee taxes - other deductions.
9. Month-end net pay = Net pay total - advance already paid.

## Official source links reviewed on 2026-04-16
- Estonian Tax and Customs Board tax information: https://www.emta.ee/en
- Mandatory funded pension contribution information: https://www.emta.ee/en/private-client/taxes-and-payment/payment-options/contribution-mandatory-funded-pension
- Unemployment insurance information: https://www.tootukassa.ee/en

## Important note
Do not use this file as legal or tax advice without verifying your exact employment and tax setup.
