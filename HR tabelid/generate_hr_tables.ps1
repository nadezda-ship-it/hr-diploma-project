[CmdletBinding()]
param(
    [string]$TargetMonth = "2026-04"
)

$ErrorActionPreference = "Stop"

$workspace = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectsPath = Join-Path $workspace "01_projects.csv"
$employeesPath = Join-Path $workspace "02_employees.csv"
$timesheetPath = Join-Path $workspace ("03_timesheet_detailed_{0}.csv" -f $TargetMonth)
$summaryPath = Join-Path $workspace ("04_monthly_summary_{0}.csv" -f $TargetMonth)
$payrollEmployeePath = Join-Path $workspace ("07_payroll_employee_{0}.csv" -f $TargetMonth)
$payrollProjectPath = Join-Path $workspace ("08_payroll_project_summary_{0}.csv" -f $TargetMonth)
$payrollRulesPath = Join-Path $workspace "09_payroll_rules_2026.md"
$payrollSettingsPath = Join-Path $workspace ("10_payroll_settings_{0}.csv" -f $TargetMonth)
$payrollTaxesPath = Join-Path $workspace ("11_payroll_taxes_{0}.csv" -f $TargetMonth)
$payrollAdvancesPath = Join-Path $workspace ("12_payroll_advances_{0}.csv" -f $TargetMonth)
$payrollDeductionsPath = Join-Path $workspace ("13_payroll_deductions_{0}.csv" -f $TargetMonth)
$payrollNetPath = Join-Path $workspace ("14_payroll_net_{0}.csv" -f $TargetMonth)
$executiveDashboardPath = Join-Path $workspace ("15_executive_dashboard_{0}.csv" -f $TargetMonth)
$invoiceSummaryPath = Join-Path $workspace ("16_invoice_summary_{0}.csv" -f $TargetMonth)
$riskAlertsPath = Join-Path $workspace ("17_risk_alerts_{0}.csv" -f $TargetMonth)
$guidePath = Join-Path $workspace "05_hr_agent_guide.md"
$promptPath = Join-Path $workspace "06_hr_agent_prompt.md"
$auditPromptPath = Join-Path $workspace "18_payroll_audit_agent_prompt.md"
$defenseDemoPath = Join-Path $workspace "19_diploma_demo_ru.md"
$overtimeMultiplier = [decimal]1.5
$withheldIncomeTaxRate = [decimal]0.22
$employeeUnemploymentRate = [decimal]0.016
$employerUnemploymentRate = [decimal]0.008
$socialTaxRate = [decimal]0.33
$defaultBasicExemption = [decimal]700
$minimumSocialTaxBase = [decimal]886

$projectCatalog = @(
    [pscustomobject]@{
        Project_ID = "PRJ001"
        Project_Name = "BLRT Welding Team"
        Client_Company = "BLRT Grupp AS"
        City = "Tallinn"
        Profession = "Welder"
        Work_Type = "Metal structure welding and repair support"
        Client_Supervisor = "Mati Kallas"
        Billing_Rate_EUR = 21
        Status = "Active"
    }
    [pscustomobject]@{
        Project_ID = "PRJ002"
        Project_Name = "AQ Assembly Line"
        Client_Company = "AQ Components Kodara OU"
        City = "Tartu"
        Profession = "Assembler"
        Work_Type = "Industrial component assembly"
        Client_Supervisor = "Priit Tamm"
        Billing_Rate_EUR = 19
        Status = "Active"
    }
    [pscustomobject]@{
        Project_ID = "PRJ003"
        Project_Name = "Barrus Wood Unit"
        Client_Company = "Barrus AS"
        City = "Voru"
        Profession = "Woodworker"
        Work_Type = "Wood processing and furniture part preparation"
        Client_Supervisor = "Aivar Saar"
        Billing_Rate_EUR = 18
        Status = "Active"
    }
    [pscustomobject]@{
        Project_ID = "PRJ004"
        Project_Name = "Tallink Cleaning Crew"
        Client_Company = "Tallink Hotels AS"
        City = "Tallinn"
        Profession = "Cleaner"
        Work_Type = "Hotel room and public area cleaning"
        Client_Supervisor = "Katri Oja"
        Billing_Rate_EUR = 14
        Status = "Active"
    }
    [pscustomobject]@{
        Project_ID = "PRJ005"
        Project_Name = "Kaubamaja Retail Staff"
        Client_Company = "Tallinna Kaubamaja AS"
        City = "Tallinn"
        Profession = "Salesperson"
        Work_Type = "Customer service and sales floor support"
        Client_Supervisor = "Liis Kask"
        Billing_Rate_EUR = 16
        Status = "Active"
    }
)

