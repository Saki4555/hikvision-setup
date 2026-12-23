# Attendance Program - status window
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$lockFile = Join-Path $PSScriptRoot "running.lock"
$launcher = Join-Path $PSScriptRoot "run_hidden.vbs"
$script:startingUntil = Get-Date

# The program keeps running.lock open. If we cannot open it, it is running.
function Test-Running {
    if (-not (Test-Path -LiteralPath $lockFile)) { return $false }
    try {
        $stream = [System.IO.File]::Open($lockFile, 'Open', 'ReadWrite', 'None')
        $stream.Close()
        return $false
    } catch {
        return $true
    }
}

$form = New-Object System.Windows.Forms.Form
$form.Text = "Attendance Program"
$form.ClientSize = New-Object System.Drawing.Size(360, 210)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false
$form.BackColor = [System.Drawing.Color]::White

$status = New-Object System.Windows.Forms.Label
$status.SetBounds(20, 25, 320, 80)
$status.TextAlign = "MiddleCenter"
$status.Font = New-Object System.Drawing.Font("Segoe UI", 22, [System.Drawing.FontStyle]::Bold)
$status.ForeColor = [System.Drawing.Color]::White
$form.Controls.Add($status)

$button = New-Object System.Windows.Forms.Button
$button.SetBounds(70, 130, 220, 52)
$button.Text = "START PROGRAM"
$button.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$form.Controls.Add($button)

function Update-Status {
    if (Test-Running) {
        $status.Text = "RUNNING"
        $status.BackColor = [System.Drawing.Color]::SeaGreen
        $button.Enabled = $false
    } elseif ((Get-Date) -lt $script:startingUntil) {
        $status.Text = "STARTING..."
        $status.BackColor = [System.Drawing.Color]::DarkOrange
        $button.Enabled = $false
    } else {
        $status.Text = "STOPPED"
        $status.BackColor = [System.Drawing.Color]::Firebrick
        $button.Enabled = $true
    }
}

$button.Add_Click({
    $script:startingUntil = (Get-Date).AddSeconds(10)
    Start-Process -FilePath "wscript.exe" -ArgumentList "`"$launcher`""
    Update-Status
})

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 2000
$timer.Add_Tick({ Update-Status })
$timer.Start()

Update-Status
[void]$form.ShowDialog()
