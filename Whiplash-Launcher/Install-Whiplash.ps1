# Install-Whiplash.ps1: creates 'Whiplash Launcher' shortcuts in the Windows Start Menu
# and on the Desktop pointing to Whiplash-Launcher.exe (or Whiplash.ps1 with a hidden console).
# No administrator permission needed; re-running replaces both shortcuts if you move the folder.
[CmdletBinding()]
param()
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$launcher = Join-Path $PSScriptRoot "Whiplash.ps1"
if (-not [IO.File]::Exists($launcher)) { throw "Whiplash.ps1 is missing from $PSScriptRoot" }

$exe = Join-Path $PSScriptRoot "Whiplash-Launcher.exe"
$powershell = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"
$useExe = [IO.File]::Exists($exe)

$targets = @(
    @{ Name = "Start Menu"; Dir = [Environment]::GetFolderPath("Programs") },
    @{ Name = "Desktop";    Dir = [Environment]::GetFolderPath("Desktop") }
)

$shell = New-Object -ComObject WScript.Shell
foreach ($t in $targets) {
    if ([string]::IsNullOrWhiteSpace($t.Dir)) { continue }
    [void][IO.Directory]::CreateDirectory($t.Dir)
    $path = Join-Path $t.Dir "Whiplash Launcher.lnk"
    $link = $shell.CreateShortcut($path)
    if ($useExe) {
        $link.TargetPath = $exe
        $link.Arguments = ""
        $link.IconLocation = "$exe,0"
    } else {
        $link.TargetPath = $powershell
        # -STA: WPF windows need a single-threaded apartment.
        $link.Arguments = "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File `"$launcher`""
        $link.IconLocation = "$powershell,0"
    }
    $link.WorkingDirectory = $PSScriptRoot
    $link.Description = "Whiplash Launcher"
    $link.Save()

    $check = $shell.CreateShortcut($path)
    "$($t.Name) shortcut: $path"
    "  target: $($check.TargetPath)"
    if ($check.Arguments -ne "") { "  arguments: $($check.Arguments)" }
    "  start in: $($check.WorkingDirectory)"
}