$employeeSeed = @(
    @{ Name = "Ivan Petrov"; Profession = "Welder"; Project_ID = "PRJ001"; Hourly_Pay_EUR = 11.5 },
    @{ Name = "Sergei Orlov"; Profession = "Welder"; Project_ID = "PRJ001"; Hourly_Pay_EUR = 11.5 },
    @{ Name = "Denis Sokolov"; Profession = "Welder"; Project_ID = "PRJ001"; Hourly_Pay_EUR = 11.8 },
    @{ Name = "Andrei Volkov"; Profession = "Welder"; Project_ID = "PRJ001"; Hourly_Pay_EUR = 11.7 },
    @{ Name = "Maksim Lebedev"; Profession = "Welder"; Project_ID = "PRJ001"; Hourly_Pay_EUR = 11.6 },
    @{ Name = "Pavel Smirnov"; Profession = "Welder"; Project_ID = "PRJ001"; Hourly_Pay_EUR = 11.4 },
    @{ Name = "Artem Kozlov"; Profession = "Welder"; Project_ID = "PRJ001"; Hourly_Pay_EUR = 11.5 },
    @{ Name = "Nikita Vinogradov"; Profession = "Welder"; Project_ID = "PRJ001"; Hourly_Pay_EUR = 11.9 },
    @{ Name = "Roman Egorov"; Profession = "Welder"; Project_ID = "PRJ001"; Hourly_Pay_EUR = 11.6 },
    @{ Name = "Kirill Fedorov"; Profession = "Welder"; Project_ID = "PRJ001"; Hourly_Pay_EUR = 11.7 },
    @{ Name = "Aleksei Morozov"; Profession = "Assembler"; Project_ID = "PRJ002"; Hourly_Pay_EUR = 10.2 },
    @{ Name = "Dmitri Belov"; Profession = "Assembler"; Project_ID = "PRJ002"; Hourly_Pay_EUR = 10.3 },
    @{ Name = "Ilya Nikulin"; Profession = "Assembler"; Project_ID = "PRJ002"; Hourly_Pay_EUR = 10.4 },
    @{ Name = "Oleg Zaitsev"; Profession = "Assembler"; Project_ID = "PRJ002"; Hourly_Pay_EUR = 10.2 },
    @{ Name = "Viktor Sorokin"; Profession = "Assembler"; Project_ID = "PRJ002"; Hourly_Pay_EUR = 10.5 },
    @{ Name = "Egor Kiselev"; Profession = "Assembler"; Project_ID = "PRJ002"; Hourly_Pay_EUR = 10.4 },
    @{ Name = "Anton Gromov"; Profession = "Assembler"; Project_ID = "PRJ002"; Hourly_Pay_EUR = 10.1 },
    @{ Name = "Vladislav Novikov"; Profession = "Assembler"; Project_ID = "PRJ002"; Hourly_Pay_EUR = 10.3 },
    @{ Name = "Timur Abramov"; Profession = "Assembler"; Project_ID = "PRJ002"; Hourly_Pay_EUR = 10.2 },
    @{ Name = "Stanislav Mironov"; Profession = "Assembler"; Project_ID = "PRJ002"; Hourly_Pay_EUR = 10.5 },
    @{ Name = "Martin Saar"; Profession = "Woodworker"; Project_ID = "PRJ003"; Hourly_Pay_EUR = 10.0 },
    @{ Name = "Rasmus Tamm"; Profession = "Woodworker"; Project_ID = "PRJ003"; Hourly_Pay_EUR = 10.1 },
    @{ Name = "Karl Parn"; Profession = "Woodworker"; Project_ID = "PRJ003"; Hourly_Pay_EUR = 10.2 },
    @{ Name = "Jaan Vaher"; Profession = "Woodworker"; Project_ID = "PRJ003"; Hourly_Pay_EUR = 10.0 },
    @{ Name = "Kristo Kask"; Profession = "Woodworker"; Project_ID = "PRJ003"; Hourly_Pay_EUR = 10.1 },
    @{ Name = "Henri Rebane"; Profession = "Woodworker"; Project_ID = "PRJ003"; Hourly_Pay_EUR = 10.0 },
    @{ Name = "Oliver Laan"; Profession = "Woodworker"; Project_ID = "PRJ003"; Hourly_Pay_EUR = 10.3 },
    @{ Name = "Markus Oja"; Profession = "Woodworker"; Project_ID = "PRJ003"; Hourly_Pay_EUR = 10.2 },
    @{ Name = "Sander Lepp"; Profession = "Woodworker"; Project_ID = "PRJ003"; Hourly_Pay_EUR = 10.1 },
    @{ Name = "Taavi Ilves"; Profession = "Woodworker"; Project_ID = "PRJ003"; Hourly_Pay_EUR = 10.0 },
    @{ Name = "Elena Volkova"; Profession = "Cleaner"; Project_ID = "PRJ004"; Hourly_Pay_EUR = 7.5 },
    @{ Name = "Marina Petrova"; Profession = "Cleaner"; Project_ID = "PRJ004"; Hourly_Pay_EUR = 7.6 },
    @{ Name = "Olga Romanova"; Profession = "Cleaner"; Project_ID = "PRJ004"; Hourly_Pay_EUR = 7.4 },
    @{ Name = "Svetlana Egorova"; Profession = "Cleaner"; Project_ID = "PRJ004"; Hourly_Pay_EUR = 7.5 },
    @{ Name = "Tatiana Belina"; Profession = "Cleaner"; Project_ID = "PRJ004"; Hourly_Pay_EUR = 7.7 },
    @{ Name = "Irina Sidorova"; Profession = "Cleaner"; Project_ID = "PRJ004"; Hourly_Pay_EUR = 7.5 },
    @{ Name = "Anna Voronina"; Profession = "Cleaner"; Project_ID = "PRJ004"; Hourly_Pay_EUR = 7.6 },
    @{ Name = "Natalia Klimova"; Profession = "Cleaner"; Project_ID = "PRJ004"; Hourly_Pay_EUR = 7.4 },
    @{ Name = "Ekaterina Zvereva"; Profession = "Cleaner"; Project_ID = "PRJ004"; Hourly_Pay_EUR = 7.6 },
    @{ Name = "Galina Orlova"; Profession = "Cleaner"; Project_ID = "PRJ004"; Hourly_Pay_EUR = 7.5 },
    @{ Name = "Kristina Magi"; Profession = "Salesperson"; Project_ID = "PRJ005"; Hourly_Pay_EUR = 8.4 },
    @{ Name = "Laura Kivisild"; Profession = "Salesperson"; Project_ID = "PRJ005"; Hourly_Pay_EUR = 8.5 },
    @{ Name = "Alina Smirnova"; Profession = "Salesperson"; Project_ID = "PRJ005"; Hourly_Pay_EUR = 8.6 },
    @{ Name = "Diana Kuzmina"; Profession = "Salesperson"; Project_ID = "PRJ005"; Hourly_Pay_EUR = 8.3 },
    @{ Name = "Veronika Sild"; Profession = "Salesperson"; Project_ID = "PRJ005"; Hourly_Pay_EUR = 8.5 },
    @{ Name = "Polina Melnik"; Profession = "Salesperson"; Project_ID = "PRJ005"; Hourly_Pay_EUR = 8.4 },
    @{ Name = "Maria Joe"; Profession = "Salesperson"; Project_ID = "PRJ005"; Hourly_Pay_EUR = 8.6 },
    @{ Name = "Elina Teder"; Profession = "Salesperson"; Project_ID = "PRJ005"; Hourly_Pay_EUR = 8.4 },
    @{ Name = "Karina Bondar"; Profession = "Salesperson"; Project_ID = "PRJ005"; Hourly_Pay_EUR = 8.5 },
    @{ Name = "Sofia Lipp"; Profession = "Salesperson"; Project_ID = "PRJ005"; Hourly_Pay_EUR = 8.3 }
)

$projectMap = @{}
foreach ($project in $projectCatalog) {
    $projectMap[$project.Project_ID] = $project
}

$employees = for ($i = 0; $i -lt $employeeSeed.Count; $i++) {
    $seed = $employeeSeed[$i]
    $project = $projectMap[$seed.Project_ID]

    [pscustomobject]@{
        Employee_ID = ("EMP{0:D3}" -f ($i + 1))
        Full_Name = $seed.Name
        Profession = $seed.Profession
        Project_ID = $seed.Project_ID
        Project_Name = $project.Project_Name
        Client_Company = $project.Client_Company
        City = $project.City
        Hourly_Pay_EUR = "{0:N2}" -f [decimal]$seed.Hourly_Pay_EUR
        Employment_Type = "Staff Leasing"
        Status = "Active"
        Start_Date = "2026-04-01"
    }
}

$employeePayMap = @{}
foreach ($employee in $employees) {
    $employeePayMap[$employee.Employee_ID] = [decimal]($employee.Hourly_Pay_EUR.Replace(',', '.'))
}

try {
    $monthStart = [datetime]::ParseExact("$TargetMonth-01", "yyyy-MM-dd", $null)
}
catch {
    throw "TargetMonth must use yyyy-MM format, for example 2026-04."
}

$monthEnd = $monthStart.AddMonths(1).AddDays(-1)
$workdays = @()
for ($day = $monthStart; $day -le $monthEnd; $day = $day.AddDays(1)) {
    if ($day.DayOfWeek -notin @([System.DayOfWeek]::Saturday, [System.DayOfWeek]::Sunday)) {
        $workdays += $day
    }
}

