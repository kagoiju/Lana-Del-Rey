# Lana Companion for Code::Blocks
# Shows a PNG beside the editor and swaps it based on the last build result.
# Put next to this script: idle.png, ok.png, error.png, warning.png (warning.png is optional)
# Usage: right-click -> "Run with PowerShell", or start lana_companion.bat
param(
    [string[]]$ProjectsDir = @("$env:USERPROFILE\Desktop", "$env:USERPROFILE\Documents"),   # where your Code::Blocks projects live
    [int]$Width = 130,
    [int]$Height = 200
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
function Img($name) {
    $p = Join-Path $here $name
    if (Test-Path $p) { return [System.Drawing.Image]::FromFile($p) }
    return $null
}
$pics = @{
    idle    = Img 'idle.png'
    ok      = Img 'ok.png'
    error   = Img 'error.png'
    warning = Img 'warning.png'
}
if (-not $pics.warning) { $pics.warning = $pics.ok }

$key = [System.Drawing.Color]::FromArgb(244, 236, 221)  # cream background, same as the theme

$form = New-Object System.Windows.Forms.Form
$form.FormBorderStyle = 'None'
$form.TopMost = $true
$form.ShowInTaskbar = $false
$form.StartPosition = 'Manual'
$form.BackColor = $key
$form.Size = New-Object System.Drawing.Size($Width, $Height)
$scr = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$form.Location = New-Object System.Drawing.Point(($scr.Right - $Width - 10), ($scr.Bottom - $Height - 10))

$box = New-Object System.Windows.Forms.PictureBox
$box.Dock = 'Fill'
$box.SizeMode = 'Zoom'
$box.BackColor = $key
$form.Controls.Add($box)

$label = New-Object System.Windows.Forms.Label
$label.Dock = 'Bottom'
$label.Height = 20
$label.TextAlign = 'MiddleCenter'
$label.Font = New-Object System.Drawing.Font('Segoe UI', 8, [System.Drawing.FontStyle]::Italic)
$label.ForeColor = [System.Drawing.Color]::FromArgb(59, 47, 42)
$label.BackColor = [System.Drawing.Color]::FromArgb(244, 236, 221)
$form.Controls.Add($label)

function Show-State($state, $text) {
    if ($pics[$state]) { $box.Image = $pics[$state] }
    $label.Text = $text
}
Show-State 'idle' 'waiting...'

# drag the window with the mouse; right-click to close
$script:drag = $null
$down = { param($s, $e)
    if ($e.Button -eq 'Left') { $script:drag = $e.Location }
    elseif ($e.Button -eq 'Right') { $form.Close() }
}
$move = { param($s, $e)
    if ($script:drag) {
        $form.Left += $e.X - $script:drag.X
        $form.Top  += $e.Y - $script:drag.Y
    }
}
$up = { $script:drag = $null }
foreach ($c in @($box, $label)) {
    $c.Add_MouseDown($down); $c.Add_MouseMove($move); $c.Add_MouseUp($up)
}

# watch Code::Blocks HTML build logs (*_build_log.html)
$script:lastSeen = Get-Date
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 1000
$script:cbSeen = $false
$script:runKey = ''
$script:reactionUntil = [datetime]::MinValue
$script:lastLogState = 'idle'
$script:lastLogTime = [datetime]::MinValue

function Get-RunKey($editors) {
    # The console runner stays alive at "Press any key" after the executable exits.
    $runners = @(Get-Process -Name cb_console_runner -ErrorAction SilentlyContinue)
    if ($runners.Count) { return (($runners.Id | Sort-Object) -join ',') }
    if (-not $editors) { return '' }
    # For GUI targets launched directly, inspect children of this IDE only.
    $filter = ($editors | ForEach-Object { "ParentProcessId = $($_.Id)" }) -join ' OR '
    $children = Get-CimInstance Win32_Process -Filter $filter -ErrorAction SilentlyContinue
    $targets = foreach ($child in $children) {
        if (-not $child.ExecutablePath) { continue }
        foreach ($root in $ProjectsDir) {
            if ($root -and $child.ExecutablePath.StartsWith(($root.TrimEnd('\') + '\'), [StringComparison]::OrdinalIgnoreCase)) {
                $child.ProcessId
                break
            }
        }
    }
    return (($targets | Sort-Object) -join ',')
}
$timer.Add_Tick({
    $editors = @(Get-Process -Name codeblocks -ErrorAction SilentlyContinue)
    if ($editors.Count) { $script:cbSeen = $true }
    elseif ($script:cbSeen) { $form.Close(); return }
    $previous = $script:runKey
    $script:runKey = Get-RunKey $editors
    if ($script:runKey -and $script:runKey -ne $previous) {
        if ($script:lastLogState -eq 'warning' -and (Get-Date) -lt $script:lastLogTime.AddSeconds(5)) {
            Show-State 'warning' 'build warning'
        } else { Show-State 'ok' 'running...' }
    }
    if (($previous -and -not $script:runKey) -or
        (-not $script:runKey -and (Get-Date) -ge $script:reactionUntil)) {
        Show-State 'idle' 'waiting...'
    }
    $log = Get-ChildItem -Path $ProjectsDir -Filter '*_build_log.html' -Recurse -ErrorAction SilentlyContinue |
           Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $log -or $log.LastWriteTime -le $script:lastSeen) { return }
    $txt = Get-Content $log.FullName -Raw -ErrorAction SilentlyContinue
    if (-not $txt) { return }
    $plain = $txt -replace '<[^>]+>', ' '
    $errs = 0; $warns = 0
    $m = [regex]::Matches($plain, '(\d+)\s+error\(s\),\s*(\d+)\s+warning\(s\)')
    if ($m.Count -gt 0) {
        $last = $m[$m.Count - 1]
        $errs = [int]$last.Groups[1].Value; $warns = [int]$last.Groups[2].Value
    } elseif ($plain -match 'error:') { $errs = 1 }
    elseif ($plain -match 'warning:') { $warns = 1 }
    elseif ($plain -notmatch '</html>') { return }
    $script:lastSeen = $log.LastWriteTime
    $script:lastLogTime = Get-Date
    $script:lastLogState = if ($warns -and -not $errs) { 'warning' } else { 'idle' }
    $script:reactionUntil = (Get-Date).AddSeconds(3)
    if ($errs -gt 0)      { Show-State 'error'   "$errs error(s)" }
    elseif ($warns -gt 0) { Show-State 'warning' "$warns warning(s)" }
    else                  { Show-State 'ok'      'build ok' }
})
$timer.Start()

[void]$form.ShowDialog()
foreach ($p in $pics.Values) { if ($p) { $p.Dispose() } }
