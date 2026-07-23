# ==============================================================================
# Script Name:    Enterprise Onboarding & Security Audit Framework
# Author:         Vathiswa - IT Infrastructure Specialist
# Description:    Automated Identity Provisioning with Dynamic UI Color-Coding
# ==============================================================================

# 1. Define Visual Styling for Executive HTML Output
$HTMLHeader = @"
<style>
    body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f4f7f6; margin: 30px; color: #1e293b; }
    h2 { color: #0f172a; text-align: center; font-size: 26px; font-weight: 700; margin-bottom: 5px; }
    p.subtitle { text-align: center; color: #64748b; font-size: 14px; margin-top: 0; margin-bottom: 25px; }
    
    /* Executive Metric Cards */
    .card-container { display: flex; justify-content: space-around; margin-bottom: 30px; gap: 15px; }
    .card { background: #ffffff; padding: 20px; border-radius: 12px; box-shadow: 0 4px 12px rgba(0,0,0,0.05); text-align: center; flex: 1; border: 1px solid #e2e8f0; }
    .card h3 { margin: 0; font-size: 32px; color: #2563eb; }
    .card p { margin: 5px 0 0; font-size: 12px; color: #64748b; text-transform: uppercase; letter-spacing: 0.5px; font-weight: 700; }
    
    /* Main Data Table */
    table { width: 100%; border-collapse: separate; border-spacing: 0; background: #ffffff; border-radius: 12px; overflow: hidden; box-shadow: 0 4px 12px rgba(0,0,0,0.05); border: 1px solid #e2e8f0; }
    th { background-color: #0f172a; color: #f8fafc; text-align: left; padding: 14px 18px; font-size: 13px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; }
    td { padding: 14px 18px; border-bottom: 1px solid #f1f5f9; font-size: 14px; vertical-align: middle; }
    tr:last-child td { border-bottom: none; }
    tr:hover { background-color: #f8fafc; }
    
    /* Status Badges */
    .badge { display: inline-block; padding: 5px 12px; border-radius: 20px; font-size: 12px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.5px; }
    .status-success { background-color: #dcfce7; color: #15803d; }
    .status-warning { background-color: #fef9c3; color: #a16207; }
    
    /* Dynamic Department Color Badges */
    .dept-engineering { background-color: #e0f2fe; color: #0369a1; border: 1px solid #bae6fd; } /* Blue */
    .dept-finance     { background-color: #f0fdf4; color: #15803d; border: 1px solid #bbf7d0; } /* Green */
    .dept-itsupport   { background-color: #f3e8ff; color: #6b21a8; border: 1px solid #e9d5ff; } /* Purple */
    .dept-hr          { background-color: #fce7f3; color: #be185d; border: 1px solid #fbcfe8; } /* Pink */
    .dept-default     { background-color: #f1f5f9; color: #475569; border: 1px solid #e2e8f0; } /* Slate */
</style>
"@

# 2. Simulated HR Input Data (Testing multiple departments)
$NewUsers = @(
    @{ FirstName="Sipho";   LastName="Dlamini"; Department="Engineering"; Title="Systems Architect"; Manager="A. Smith" },
    @{ FirstName="Sarah";   LastName="Jenkins"; Department="Finance";     Title="Financial Analyst"; Manager="M. Taylor" },
    @{ FirstName="Lebohang";LastName="Mokoena"; Department="IT Support";  Title="L2 Admin";          Manager="" }, # Intentional warning
    @{ FirstName="Nandi";   LastName="Zuma";    Department="HR";          Title="Talent Lead";       Manager="P. Vance" }
)

$AuditResults = @()
$SuccessCount = 0
$WarningCount = 0

# 3. Execution & Dynamic Color Mapping
foreach ($User in $NewUsers) {
    $SAMAccount = ($User.FirstName.Substring(0,1) + $User.LastName).ToLower()
    
    # AI Security Audit Rules
    $Status = "SUCCESS"
    $Notes = "Account provisioned cleanly. Standard GPO applied."
    
    if ([string]::IsNullOrEmpty($User.Manager)) {
        $Status = "WARNING"
        $Notes = "Audit Flag: Account created without designated Manager/Approver."
        $WarningCount++
    } else {
        $SuccessCount++
    }

    # Department Dynamic Class Mapping
    $DeptClass = switch ($User.Department) {
        "Engineering" { "dept-engineering" }
        "Finance"     { "dept-finance" }
        "IT Support"  { "dept-itsupport" }
        "HR"          { "dept-hr" }
        Default       { "dept-default" }
    }

    # Build the HTML Badges
    $DeptBadge = "<span class='badge $DeptClass'>$($User.Department)</span>"
    $StatusBadge = "<span class='badge status-$($Status.ToLower())'>$Status</span>"

    # Store Data for Reporting
    $AuditResults += [PSCustomObject]@{
        "Full Name"  = "$($User.FirstName) $($User.LastName)"
        "Username"   = $SAMAccount
        "Department" = $DeptBadge
        "Title"      = $User.Title
        "Status"     = $StatusBadge
        "Audit Notes"= $Notes
    }
}

# 4. Generate Executive Summary Metrics
$ReportTime = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$TotalUsers = $NewUsers.Count

$Body = @"
<h2>Identity & Security Provisioning Audit</h2>
<p class='subtitle'>Execution Time: $ReportTime | Target Domain: <strong>corp.local</strong></p>

<div class='card-container'>
    <div class='card'><h3>$TotalUsers</h3><p>Total Processed</p></div>
    <div class='card'><h3 style='color: #16a34a;'>$SuccessCount</h3><p>Passed Clean</p></div>
    <div class='card'><h3 style='color: #ca8a04;'>$WarningCount</h3><p>Security Flags</p></div>
</div>
"@

# 5. Output HTML File and Launch Browser
$OutputPath = "$env:TEMP\AuditReport.html"

# Note: We must convert with -Raw or decoding to prevent HTML escaping of our <span> tags
$HTMLOutput = $AuditResults | ConvertTo-Html -Head $HTMLHeader -Body $Body -Property "Full Name", "Username", "Department", "Title", "Status", "Audit Notes"
$HTMLOutput = [System.Web.HttpUtility]::HtmlDecode($HTMLOutput)
$HTMLOutput | Out-File $OutputPath

# Automatically open the interactive report in browser!
Invoke-Item $OutputPath