$detailedRows = foreach ($employee in $employees) {
    $project = $projectMap[$employee.Project_ID]
    $employeeIndex = [int]$employee.Employee_ID.Replace("EMP", "")

    foreach ($workday in $workdays) {
        $plannedHours = 8
        $actualHours = 8
        $overtimeHours = 0
        $status = "Work"
        $shift = "Day"
        $note = ""

        if ($workday.Day -eq 15 -and (($employeeIndex - 1) % 9 -eq 0)) {
            $actualHours = 0
            $status = "Sick Leave"
            $shift = "-"
            $note = "Sick leave"
        }
        elseif ($workday.Day % 7 -eq 0 -and $employee.Profession -in @("Welder", "Assembler", "Woodworker")) {
            $actualHours = 10
            $overtimeHours = 2
            $note = "Overtime for production demand"
        }
        elseif ($workday.Day -eq 8 -and $employee.Profession -eq "Cleaner") {
            $actualHours = 7
            $note = "Short shift"
        }
        elseif ($workday.Day -eq 22 -and $employee.Profession -eq "Salesperson") {
            $actualHours = 6
            $note = "Inventory and short shift"
        }

        [pscustomobject]@{
            Date = $workday.ToString("yyyy-MM-dd")
            Employee_ID = $employee.Employee_ID
            Full_Name = $employee.Full_Name
            Profession = $employee.Profession
            Project_ID = $employee.Project_ID
            Project_Name = $employee.Project_Name
            Client_Company = $project.Client_Company
            City = $project.City
            Planned_Hours = $plannedHours
            Actual_Hours = $actualHours
            Overtime_Hours = $overtimeHours
            Status = $status
            Shift = $shift
            Note = $note
        }
    }
}

$summaryRows = $detailedRows |
    Group-Object Employee_ID, Project_ID |
    ForEach-Object {
        $groupRows = $_.Group
        $firstRow = $groupRows[0]

        [pscustomobject]@{
            Employee_ID = $firstRow.Employee_ID
            Full_Name = $firstRow.Full_Name
            Profession = $firstRow.Profession
            Project_ID = $firstRow.Project_ID
            Project_Name = $firstRow.Project_Name
            Client_Company = $firstRow.Client_Company
            Planned_Hours_Total = ($groupRows | Measure-Object -Property Planned_Hours -Sum).Sum
            Actual_Hours_Total = ($groupRows | Measure-Object -Property Actual_Hours -Sum).Sum
            Overtime_Hours_Total = ($groupRows | Measure-Object -Property Overtime_Hours -Sum).Sum
            Sick_Days = @($groupRows | Where-Object { $_.Status -eq "Sick Leave" }).Count
        }
    } |
    Sort-Object Employee_ID

$payrollSettingRows = $summaryRows |
    ForEach-Object {
        $employeeIndex = [int]$_.Employee_ID.Replace("EMP", "")
        $hourlyPay = $employeePayMap[$_.Employee_ID]
        $actualHours = [decimal]$_.Actual_Hours_Total
        $overtimeHours = [decimal]$_.Overtime_Hours_Total
        $regularHours = $actualHours - $overtimeHours
        $grossRegularPreview = [math]::Round($regularHours * $hourlyPay, 2)
        $grossOvertimePreview = [math]::Round($overtimeHours * $hourlyPay * $overtimeMultiplier, 2)
        $grossTotalPreview = [math]::Round($grossRegularPreview + $grossOvertimePreview, 2)

        $applyBasicExemption = if (($employeeIndex % 7) -eq 0) { "No" } else { "Yes" }
        $basicExemption = if ($applyBasicExemption -eq "Yes") { $defaultBasicExemption } else { [decimal]0 }

        $fundedPensionRate = switch ($employeeIndex % 10) {
            1 { [decimal]0 }
            2 { [decimal]0 }
            3 { [decimal]2 }
            4 { [decimal]2 }
            5 { [decimal]2 }
            6 { [decimal]2 }
            7 { [decimal]4 }
            8 { [decimal]4 }
            default { [decimal]6 }
        }

        $fundedPensionStatus = if ($fundedPensionRate -gt 0) { "Yes" } else { "No" }
        $advanceEligible = if (($employeeIndex % 5) -eq 0) { "Yes" } else { "No" }
        $advanceRate = if ($advanceEligible -eq "Yes") { [decimal]0.25 } else { [decimal]0 }
        $advancePayment = [math]::Round($grossTotalPreview * $advanceRate, 2)
        $advanceDate = if ($advancePayment -gt 0) { $monthStart.AddDays(14).ToString("yyyy-MM-dd") } else { "" }

        $otherDeduction = [decimal]0
        $deductionReason = ""

        if (($employeeIndex % 8) -eq 0) {
            $otherDeduction = [decimal]35
            $deductionReason = "Transport co-pay"
        }
        elseif (($employeeIndex % 11) -eq 0) {
            $otherDeduction = [decimal]60
            $deductionReason = "Accommodation co-pay"
        }
        elseif (($employeeIndex % 13) -eq 0) {
            $otherDeduction = [decimal]25
            $deductionReason = "Workwear co-pay"
        }

        [pscustomobject]@{
            Employee_ID = $_.Employee_ID
            Full_Name = $_.Full_Name
            Profession = $_.Profession
            Project_ID = $_.Project_ID
            Project_Name = $_.Project_Name
            Apply_Basic_Exemption = $applyBasicExemption
            Basic_Exemption_EUR = $basicExemption
            Funded_Pension_Enrolled = $fundedPensionStatus
            Funded_Pension_Rate_Percent = $fundedPensionRate
            Advance_Eligible = $advanceEligible
            Advance_Rate_Percent = [math]::Round($advanceRate * 100, 2)
            Advance_Payment_Date = $advanceDate
            Advance_Payment_EUR = $advancePayment
            Other_Deduction_EUR = $otherDeduction
            Deduction_Reason = $deductionReason
        }
    } |
    Sort-Object Employee_ID

$payrollSettingsMap = @{}
foreach ($setting in $payrollSettingRows) {
    $payrollSettingsMap[$setting.Employee_ID] = $setting
}

$payrollCalcRows = $summaryRows |
    ForEach-Object {
        $setting = $payrollSettingsMap[$_.Employee_ID]
        $hourlyPay = $employeePayMap[$_.Employee_ID]
        $actualHours = [decimal]$_.Actual_Hours_Total
        $overtimeHours = [decimal]$_.Overtime_Hours_Total
        $regularHours = $actualHours - $overtimeHours
        $sickDays = [int]$_.Sick_Days
        $sickHours = [decimal]($sickDays * 8)
        $grossRegularPay = [math]::Round($regularHours * $hourlyPay, 2)
        $grossOvertimePay = [math]::Round($overtimeHours * $hourlyPay * $overtimeMultiplier, 2)
        $grossTotalPay = [math]::Round($grossRegularPay + $grossOvertimePay, 2)

        $employeeUnemployment = [math]::Round($grossTotalPay * $employeeUnemploymentRate, 2)
        $fundedPensionContribution = [math]::Round($grossTotalPay * ([decimal]$setting.Funded_Pension_Rate_Percent / 100), 2)
        $preExemptionTaxBase = [math]::Round($grossTotalPay - $employeeUnemployment - $fundedPensionContribution, 2)

        $basicExemptionUsed = if ([decimal]$setting.Basic_Exemption_EUR -lt $preExemptionTaxBase) {
            [decimal]$setting.Basic_Exemption_EUR
        }
        else {
            $preExemptionTaxBase
        }

        if ($basicExemptionUsed -lt 0) {
            $basicExemptionUsed = [decimal]0
        }

        $incomeTaxBase = [math]::Round($preExemptionTaxBase - $basicExemptionUsed, 2)
        if ($incomeTaxBase -lt 0) {
            $incomeTaxBase = [decimal]0
        }

        $withheldIncomeTax = [math]::Round($incomeTaxBase * $withheldIncomeTaxRate, 2)
        $employeeTaxesTotal = [math]::Round($employeeUnemployment + $fundedPensionContribution + $withheldIncomeTax, 2)

        $socialTaxBaseForEmployer = if ($grossTotalPay -lt $minimumSocialTaxBase) {
            $minimumSocialTaxBase
        }
        else {
            $grossTotalPay
        }

        $employerSocialTax = [math]::Round($socialTaxBaseForEmployer * $socialTaxRate, 2)
        $employerUnemployment = [math]::Round($grossTotalPay * $employerUnemploymentRate, 2)
        $employerTaxesTotal = [math]::Round($employerSocialTax + $employerUnemployment, 2)
        $employerTotalCost = [math]::Round($grossTotalPay + $employerTaxesTotal, 2)

        $advancePayment = [decimal]$setting.Advance_Payment_EUR
        $otherDeduction = [decimal]$setting.Other_Deduction_EUR
        $netPayTotal = [math]::Round($grossTotalPay - $employeeTaxesTotal - $otherDeduction, 2)
        $monthEndNetPay = [math]::Round($netPayTotal - $advancePayment, 2)

        [pscustomobject]@{
            Employee_ID = $_.Employee_ID
            Full_Name = $_.Full_Name
            Profession = $_.Profession
            Project_ID = $_.Project_ID
            Project_Name = $_.Project_Name
            Client_Company = $_.Client_Company
            Hourly_Pay_EUR = $hourlyPay
            Regular_Hours = $regularHours
            Overtime_Hours = $overtimeHours
            Sick_Days = $sickDays
            Sick_Hours_Unpaid = $sickHours
            Gross_Regular_Pay_EUR = $grossRegularPay
            Gross_Overtime_Pay_EUR = $grossOvertimePay
            Gross_Total_Pay_EUR = $grossTotalPay
            Employee_Unemployment_EUR = $employeeUnemployment
            Funded_Pension_Rate_Percent = [decimal]$setting.Funded_Pension_Rate_Percent
            Funded_Pension_EUR = $fundedPensionContribution
            Basic_Exemption_Used_EUR = $basicExemptionUsed
            Income_Tax_Base_EUR = $incomeTaxBase
            Withheld_Income_Tax_EUR = $withheldIncomeTax
            Employee_Taxes_Total_EUR = $employeeTaxesTotal
            Employer_Social_Tax_Base_EUR = $socialTaxBaseForEmployer
            Employer_Social_Tax_EUR = $employerSocialTax
            Employer_Unemployment_EUR = $employerUnemployment
            Employer_Taxes_Total_EUR = $employerTaxesTotal
            Employer_Total_Cost_EUR = $employerTotalCost
            Advance_Payment_EUR = $advancePayment
            Other_Deduction_EUR = $otherDeduction
            Deduction_Reason = $setting.Deduction_Reason
            Net_Pay_Total_EUR = $netPayTotal
            Month_End_Net_Pay_EUR = $monthEndNetPay
        }
    } |
    Sort-Object Employee_ID

$payrollEmployeeRows = $payrollCalcRows |
    ForEach-Object {
        [pscustomobject]@{
            Employee_ID = $_.Employee_ID
            Full_Name = $_.Full_Name
            Profession = $_.Profession
            Project_ID = $_.Project_ID
            Project_Name = $_.Project_Name
            Hourly_Pay_EUR = "{0:F2}" -f $_.Hourly_Pay_EUR
            Regular_Hours = $_.Regular_Hours
            Overtime_Hours = $_.Overtime_Hours
            Sick_Days = $_.Sick_Days
            Sick_Hours_Unpaid = $_.Sick_Hours_Unpaid
            Gross_Regular_Pay_EUR = "{0:F2}" -f $_.Gross_Regular_Pay_EUR
            Gross_Overtime_Pay_EUR = "{0:F2}" -f $_.Gross_Overtime_Pay_EUR
            Gross_Total_Pay_EUR = "{0:F2}" -f $_.Gross_Total_Pay_EUR
            Payroll_Note = "Gross pay only; taxes not included"
        }
    }

$payrollProjectRows = $payrollCalcRows |
    Group-Object Project_ID |
    ForEach-Object {
        $groupRows = $_.Group
        $firstRow = $groupRows[0]
        $project = $projectMap[$firstRow.Project_ID]
        $employeesCount = ($groupRows | Measure-Object).Count
        $regularHoursTotal = ($groupRows | Measure-Object -Property Regular_Hours -Sum).Sum
        $overtimeHoursTotal = ($groupRows | Measure-Object -Property Overtime_Hours -Sum).Sum
        $grossPayrollTotal = ($groupRows | Measure-Object -Property Gross_Total_Pay_EUR -Sum).Sum
        $averageGrossPay = if ($employeesCount -gt 0) {
            [math]::Round($grossPayrollTotal / $employeesCount, 2)
        }
        else {
            [decimal]0
        }

        [pscustomobject]@{
            Project_ID = $firstRow.Project_ID
            Project_Name = $firstRow.Project_Name
            Client_Company = $project.Client_Company
            Employees_Count = $employeesCount
            Regular_Hours_Total = $regularHoursTotal
            Overtime_Hours_Total = $overtimeHoursTotal
            Gross_Payroll_Total_EUR = "{0:F2}" -f $grossPayrollTotal
            Average_Gross_Pay_EUR = "{0:F2}" -f $averageGrossPay
        }
    } |
    Sort-Object Project_ID

$payrollSettingsExportRows = $payrollSettingRows |
    ForEach-Object {
        [pscustomobject]@{
            Employee_ID = $_.Employee_ID
            Full_Name = $_.Full_Name
            Profession = $_.Profession
            Project_ID = $_.Project_ID
            Project_Name = $_.Project_Name
            Apply_Basic_Exemption = $_.Apply_Basic_Exemption
            Basic_Exemption_EUR = "{0:F2}" -f $_.Basic_Exemption_EUR
            Funded_Pension_Enrolled = $_.Funded_Pension_Enrolled
            Funded_Pension_Rate_Percent = "{0:F2}" -f $_.Funded_Pension_Rate_Percent
            Advance_Eligible = $_.Advance_Eligible
            Advance_Rate_Percent = "{0:F2}" -f $_.Advance_Rate_Percent
            Advance_Payment_Date = $_.Advance_Payment_Date
            Advance_Payment_EUR = "{0:F2}" -f $_.Advance_Payment_EUR
            Other_Deduction_EUR = "{0:F2}" -f $_.Other_Deduction_EUR
            Deduction_Reason = $_.Deduction_Reason
        }
    }

$payrollTaxesRows = $payrollCalcRows |
    ForEach-Object {
        [pscustomobject]@{
            Employee_ID = $_.Employee_ID
            Full_Name = $_.Full_Name
            Profession = $_.Profession
            Project_ID = $_.Project_ID
            Project_Name = $_.Project_Name
            Gross_Total_Pay_EUR = "{0:F2}" -f $_.Gross_Total_Pay_EUR
            Employee_Unemployment_EUR = "{0:F2}" -f $_.Employee_Unemployment_EUR
            Funded_Pension_Rate_Percent = "{0:F2}" -f $_.Funded_Pension_Rate_Percent
            Funded_Pension_EUR = "{0:F2}" -f $_.Funded_Pension_EUR
            Basic_Exemption_Used_EUR = "{0:F2}" -f $_.Basic_Exemption_Used_EUR
            Income_Tax_Base_EUR = "{0:F2}" -f $_.Income_Tax_Base_EUR
            Withheld_Income_Tax_EUR = "{0:F2}" -f $_.Withheld_Income_Tax_EUR
            Employee_Taxes_Total_EUR = "{0:F2}" -f $_.Employee_Taxes_Total_EUR
            Employer_Social_Tax_Base_EUR = "{0:F2}" -f $_.Employer_Social_Tax_Base_EUR
            Employer_Social_Tax_EUR = "{0:F2}" -f $_.Employer_Social_Tax_EUR
            Employer_Unemployment_EUR = "{0:F2}" -f $_.Employer_Unemployment_EUR
            Employer_Taxes_Total_EUR = "{0:F2}" -f $_.Employer_Taxes_Total_EUR
            Employer_Total_Cost_EUR = "{0:F2}" -f $_.Employer_Total_Cost_EUR
        }
    }

$payrollAdvancesRows = $payrollCalcRows |
    ForEach-Object {
        $setting = $payrollSettingsMap[$_.Employee_ID]

        [pscustomobject]@{
            Employee_ID = $_.Employee_ID
            Full_Name = $_.Full_Name
            Profession = $_.Profession
            Project_ID = $_.Project_ID
            Project_Name = $_.Project_Name
            Advance_Eligible = $setting.Advance_Eligible
            Advance_Payment_Date = $setting.Advance_Payment_Date
            Advance_Payment_EUR = "{0:F2}" -f $_.Advance_Payment_EUR
            Advance_Note = if ($_.Advance_Payment_EUR -gt 0) { "Advance already paid before final salary" } else { "" }
        }
    }

$payrollDeductionsRows = $payrollCalcRows |
    ForEach-Object {
        [pscustomobject]@{
            Employee_ID = $_.Employee_ID
            Full_Name = $_.Full_Name
            Profession = $_.Profession
            Project_ID = $_.Project_ID
            Project_Name = $_.Project_Name
            Other_Deduction_EUR = "{0:F2}" -f $_.Other_Deduction_EUR
            Deduction_Reason = $_.Deduction_Reason
            Deduction_Note = if ($_.Other_Deduction_EUR -gt 0) { "Demo company-policy deduction; verify consent and compliance" } else { "" }
        }
    }

$payrollNetRows = $payrollCalcRows |
    ForEach-Object {
        [pscustomobject]@{
            Employee_ID = $_.Employee_ID
            Full_Name = $_.Full_Name
            Profession = $_.Profession
            Project_ID = $_.Project_ID
            Project_Name = $_.Project_Name
            Gross_Total_Pay_EUR = "{0:F2}" -f $_.Gross_Total_Pay_EUR
            Employee_Taxes_Total_EUR = "{0:F2}" -f $_.Employee_Taxes_Total_EUR
            Other_Deduction_EUR = "{0:F2}" -f $_.Other_Deduction_EUR
            Net_Pay_Total_EUR = "{0:F2}" -f $_.Net_Pay_Total_EUR
            Advance_Payment_EUR = "{0:F2}" -f $_.Advance_Payment_EUR
            Month_End_Net_Pay_EUR = "{0:F2}" -f $_.Month_End_Net_Pay_EUR
        }
    }

$invoiceSummaryRows = $payrollCalcRows |
    Group-Object Project_ID |
    ForEach-Object {
        $groupRows = $_.Group
        $firstRow = $groupRows[0]
        $project = $projectMap[$firstRow.Project_ID]
        $employeesCount = ($groupRows | Measure-Object).Count
        $regularHoursTotal = ($groupRows | Measure-Object -Property Regular_Hours -Sum).Sum
        $overtimeHoursTotal = ($groupRows | Measure-Object -Property Overtime_Hours -Sum).Sum
        $actualHoursTotal = $regularHoursTotal + $overtimeHoursTotal
        $billingRate = [decimal]$project.Billing_Rate_EUR
        $invoiceRevenue = [math]::Round($actualHoursTotal * $billingRate, 2)
        $grossPayrollTotal = ($groupRows | Measure-Object -Property Gross_Total_Pay_EUR -Sum).Sum
        $employerTotalCost = ($groupRows | Measure-Object -Property Employer_Total_Cost_EUR -Sum).Sum
        $grossMargin = [math]::Round($invoiceRevenue - $employerTotalCost, 2)
        $grossMarginPercent = if ($invoiceRevenue -gt 0) {
            [math]::Round(($grossMargin / $invoiceRevenue) * 100, 2)
        }
        else {
            [decimal]0
        }

        [pscustomobject]@{
            Project_ID = $firstRow.Project_ID
            Project_Name = $firstRow.Project_Name
            Client_Company = $project.Client_Company
            Billing_Rate_EUR = "{0:F2}" -f $billingRate
            Employees_Count = $employeesCount
            Actual_Hours_Total = $actualHoursTotal
            Gross_Payroll_Total_EUR = "{0:F2}" -f $grossPayrollTotal
            Employer_Total_Cost_EUR = "{0:F2}" -f $employerTotalCost
            Invoice_Revenue_EUR = "{0:F2}" -f $invoiceRevenue
            Gross_Margin_EUR = "{0:F2}" -f $grossMargin
            Gross_Margin_Percent = "{0:F2}" -f $grossMarginPercent
        }
    } |
    Sort-Object Project_ID

$actualHoursGrandTotal = ($payrollCalcRows | Measure-Object -Property Regular_Hours -Sum).Sum + ($payrollCalcRows | Measure-Object -Property Overtime_Hours -Sum).Sum
$overtimeHoursGrandTotal = ($payrollCalcRows | Measure-Object -Property Overtime_Hours -Sum).Sum
$sickDaysGrandTotal = ($payrollCalcRows | Measure-Object -Property Sick_Days -Sum).Sum
$grossPayrollGrandTotal = ($payrollCalcRows | Measure-Object -Property Gross_Total_Pay_EUR -Sum).Sum
$employeeTaxesGrandTotal = ($payrollCalcRows | Measure-Object -Property Employee_Taxes_Total_EUR -Sum).Sum
$employerTaxesGrandTotal = ($payrollCalcRows | Measure-Object -Property Employer_Taxes_Total_EUR -Sum).Sum
$employerCostGrandTotal = ($payrollCalcRows | Measure-Object -Property Employer_Total_Cost_EUR -Sum).Sum
$advanceGrandTotal = ($payrollCalcRows | Measure-Object -Property Advance_Payment_EUR -Sum).Sum
$otherDeductionsGrandTotal = ($payrollCalcRows | Measure-Object -Property Other_Deduction_EUR -Sum).Sum
$netPayGrandTotal = ($payrollCalcRows | Measure-Object -Property Net_Pay_Total_EUR -Sum).Sum
$monthEndNetGrandTotal = ($payrollCalcRows | Measure-Object -Property Month_End_Net_Pay_EUR -Sum).Sum
$invoiceRevenueGrandTotal = ($invoiceSummaryRows | ForEach-Object { [decimal]($_.Invoice_Revenue_EUR.Replace(',', '.')) } | Measure-Object -Sum).Sum
$grossMarginGrandTotal = ($invoiceSummaryRows | ForEach-Object { [decimal]($_.Gross_Margin_EUR.Replace(',', '.')) } | Measure-Object -Sum).Sum
$grossMarginPercentGrandTotal = if ($invoiceRevenueGrandTotal -gt 0) {
    [math]::Round(($grossMarginGrandTotal / $invoiceRevenueGrandTotal) * 100, 2)
}
else {
    [decimal]0
}
$overtimeRatePercent = if ($actualHoursGrandTotal -gt 0) {
    [math]::Round(($overtimeHoursGrandTotal / $actualHoursGrandTotal) * 100, 2)
}
else {
    [decimal]0
}
$absenceRatePercent = if ($actualHoursGrandTotal + ($sickDaysGrandTotal * 8) -gt 0) {
    [math]::Round((($sickDaysGrandTotal * 8) / ($actualHoursGrandTotal + ($sickDaysGrandTotal * 8))) * 100, 2)
}
else {
    [decimal]0
}

$topRevenueProject = $invoiceSummaryRows | Sort-Object { [decimal]($_.Invoice_Revenue_EUR.Replace(',', '.')) } -Descending | Select-Object -First 1
$lowestMarginProject = $invoiceSummaryRows | Sort-Object { [decimal]($_.Gross_Margin_Percent.Replace(',', '.')) } | Select-Object -First 1

$executiveDashboardRows = @(
    [pscustomobject]@{
        Report_Month = $TargetMonth
        Total_Employees = $employees.Count
        Active_Projects = $projectCatalog.Count
        Actual_Hours_Total = $actualHoursGrandTotal
        Overtime_Hours_Total = $overtimeHoursGrandTotal
        Overtime_Rate_Percent = "{0:F2}" -f $overtimeRatePercent
        Sick_Days_Total = $sickDaysGrandTotal
        Absence_Rate_Percent = "{0:F2}" -f $absenceRatePercent
        Gross_Payroll_Total_EUR = "{0:F2}" -f $grossPayrollGrandTotal
        Employee_Taxes_Total_EUR = "{0:F2}" -f $employeeTaxesGrandTotal
        Employer_Taxes_Total_EUR = "{0:F2}" -f $employerTaxesGrandTotal
        Employer_Total_Cost_EUR = "{0:F2}" -f $employerCostGrandTotal
        Advance_Paid_Total_EUR = "{0:F2}" -f $advanceGrandTotal
        Other_Deductions_Total_EUR = "{0:F2}" -f $otherDeductionsGrandTotal
        Net_Pay_Total_EUR = "{0:F2}" -f $netPayGrandTotal
        Month_End_Net_Pay_Total_EUR = "{0:F2}" -f $monthEndNetGrandTotal
        Invoice_Revenue_Total_EUR = "{0:F2}" -f $invoiceRevenueGrandTotal
        Gross_Margin_Total_EUR = "{0:F2}" -f $grossMarginGrandTotal
        Gross_Margin_Total_Percent = "{0:F2}" -f $grossMarginPercentGrandTotal
        Top_Revenue_Project = if ($topRevenueProject) { $topRevenueProject.Project_Name } else { "" }
        Lowest_Margin_Project = if ($lowestMarginProject) { $lowestMarginProject.Project_Name } else { "" }
    }
)

$riskAlerts = [System.Collections.Generic.List[object]]::new()
$alertId = 1

foreach ($row in $payrollCalcRows) {
    $setting = $payrollSettingsMap[$row.Employee_ID]

    if ($row.Sick_Days -gt 0) {
        $riskAlerts.Add([pscustomobject]@{
            Alert_ID = ("ALT{0:D3}" -f $alertId)
            Severity = "Medium"
            Alert_Type = "Absence"
            Scope = "Employee"
            Target_ID = $row.Employee_ID
            Target_Name = $row.Full_Name
            Description = "Employee has sick leave days in the month."
            Recommended_Action = "Review attendance and replacement planning."
        })
        $alertId++
    }

    if ($row.Overtime_Hours -ge 8) {
        $riskAlerts.Add([pscustomobject]@{
            Alert_ID = ("ALT{0:D3}" -f $alertId)
            Severity = "Medium"
            Alert_Type = "Overtime"
            Scope = "Employee"
            Target_ID = $row.Employee_ID
            Target_Name = $row.Full_Name
            Description = "Employee has elevated overtime hours."
            Recommended_Action = "Check workload balance and labor risk."
        })
        $alertId++
    }

    if ($setting.Apply_Basic_Exemption -eq "No") {
        $riskAlerts.Add([pscustomobject]@{
            Alert_ID = ("ALT{0:D3}" -f $alertId)
            Severity = "Info"
            Alert_Type = "Tax Setting"
            Scope = "Employee"
            Target_ID = $row.Employee_ID
            Target_Name = $row.Full_Name
            Description = "No monthly basic exemption is applied for this employee."
            Recommended_Action = "Confirm whether the employee submitted the exemption application elsewhere."
        })
        $alertId++
    }

    if ($row.Advance_Payment_EUR -gt 0) {
        $riskAlerts.Add([pscustomobject]@{
            Alert_ID = ("ALT{0:D3}" -f $alertId)
            Severity = "Info"
            Alert_Type = "Advance"
            Scope = "Employee"
            Target_ID = $row.Employee_ID
            Target_Name = $row.Full_Name
            Description = "Employee received a salary advance before payroll close."
            Recommended_Action = "Verify that the advance is deducted from the month-end payout."
        })
        $alertId++
    }

    if ($row.Other_Deduction_EUR -gt 0) {
        $riskAlerts.Add([pscustomobject]@{
            Alert_ID = ("ALT{0:D3}" -f $alertId)
            Severity = "Medium"
            Alert_Type = "Deduction"
            Scope = "Employee"
            Target_ID = $row.Employee_ID
            Target_Name = $row.Full_Name
            Description = "Employee has an additional non-tax deduction."
            Recommended_Action = "Confirm legal basis and signed consent for the deduction."
        })
        $alertId++
    }
}

foreach ($row in $invoiceSummaryRows) {
    $marginPercent = [decimal]($row.Gross_Margin_Percent.Replace(',', '.'))

    if ($marginPercent -lt 15) {
        $riskAlerts.Add([pscustomobject]@{
            Alert_ID = ("ALT{0:D3}" -f $alertId)
            Severity = "High"
            Alert_Type = "Low Margin"
            Scope = "Project"
            Target_ID = $row.Project_ID
            Target_Name = $row.Project_Name
            Description = "Project margin is below 15 percent."
            Recommended_Action = "Review pricing, staffing level, and overtime usage."
        })
        $alertId++
    }
    elseif ($marginPercent -lt 25) {
        $riskAlerts.Add([pscustomobject]@{
            Alert_ID = ("ALT{0:D3}" -f $alertId)
            Severity = "Medium"
            Alert_Type = "Margin Watch"
            Scope = "Project"
            Target_ID = $row.Project_ID
            Target_Name = $row.Project_Name
            Description = "Project margin is below the desired target of 25 percent."
            Recommended_Action = "Monitor future billing and payroll cost changes."
        })
        $alertId++
    }
}

$severityRank = @{
    High = 1
    Medium = 2
    Info = 3
}

$riskAlertRows = $riskAlerts |
    Sort-Object { $severityRank[$_.Severity] }, Alert_Type, Target_ID

$payrollRulesLines = @(
    "# Payroll Rules 2026",
    "",
    "## Scope",
    "- Country model: Estonia.",
    "- Rule set date used in this workspace: 2026-04-16.",
    "- These files are a demo payroll model for fictional employees.",
    "",
    "## Official payroll tax rates used",
    "- Withheld income tax: 22%.",
    "- Employee unemployment insurance premium: 1.6%.",
    "- Employer unemployment insurance premium: 0.8%.",
    "- Social tax: 33%.",
    "- Standard monthly basic exemption used in this demo: 700.00 EUR when the employee has filed an application.",
    "- Mandatory funded pension contribution options used in this demo: 0%, 2%, 4%, or 6%, depending on employee settings.",
    "- Minimum monthly social tax base used in this demo: 886.00 EUR.",
    "",
    "## Company payroll policy used in this demo",
    "- Overtime is paid with multiplier $overtimeMultiplier.",
    "- Sick leave is treated as unpaid in this demo model.",
    "- Salary advance is optional and, when enabled, is 25% of the employee's gross monthly pay preview.",
    "- Other deductions are company-policy demo deductions and must be reviewed for legal basis before real use.",
    "",
    "## Calculation sequence",
    "1. Gross regular pay = Regular hours x Hourly pay.",
    "2. Gross overtime pay = Overtime hours x Hourly pay x Overtime multiplier.",
    "3. Gross total pay = Gross regular pay + Gross overtime pay.",
    "4. Employee unemployment = Gross total pay x 1.6%.",
    "5. Funded pension = Gross total pay x employee funded pension rate.",
    "6. Income tax base = Gross total pay - employee unemployment - funded pension - basic exemption used.",
    "7. Withheld income tax = Income tax base x 22%, but not below zero.",
    "8. Net pay total = Gross total pay - employee taxes - other deductions.",
    "9. Month-end net pay = Net pay total - advance already paid.",
    "",
    "## Official source links reviewed on 2026-04-16",
    "- Estonian Tax and Customs Board tax information: https://www.emta.ee/en",
    "- Mandatory funded pension contribution information: https://www.emta.ee/en/private-client/taxes-and-payment/payment-options/contribution-mandatory-funded-pension",
    "- Unemployment insurance information: https://www.tootukassa.ee/en",
    "",
    "## Important note",
    "Do not use this file as legal or tax advice without verifying your exact employment and tax setup."
)

$guideLines = @(
    "# HR Agent Guide",
    "",
    "## Created files",
    "- 01_projects.csv: project and client directory.",
    "- 02_employees.csv: employee master list with 50 fictional workers.",
    "- 03_timesheet_detailed_$TargetMonth.csv: daily tracking by employee and project.",
    "- 04_monthly_summary_$TargetMonth.csv: monthly totals by employee and project.",
    "- 07_payroll_employee_$TargetMonth.csv: gross payroll by employee.",
    "- 08_payroll_project_summary_$TargetMonth.csv: gross payroll totals by project.",
    "- 09_payroll_rules_2026.md: fixed payroll and tax rules used by this workspace.",
    "- 10_payroll_settings_$TargetMonth.csv: employee payroll settings and assumptions.",
    "- 11_payroll_taxes_$TargetMonth.csv: employee and employer tax breakdown.",
    "- 12_payroll_advances_$TargetMonth.csv: salary advance tracking.",
    "- 13_payroll_deductions_$TargetMonth.csv: non-tax payroll deductions.",
    "- 14_payroll_net_$TargetMonth.csv: final net pay and remaining month-end payout.",
    "- 15_executive_dashboard_$TargetMonth.csv: one-line management KPI dashboard.",
    "- 16_invoice_summary_$TargetMonth.csv: client billing, employer cost, and margin by project.",
    "- 17_risk_alerts_$TargetMonth.csv: automated control and exception list for HR/payroll.",
    "- 18_payroll_audit_agent_prompt.md: second AI agent for payroll control and anomaly review.",
    "- 19_diploma_demo_ru.md: suggested diploma defense demo storyline in Russian.",
    "",
    "## How the model is set up",
    "- One employee is assigned to one active client project.",
    "- The company provides staff leasing services.",
    "- The daily timesheet stores planned hours, actual hours, overtime, status, shift, and note.",
    "- Gross payroll is separated from taxes, advances, deductions, and net salary.",
    "- Management KPIs, client invoicing, and risk alerts are generated automatically.",
    "- Overtime uses multiplier $overtimeMultiplier.",
    "- Sick leave is unpaid in this demo model.",
    "- Estonian payroll tax assumptions are documented in 09_payroll_rules_2026.md.",
    "",
    "## Recommended HR workflow",
    "1. Update the detailed timesheet every day.",
    "2. Change 02_employees.csv first if someone moves to another project.",
    "3. Review 10_payroll_settings_$TargetMonth.csv before payroll close.",
    "4. Use 11_payroll_taxes_$TargetMonth.csv for tax control and employer cost review.",
    "5. Use 12_payroll_advances_$TargetMonth.csv and 13_payroll_deductions_$TargetMonth.csv before final payroll release.",
    "6. Use 14_payroll_net_$TargetMonth.csv to pay the final month-end net salary.",
    "7. Use 15_executive_dashboard_$TargetMonth.csv for management presentation and KPI review.",
    "8. Use 16_invoice_summary_$TargetMonth.csv for invoicing and margin discussion.",
    "9. Use 17_risk_alerts_$TargetMonth.csv as the control list before payroll release.",
    "10. Use 18_payroll_audit_agent_prompt.md for AI-based audit and management questions.",
    "11. Use 01_projects.csv billing rates together with actual hours for invoicing.",
    "12. Create a new month with:",
    "   powershell -ExecutionPolicy Bypass -File .\\generate_hr_tables.ps1 -TargetMonth 2026-05",
    "",
    "## Note",
    "Client companies are real Estonian businesses. Employees and assignments are fictional demo data."
)

$promptLines = @(
    "# HR Agent Prompt",
    "",
    "You are an HR timesheet and payroll agent for a staff leasing company.",
    "",
    "Your job:",
    "- track employee work hours by project,",
    "- keep employee assignments accurate,",
    "- monitor absences, overtime, and shift notes,",
    "- prepare monthly summaries for payroll and invoicing,",
    "- calculate gross payroll, taxes, advances, deductions, and net pay.",
    "",
    "Context:",
    "- The company leases workers to Estonian client companies.",
    "- There are 50 fictional employees.",
    "- There are 5 active client projects.",
    "- Main roles: Welder, Assembler, Woodworker, Cleaner, Salesperson.",
    "",
    "Files to use:",
    "- 01_projects.csv",
    "- 02_employees.csv",
    "- 03_timesheet_detailed_YYYY-MM.csv",
    "- 04_monthly_summary_YYYY-MM.csv",
    "- 07_payroll_employee_YYYY-MM.csv",
    "- 08_payroll_project_summary_YYYY-MM.csv",
    "- 09_payroll_rules_2026.md",
    "- 10_payroll_settings_YYYY-MM.csv",
    "- 11_payroll_taxes_YYYY-MM.csv",
    "- 12_payroll_advances_YYYY-MM.csv",
    "- 13_payroll_deductions_YYYY-MM.csv",
    "- 14_payroll_net_YYYY-MM.csv",
    "- 15_executive_dashboard_YYYY-MM.csv",
    "- 16_invoice_summary_YYYY-MM.csv",
    "- 17_risk_alerts_YYYY-MM.csv",
    "",
    "Rules:",
    "1. Always identify employees by Employee_ID.",
    "2. Always identify projects by Project_ID.",
    "3. If an employee changes project, update the employee list first, then the timesheet.",
    "4. Never delete history from the detailed timesheet.",
    "5. Use the fixed payroll rules from 09_payroll_rules_2026.md unless the company explicitly changes them.",
    "6. Store overtime separately from regular hours.",
    "7. Keep taxes, advances, deductions, and net pay in separate tables.",
    "8. Use 10_payroll_settings_YYYY-MM.csv as the editable source for exemption, pension, advance, and deduction assumptions.",
    "9. Use 11_payroll_taxes_YYYY-MM.csv for employee and employer taxes.",
    "10. Use 12_payroll_advances_YYYY-MM.csv for already-paid salary advances.",
    "11. Use 13_payroll_deductions_YYYY-MM.csv only for non-tax deductions that have a valid basis.",
    "12. Use 14_payroll_net_YYYY-MM.csv to determine the remaining salary payable at month end.",
    "13. Use 15_executive_dashboard_YYYY-MM.csv for concise management reporting.",
    "14. Use 16_invoice_summary_YYYY-MM.csv for client billing and profitability review.",
    "15. Use 17_risk_alerts_YYYY-MM.csv to surface control issues and anomalies.",
    "16. Do not calculate taxes with unofficial rates unless the user explicitly overrides the rules.",
    "",
    "Expected outputs:",
    "- daily or weekly attendance updates,",
    "- monthly hour summaries by employee,",
    "- payroll tax summaries,",
    "- net salary payment lists,",
    "- invoice support summaries by client project,",
    "- management KPI dashboards,",
    "- risk and anomaly summaries,",
    "- project staffing overviews."
)

$auditPromptLines = @(
    "# Payroll Audit Agent Prompt",
    "",
    "You are a payroll audit and management control agent for a staff leasing company.",
    "",
    "Your job:",
    "- detect payroll anomalies,",
    "- explain cost and margin drivers,",
    "- identify high-risk employees or projects,",
    "- summarize issues for management before payroll release.",
    "",
    "Files to use:",
    "- 09_payroll_rules_2026.md",
    "- 10_payroll_settings_YYYY-MM.csv",
    "- 11_payroll_taxes_YYYY-MM.csv",
    "- 12_payroll_advances_YYYY-MM.csv",
    "- 13_payroll_deductions_YYYY-MM.csv",
    "- 14_payroll_net_YYYY-MM.csv",
    "- 15_executive_dashboard_YYYY-MM.csv",
    "- 16_invoice_summary_YYYY-MM.csv",
    "- 17_risk_alerts_YYYY-MM.csv",
    "",
    "Rules:",
    "1. Prioritize findings by business risk.",
    "2. Explain problems in short management language.",
    "3. Distinguish official tax rules from company policy assumptions.",
    "4. Flag low-margin projects, repeated overtime, absences, advances, and unusual deductions.",
    "5. Suggest the next control action for each finding.",
    "",
    "Expected outputs:",
    "- top payroll risks of the month,",
    "- project margin warnings,",
    "- employee exception list,",
    "- management-ready summary for a diploma demo."
)

$defenseDemoLines = @(
    "# Diploma Defense Demo",
    "",
    "## Project idea",
    "This project demonstrates an HR and payroll system for an Estonian staff leasing company. The system tracks working time, calculates payroll, taxes, net salary, advances, deductions, invoicing, and project margin.",
    "",
    "## Suggested demo flow",
    "1. Open 01_projects.csv and explain the staff leasing business model.",
    "2. Open 02_employees.csv and show that the system contains 50 fictional employees in multiple professions.",
    "3. Open 03_timesheet_detailed_$TargetMonth.csv and show daily hour tracking, sick leave, and overtime.",
    "4. Open 11_payroll_taxes_$TargetMonth.csv and explain the split between gross pay, employee taxes, and employer cost.",
    "5. Open 14_payroll_net_$TargetMonth.csv and show the final payable net salary.",
    "6. Open 15_executive_dashboard_$TargetMonth.csv and explain that management can see monthly KPIs in one row.",
    "7. Open 16_invoice_summary_$TargetMonth.csv and show billing, cost, and margin by client project.",
    "8. Open 17_risk_alerts_$TargetMonth.csv and show that the system automatically detects risks such as absences, advances, deductions, overtime, and low margin.",
    "9. Show 06_hr_agent_prompt.md and 18_payroll_audit_agent_prompt.md as two AI agents working on top of the same HR system.",
    "",
    "## Value statement",
    "- HR sees timesheets and payroll in one process.",
    "- Management sees KPI, cost, revenue, and margin.",
    "- AI agents help not only with calculations, but also with controls and decision support.",
    "- The system scales to a new month with one PowerShell generator run.",
    "",
    "## Live demo questions",
    "- Which employees received an advance this month?",
    "- Which project has the lowest margin and why?",
    "- Which employees had sick leave and how did it affect payroll?",
    "- How much does the company pay as employer cost above gross salary?",
    "- Which payroll risks were detected before month-end close?",
    "",
    "## Closing idea",
    "The result is a full cycle system from timesheet to management control, showing how AI can be embedded into HR and payroll workflows."
)

$projectCatalog | Export-Csv -Path $projectsPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$employees | Export-Csv -Path $employeesPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$detailedRows | Export-Csv -Path $timesheetPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$summaryRows | Export-Csv -Path $summaryPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$payrollEmployeeRows | Export-Csv -Path $payrollEmployeePath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$payrollProjectRows | Export-Csv -Path $payrollProjectPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$payrollRulesLines | Set-Content -Path $payrollRulesPath -Encoding UTF8
$payrollSettingsExportRows | Export-Csv -Path $payrollSettingsPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$payrollTaxesRows | Export-Csv -Path $payrollTaxesPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$payrollAdvancesRows | Export-Csv -Path $payrollAdvancesPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$payrollDeductionsRows | Export-Csv -Path $payrollDeductionsPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$payrollNetRows | Export-Csv -Path $payrollNetPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$executiveDashboardRows | Export-Csv -Path $executiveDashboardPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$invoiceSummaryRows | Export-Csv -Path $invoiceSummaryPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$riskAlertRows | Export-Csv -Path $riskAlertsPath -NoTypeInformation -Delimiter ';' -Encoding UTF8
$guideLines | Set-Content -Path $guidePath -Encoding UTF8
$promptLines | Set-Content -Path $promptPath -Encoding UTF8
$auditPromptLines | Set-Content -Path $auditPromptPath -Encoding UTF8
$defenseDemoLines | Set-Content -Path $defenseDemoPath -Encoding UTF8

Write-Host "Files created:"
Write-Host " - $projectsPath"
Write-Host " - $employeesPath"
Write-Host " - $timesheetPath"
Write-Host " - $summaryPath"
Write-Host " - $payrollEmployeePath"
Write-Host " - $payrollProjectPath"
Write-Host " - $payrollRulesPath"
Write-Host " - $payrollSettingsPath"
Write-Host " - $payrollTaxesPath"
Write-Host " - $payrollAdvancesPath"
Write-Host " - $payrollDeductionsPath"
Write-Host " - $payrollNetPath"
Write-Host " - $executiveDashboardPath"
Write-Host " - $invoiceSummaryPath"
Write-Host " - $riskAlertsPath"
Write-Host " - $guidePath"
Write-Host " - $promptPath"
Write-Host " - $auditPromptPath"
Write-Host " - $defenseDemoPath"

