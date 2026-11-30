# tests/Core.Tests.ps1: folders, settings, presets, the switch grid and the game environment.
# Works on temp files only.

$folders = [ordered]@{ Root = "Q:\wl work"; GameDir = "Q:\games\Game Files"; SourceDir = ""; FidelityFxDir = ""; DataDir = "Q:\wl work\data"; CacheDir = "Q:\wl work\cache" }

# ---------------------------------------------------------------- presets

$presets = Get-WhiplashPresets
Assert-Equal @("Team default (Series X, ray tracing on)", "Team safe mode", "Ray tracing off (faster)", "Series S (low memory)") @($presets.Keys) "four presets, Team default first"
$team = [ordered]@{
    VICTORY_TEXTURE_NO_WAIT = "1"; VICTORY_RELAY = "2"; VICTORY_WIDE_BACK = "1"; VICTORY_CARD_REHASH_RUNS = "1"
    VICTORY_JOIN_COPIES = "1"; VICTORY_INDIRECT_WINDOW = "1"; VICTORY_RELAY_COPY = "1"; VICTORY_CARD_STEPS = "2"
    VICTORY_INDIRECT_BATCH = "2"; VICTORY_MAP_THREADS = "1"; VICTORY_TITLE_PRIORITIES = "0"; VICTORY_CARD_AWAKE = "1"
    VICTORY_SHOW_AFTER = "1"; VICTORY_AMBIENT = "0.8"; VICTORY_THIN = "1"; VICTORY_JOIN_PARTS = "8"; VICTORY_UPLOAD_AHEAD = "1"
}
$safe = [ordered]@{}
foreach ($k in $team.Keys) { if ($k -notin "VICTORY_THIN", "VICTORY_JOIN_PARTS", "VICTORY_UPLOAD_AHEAD") { $safe[$k] = $team[$k] } }
$safe.VICTORY_UNDER_WIDE = "0"; $safe.VICTORY_LAND_ECHO = "0"
function Get-TableText($Table) { (@($Table.Keys | Sort-Object | ForEach-Object { "$_=$($Table[$_])" })) -join ";" }

# Per preset: console, ray tracing, its switches, and the environment size (grid + BVH_BUILDER
# when ray tracing + LOG + the three folders).
$wantPreset = [ordered]@{
    "Team default (Series X, ray tracing on)" = @("series-x", $true, $team, 22)
    "Team safe mode"                          = @("series-x", $true, $safe, 21)
    "Ray tracing off (faster)"                = @("series-x", $false, $team, 21)
    "Series S (low memory)"                   = @("series-s", $true, $team, 22)
}
$s = New-WhiplashSettings
foreach ($name in $wantPreset.Keys) {
    $w = $wantPreset[$name]
    Set-SettingsPreset -Settings $s -Preset $name
    Assert-Equal $w[0] $s.Console "${name}: console"
    Assert-Equal $w[1] $s.RayTracing "${name}: ray tracing"
    Assert-Equal (Get-TableText $w[2]) (Get-TableText (Get-GridTable $s)) "${name}: exactly play.ps1's switch set"
    $e = Get-GameEnvironment $s $folders
    Assert-Equal $w[3] $e.Count "${name}: environment size"
    Assert-Equal ($(if ($w[1]) { "1" } else { "-" })) ($(if ($e.Contains("VICTORY_BVH_BUILDER")) { $e["VICTORY_BVH_BUILDER"] } else { "-" })) "${name}: BVH_BUILDER follows ray tracing"
    Assert-False ($e.Contains("VICTORY_D3D12_DRED")) "${name}: no DRED without Advanced logging"
    Assert-False (Test-PresetModified $s) "${name}: a fresh preset is not modified"
    Assert-Equal 0 @(Get-SettingsProblems $s).Count "${name}: launchable"
}
Assert-Equal "Not the team's target (Series X)" $presets["Series S (low memory)"].Note "Series S says it is not the target"
foreach ($dropped in "VICTORY_SKIP_MOVIES", "VICTORY_AMBIENT_FLOOR", "VICTORY_AMBIENT_AIR") {
    Assert-False ((Get-GameEnvironment (New-WhiplashSettings) $folders).Contains($dropped)) "$dropped is not passed"
}
Assert-Throws { Set-SettingsPreset -Settings (New-WhiplashSettings) -Preset "Recommended (ray tracing on)" } "an unknown preset name throws"

# ---------------------------------------------------------------- defaults and environment

$d = New-WhiplashSettings
Assert-Equal "Team default (Series X, ray tracing on)" $d.Preset "default preset"
Assert-Equal "series-x" $d.Console "Series X is the default"
Assert-True ($d.RayTracing -and -not $d.AdvancedLogging -and $d.LogLevel -eq "warn") "defaults: ray tracing on, advanced logging off, log warn"
Assert-True ($d.KeepLogs -eq $false -and $d.Evidence -eq $false) "run logs and evidence are off by default"
Assert-True ($d.SaveChoice -eq "keep" -and $d.ShotEvery -eq 30 -and $d.GuardOn -and $d.GuardGB -eq 0.6 -and $d.DisclaimerAccepted -eq "") "default launcher options"
Assert-Equal @("C:\cgbj\prtest\lock") @($d.LockFiles) "the PR tester's lock is watched by default"
Assert-True ($d.BackupOn -eq $true -and $d.BackupKeep -eq 10) "saves are backed up by default, the newest 10 kept"
$e = Get-GameEnvironment $d $folders
Assert-Equal "warn" $e["VICTORY_LOG"] "log level reaches VICTORY_LOG"
Assert-Equal $folders.GameDir $e["VICTORY_GAME_DIR"] "VICTORY_GAME_DIR is the game folder"
Assert-Equal $folders.CacheDir $e["VICTORY_CACHE_DIR"] "VICTORY_CACHE_DIR is the cache folder"
Assert-Equal $folders.DataDir $e["VICTORY_DATA_DIR"] "VICTORY_DATA_DIR is the data folder"
Assert-False ($e.Contains("VICTORY_FIDELITYFX_DIR")) "no FIDELITYFX_DIR while the folder is empty"
Assert-False ($e.Contains("VICTORY_PIPELINE_BOOK")) "no PIPELINE_BOOK unless asked"
$withFx = [ordered]@{}; foreach ($k in $folders.Keys) { $withFx[$k] = $folders[$k] }
$withFx.FidelityFxDir = "Q:\fx [sdk]"
Assert-Equal "Q:\fx [sdk]" (Get-GameEnvironment $d $withFx)["VICTORY_FIDELITYFX_DIR"] "FIDELITYFX_DIR when the folder is set"
$d.AdvancedLogging = $true; $d.LogLevel = "info"
$e = Get-GameEnvironment $d $folders
Assert-True ($e["VICTORY_LOG"] -eq "warn" -and -not $e.Contains("VICTORY_D3D12_DRED")) "run logs off: Advanced logging and Log level info do not raise VICTORY_LOG"
Assert-False (Test-FpsLogged $d) "run logs off: no fps from the log"
$d.AdvancedLogging = $false
Assert-Equal "warn" (Get-GameEnvironment $d $folders)["VICTORY_LOG"] "run logs off: Log level info alone does not either"
$d.KeepLogs = $true; $d.AdvancedLogging = $true
$e = Get-GameEnvironment $d $folders
Assert-True ($e["VICTORY_LOG"] -eq "debug" -and $e["VICTORY_D3D12_DRED"] -eq "light") "Advanced logging: LOG=debug and D3D12_DRED=light"
Assert-True (Test-FpsLogged $d) "run logs on with Advanced logging: fps from the log"
$d.AdvancedLogging = $false; $d.RecordPipelines = $true
$e = Get-GameEnvironment $d $folders
Assert-True ($e["VICTORY_LOG"] -eq "info" -and -not $e.Contains("VICTORY_D3D12_DRED") -and $e["VICTORY_PIPELINE_BOOK"] -eq "1") "logging off uses the Log level; Record pipelines sets PIPELINE_BOOK"
Assert-True (Test-FpsLogged $d) "run logs on with Log level info: fps from the log"
$d.LogLevel = "warn"
Assert-False (Test-FpsLogged $d) "run logs on with Log level warn: no fps"
Assert-Equal "run `"Q:\games\Game Files\game_scarlett_master.exe`" --console series-x --execute" (Get-GameArguments (New-WhiplashSettings) $folders) "victory.exe command line"

# ---------------------------------------------------------------- grid rules

foreach ($good in "VICTORY_FOO", "VICTORY_A1_B2", "VICTORY_X") { Assert-True (Test-SwitchName $good) "accepts $good" }
foreach ($bad in "victory_foo", "VICTORY_", "VICTORY_Foo", "FOO", "VICTORY_A B", "VICTORY_A-B", " VICTORY_A", "XVICTORY_A") { Assert-False (Test-SwitchName $bad) "rejects '$bad'" }
$bad = New-WhiplashSettings
$bad.Switches = @(
    (New-SwitchRow "VICTORY_THIN" "1"), (New-SwitchRow "victory_thin" "1"), (New-SwitchRow "VICTORY_GAME_DIR" "D:\x"),
    (New-SwitchRow "VICTORY_THIN" "0"), (New-SwitchRow "" "5"), (New-SwitchRow "VICTORY_EMPTY" ""), (New-SwitchRow "" ""))
$bad.GuardGB = 0; $bad.Console = "ps5"
$problems = @(Get-SettingsProblems $bad)
Assert-Equal 7 $problems.Count "7 problems in bad settings ($($problems -join ' | '))"
Assert-True (($problems -join " ") -match [regex]::Escape((Get-SwitchNamePattern))) "the bad-name message shows the pattern"
foreach ($reserved in @((Get-ReservedSwitches).Keys)) {
    $r = New-WhiplashSettings
    $r.Switches = @($r.Switches) + (New-SwitchRow $reserved "1")
    $p = @(Get-SettingsProblems $r)
    Assert-True ($p.Count -eq 1 -and $p[0] -match "cannot be set here") "$reserved is refused in the grid"
}
Assert-Equal @("VICTORY_GAME_DIR", "VICTORY_CACHE_DIR", "VICTORY_DATA_DIR", "VICTORY_FIDELITYFX_DIR", "VICTORY_BVH_BUILDER", "VICTORY_LOG", "VICTORY_D3D12_DRED") @((Get-ReservedSwitches).Keys) "the reserved names"
$any = New-WhiplashSettings
$any.Switches = @($any.Switches) + (New-SwitchRow "VICTORY_SKIP_MOVIES" "1")
Assert-Equal 0 @(Get-SettingsProblems $any).Count "any other VICTORY_ name is accepted (SKIP_MOVIES is no longer reserved)"

# ---------------------------------------------------------------- preset modified and custom rows

$m = New-WhiplashSettings
Assert-Equal 0 @(Get-CustomSwitchRows $m).Count "a fresh preset has no custom rows"
$m.Switches = @(@($m.Switches) | Sort-Object Name)
Assert-False (Test-PresetModified $m) "row order does not count as a change"
$m.Switches = @($m.Switches) + (New-SwitchRow "VICTORY_EXTRA" "2") + (New-SwitchRow "" "")
Assert-True (Test-PresetModified $m) "an added row is a change"
$custom = @(Get-CustomSwitchRows $m)
Assert-True ($custom.Count -eq 1 -and $custom[0].Name -eq "VICTORY_EXTRA") "the added row is custom"
$m = New-WhiplashSettings
($m.Switches | Where-Object { $_.Name -eq "VICTORY_RELAY" }).Value = "1"
Assert-True (Test-PresetModified $m) "a changed value is a change"
Assert-Equal "VICTORY_RELAY" (@(Get-CustomSwitchRows $m))[0].Name "a changed value is custom"
$m = New-WhiplashSettings
$m.Switches = @($m.Switches | Where-Object { $_.Name -ne "VICTORY_THIN" })
Assert-True (Test-PresetModified $m) "a removed row is a change"
Assert-Equal 0 @(Get-CustomSwitchRows $m).Count "a removed row is not custom (nothing to drop)"

# ---------------------------------------------------------------- settings file

$dir = New-TempDir "settings [x]"
$path = [IO.Path]::Combine($dir, "whiplash-settings.json")
$legacy = [IO.Path]::Combine($dir, "launcher-settings.json")
$none = Read-WhiplashSettings $path $legacy
Assert-True ($none.Source -eq "defaults" -and $none.FellBack.Count -eq 0 -and $none.Settings.Preset -eq (Get-DefaultPresetName)) "no file gives the defaults"

$mod = New-WhiplashSettings
Set-SettingsPreset -Settings $mod -Preset "Series S (low memory)"
$mod.Exe = "Q:\elsewhere [1]\victory.exe"; $mod.RayTracing = $false; $mod.KeepLogs = $true; $mod.AdvancedLogging = $true; $mod.LogLevel = "info"
$mod.SaveChoice = "reset"; $mod.Evidence = $false; $mod.ShotEvery = 15; $mod.GuardOn = $false; $mod.GuardGB = 1.2
$mod.RecordPipelines = $true; $mod.DisclaimerAccepted = "1.0.0"
$mod.LockFiles = [string[]]@("Q:\jobs\a.lock", "Q:\other [x]\busy"); $mod.BackupOn = $false; $mod.BackupKeep = 3
$mod.Switches = @($mod.Switches) + (New-SwitchRow "VICTORY_EXTRA" "2")
Save-WhiplashSettings $mod $path
$back = Read-WhiplashSettings $path $legacy
Assert-Equal "file" $back.Source "the new file is read"
Assert-Equal 0 $back.FellBack.Count "a good file falls back on nothing ($($back.FellBack -join ' | '))"
Assert-Equal ($mod | ConvertTo-Json -Depth 4) ($back.Settings | ConvertTo-Json -Depth 4) "settings round trip"
Assert-Equal "2" (Get-GameEnvironment $back.Settings $folders)["VICTORY_EXTRA"] "an extra switch survives the round trip"
$one = New-WhiplashSettings
$one.Switches = @((New-SwitchRow "VICTORY_ONLY" "1"))
Save-WhiplashSettings $one $path
Assert-Equal 1 @((Read-WhiplashSettings $path).Settings.Switches).Count "a one-row grid stays a list"
Assert-True ([IO.File]::ReadAllText($path) -match '"LockFiles":\s*\[') "one lock file is written as a list"
Assert-Equal @("C:\cgbj\prtest\lock") @((Read-WhiplashSettings $path).Settings.LockFiles) "and reads back as one"
$one.LockFiles = [string[]]@()
Save-WhiplashSettings $one $path
$noLocks = Read-WhiplashSettings $path
Assert-True ($noLocks.FellBack.Count -eq 0 -and @($noLocks.Settings.LockFiles).Count -eq 0) "an empty lock list stays empty (no lock watched)"

[IO.File]::WriteAllText($path, "{ not json")
$broken = Read-WhiplashSettings $path $legacy
Assert-True ($broken.FellBack.Count -eq 1 -and $broken.Settings.Preset -eq (Get-DefaultPresetName)) "an unreadable file gives the defaults and says so"

# Out of range or of the wrong kind: each falls back on its own, the rest is kept.
$odd = [ordered]@{
    Exe = "relative\victory.exe"; Preset = "Team safe mode"; Console = "ps5"; RayTracing = "yes"; AdvancedLogging = 1
    LogLevel = "trace"; SaveChoice = "wipe"; Evidence = $false; ShotEvery = 0; GuardOn = $false; GuardGB = 99
    RecordPipelines = $true; DisclaimerAccepted = 7; Switches = @(@{ Name = "VICTORY_A"; Value = "1" }, "junk")
}
[IO.File]::WriteAllText($path, ($odd | ConvertTo-Json -Depth 4))
$r = Read-WhiplashSettings $path
$fb = $r.Settings
$want = New-WhiplashSettings
Assert-Equal "Team safe mode" $fb.Preset "a good preset is kept beside bad fields"
Assert-True ($fb.Exe -eq "" -and $fb.Console -eq "series-x" -and $fb.RayTracing -eq $true -and $fb.AdvancedLogging -eq $false) "bad Exe, Console, RayTracing, AdvancedLogging fall back"
Assert-True ($fb.LogLevel -eq "warn" -and $fb.SaveChoice -eq $want.SaveChoice -and $fb.ShotEvery -eq 30 -and $fb.GuardGB -eq 0.6 -and $fb.DisclaimerAccepted -eq "") "bad LogLevel, SaveChoice, ShotEvery, GuardGB, DisclaimerAccepted fall back"
Assert-True ($fb.Evidence -eq $false -and $fb.GuardOn -eq $false -and $fb.RecordPipelines -eq $true) "good fields beside them are kept"
Assert-Equal 10 $r.FellBack.Count "each fallback and the junk row are listed ($($r.FellBack -join ' | '))"
Assert-True (@($fb.Switches).Count -eq 1 -and $fb.Switches[0].Name -eq "VICTORY_A") "a junk grid row is dropped, the good one kept"
foreach ($edge in @(@("ShotEvery", 600, 600), @("ShotEvery", 601, 30), @("ShotEvery", 2.5, 30), @("GuardGB", 0.1, 0.1), @("GuardGB", 0.05, 0.6), @("GuardGB", 16, 16),
        @("BackupKeep", 1, 1), @("BackupKeep", 50, 50), @("BackupKeep", 0, 10), @("BackupKeep", 51, 10), @("BackupKeep", 2.5, 10), @("BackupKeep", '"5"', 10),
        @("BackupOn", "false", $false), @("BackupOn", '"no"', $true), @("KeepLogs", "true", $true), @("KeepLogs", '"yes"', $false), @("KeepLogs", "1", $false))) {
    [IO.File]::WriteAllText($path, ("{ `"$($edge[0])`": $($edge[1]) }"))
    Assert-Equal $edge[2] (Read-WhiplashSettings $path).Settings[$edge[0]] "$($edge[0]) $($edge[1]) loads as $($edge[2])"
}
[IO.File]::WriteAllText($path, '{ "GuardOn": false, "Evidence": true }')
$noKeep = Read-WhiplashSettings $path
Assert-True ($noKeep.Settings.KeepLogs -eq $false -and $noKeep.FellBack.Count -eq 0) "a settings file without KeepLogs loads it as off, without a fallback note"

# Machine locks: a list of full paths; anything else falls back to the default list.
$defaultLocks = (Get-DefaultLockFiles) -join "|"
$lockCases = [ordered]@{
    '"Q:\\one.lock"'                   = "a single string, not a list"
    '["relative\\lock"]'               = "a relative path"
    '["Q:\\ok.lock", 5]'               = "a number in the list"
    '["Q:\\a\tb.lock"]'               = "a tab in a path"
    ('[' + ((1..21 | ForEach-Object { '"Q:\\l' + $_ + '"' }) -join ",") + ']') = "more than 20 paths"
}
foreach ($json in $lockCases.Keys) {
    [IO.File]::WriteAllText($path, ('{ "LockFiles": ' + $json + ' }'))
    $lr = Read-WhiplashSettings $path
    Assert-True ((@($lr.Settings.LockFiles) -join "|") -eq $defaultLocks -and $lr.FellBack.Count -eq 1) "LockFiles with $($lockCases[$json]) falls back to the default, and says so"
}
[IO.File]::WriteAllText($path, '{ "LockFiles": ["Q:\\a.lock", "Q:\\b [1]\\lock"] }')
Assert-Equal @("Q:\a.lock", "Q:\b [1]\lock") @((Read-WhiplashSettings $path).Settings.LockFiles) "a good lock list is kept"
$bk = New-WhiplashSettings
$bk.BackupKeep = 0; $bk.LockFiles = [string[]]@("relative.lock")
$bkp = @(Get-SettingsProblems $bk)
Assert-True ($bkp.Count -eq 2 -and ($bkp -join " ") -match "save backups" -and ($bkp -join " ") -match "Machine lock") "a bad keep count and a bad lock path are launch problems ($($bkp -join ' | '))"

# The old launcher's file, read once while the new file is missing.
Remove-Item -LiteralPath $path -Force
$old = [ordered]@{
    Exe = "Q:\work\builds\build-1\victory.exe"; Preset = "Recommended (ray tracing on)"; Console = "series-s"; RayTracing = $false
    SkipMovies = $true; LightFloor = $true; LightFloorShare = 0.5; LogLevel = "info"
    SaveChoice = "reset"; Evidence = $true; ShotEvery = 20; GuardOn = $true; GuardGB = 0.8
    Switches = @(@{ Name = "VICTORY_AMBIENT_AIR"; Value = "1.5" })
}
[IO.File]::WriteAllText($legacy, ($old | ConvertTo-Json -Depth 4))
$mig = Read-WhiplashSettings $path $legacy
$ms = $mig.Settings
Assert-Equal "legacy" $mig.Source "the old file is read when the new one is missing"
Assert-True ($ms.Preset -eq (Get-DefaultPresetName) -and $ms.Console -eq "series-x" -and $ms.RayTracing) "an old preset becomes the Team default, Series X, ray tracing on"
Assert-False (Test-PresetModified $ms) "an old preset brings the Team default's grid"
Assert-True ($ms.KeepLogs -eq $false -and $ms.Evidence -eq $true) "a file from before Save run logs loads with it off, and keeps its saved Evidence"
Assert-True ($ms.Exe -eq $old.Exe -and $ms.LogLevel -eq "info" -and $ms.SaveChoice -eq "reset" -and $ms.ShotEvery -eq 20 -and $ms.GuardGB -eq 0.8) "the old launcher options are kept"
Assert-True (($mig.FellBack -join " ") -match "no longer exists") "the preset change is reported"
Assert-False ($ms.Contains("SkipMovies") -or $ms.Contains("LightFloor")) "dropped fields are not carried over"
Save-WhiplashSettings $ms $path
Assert-Equal "file" (Read-WhiplashSettings $path $legacy).Source "once the new file exists the old one is ignored"

# ---------------------------------------------------------------- folders

$defaults = Get-DefaultFolders
Assert-Equal (Get-FolderKeys) @($defaults.Keys) "default folders have every key"
Assert-Equal "C:\Whiplash" $defaults.Root "default work folder"
Assert-Equal ([IO.Path]::Combine([Environment]::GetFolderPath("Desktop"), "Game Files")) $defaults.GameDir "default game folder is 'Game Files' on the desktop"
Assert-True ($defaults.SourceDir -eq "" -and $defaults.FidelityFxDir -eq "") "source and FidelityFX folders start empty"
Assert-True ($defaults.DataDir -eq "C:\Whiplash\data" -and $defaults.CacheDir -match '^C:\\Whiplash\\cache(-pareto)?$') "data and cache follow the work folder"
Assert-Equal "D:\work" (Format-FolderPath ' "D:\work\" ') "folder paths are trimmed"
Assert-Equal "D:\" (Format-FolderPath "D:\") "a drive root keeps its backslash"
Assert-Equal 0 @(Get-FolderProblems $defaults).Count "default folders are usable"
$badFolders = [ordered]@{ Root = "wl"; GameDir = ""; SourceDir = "rel"; FidelityFxDir = ""; DataDir = "D:\a|b"; CacheDir = "D:\x:y" }
Assert-Equal 5 @(Get-FolderProblems $badFolders).Count "relative, empty and forbidden-character folders are refused; empty optional ones are not"
Assert-False (Test-FullFolderPath "Q:\games`tx\Game Files") "a folder with a tab in it is refused ([IO.Path]::Combine throws on it)"
Assert-False (Test-FullFolderPath "Q:\games$([char]1)") "a folder with any control character is refused"

$fdir = New-TempDir "folders"
$root = [IO.Path]::Combine($fdir, "work [a]")
[void][IO.Directory]::CreateDirectory($root)
$fresh = Resolve-FolderDefaults ([ordered]@{ Root = $root; DataDir = ""; CacheDir = "" })
Assert-Equal ([IO.Path]::Combine($root, "cache")) $fresh.CacheDir "a new work folder gets cache"
[void][IO.Directory]::CreateDirectory([IO.Path]::Combine($root, "cache-pareto"))
$kept = Resolve-FolderDefaults ([ordered]@{ Root = $root; DataDir = ""; CacheDir = "" })
Assert-Equal ([IO.Path]::Combine($root, "cache-pareto")) $kept.CacheDir "an existing cache-pareto is kept"
Assert-Equal "D:\own cache" (Resolve-FolderDefaults ([ordered]@{ Root = $root; DataDir = "D:\d"; CacheDir = "D:\own cache" })).CacheDir "a set cache folder is kept"

$fpath = [IO.Path]::Combine($fdir, "whiplash-folders.json")
$flegacy = [IO.Path]::Combine($fdir, "launcher-folders.json")
$nf = Read-WhiplashFolders $fpath $flegacy
Assert-True ($nf.Source -eq "defaults" -and $nf.Notes.Count -eq 0 -and $nf.Folders.Root -eq "C:\Whiplash") "no folders file gives the defaults"
$all = [ordered]@{ Root = $root; GameDir = "Q:\games [x]\Game Files"; SourceDir = "Q:\src\belo-amd"; FidelityFxDir = "Q:\fx"; DataDir = "Q:\data"; CacheDir = "Q:\cache" }
Save-WhiplashFolders $all $fpath
$rt = Read-WhiplashFolders $fpath $flegacy
Assert-Equal ($all | ConvertTo-Json) ($rt.Folders | ConvertTo-Json) "folders round trip"
Assert-True ($rt.Source -eq "file" -and $rt.Notes.Count -eq 0) "the folders file is read without notes"
[IO.File]::WriteAllText($fpath, '{ "Root": "relative\\path", "GameDir": "Q:\\g" }')
$half = Read-WhiplashFolders $fpath
Assert-True ($half.Folders.Root -eq "C:\Whiplash" -and $half.Folders.GameDir -eq "Q:\g" -and $half.Notes.Count -eq 1) "an unusable folder falls back on its own and is reported"
[IO.File]::WriteAllText($fpath, '{ "Root": "Q:\\wl\tx", "GameDir": "Q:\\g\tames" }')
$tabbed = $null
Assert-NoThrow { $script:tabbed = Read-WhiplashFolders $fpath } "a folders file with a tab in a path is read without throwing"
Assert-True ($null -ne $tabbed -and $tabbed.Folders.Root -eq "C:\Whiplash" -and $tabbed.Folders.GameDir -eq (Get-DefaultFolders).GameDir -and $tabbed.Notes.Count -eq 2) "and those folders fall back to the defaults, each reported"
[IO.File]::WriteAllText($fpath, "{ not json")
$bf = Read-WhiplashFolders $fpath
Assert-True ($bf.Folders.Root -eq "C:\Whiplash" -and $bf.Notes.Count -eq 1) "an unreadable folders file gives the defaults and says so"
Remove-Item -LiteralPath $fpath -Force
[IO.File]::WriteAllText($flegacy, ((@{ Root = "$root\"; GameDir = "Q:\old\Game Files" }) | ConvertTo-Json))
$lf = Read-WhiplashFolders $fpath $flegacy
Assert-Equal "legacy" $lf.Source "launcher-folders.json is read when the new file is missing"
Assert-True ($lf.Folders.Root -eq $root -and $lf.Folders.GameDir -eq "Q:\old\Game Files" -and $lf.Folders.CacheDir -eq [IO.Path]::Combine($root, "cache-pareto") -and $lf.Folders.DataDir -eq [IO.Path]::Combine($root, "data")) "an old folders file keeps its folders and its cache-pareto"

$wp = Get-WhiplashPaths $all
Assert-True ($wp.BuildsDir -eq "$root\builds" -and $wp.RunsDir -eq "$root\runs" -and $wp.SettingsPath -eq "$root\whiplash-settings.json" -and $wp.LegacySettingsPath -eq "$root\launcher-settings.json") "builds, runs and settings follow the work folder"
Assert-Equal "Q:\games [x]\Game Files\game_scarlett_master.exe" $wp.GameExe "the game exe follows the game folder"
Assert-True ($wp.OwnLock -eq "$root\whiplash.lock" -and $wp.BackupsDir -eq "$root\save-backups") "whiplash.lock and save-backups sit in the work folder"
Assert-Equal "" (Find-LegacyRoot ([IO.Path]::Combine($fdir, "nothing"))) "no old work folder found"
[void][IO.Directory]::CreateDirectory([IO.Path]::Combine($root, "builds"))
Assert-Equal $root (Find-LegacyRoot $root) "an old work folder with builds is offered"

$existingGame = [IO.Path]::Combine($fdir, "ExistingGame")
[void][IO.Directory]::CreateDirectory($existingGame)
$missingGame = [IO.Path]::Combine($fdir, "MissingGame")
$fExist = [ordered]@{ Root = $root; GameDir = $existingGame; SourceDir = ""; FidelityFxDir = ""; DataDir = ""; CacheDir = "" }
$fMiss = [ordered]@{ Root = $root; GameDir = $missingGame; SourceDir = ""; FidelityFxDir = ""; DataDir = ""; CacheDir = "" }
$sDefault = New-WhiplashSettings
Assert-Equal ([IO.Path]::Combine($existingGame, "logs")) (Get-SuggestedLogsDir $fExist $sDefault) "Get-SuggestedLogsDir suggests <GameDir>\logs when GameDir exists and LogsDir is unset"
Assert-Equal ([IO.Path]::Combine($root, "runs")) (Get-SuggestedLogsDir $fMiss $sDefault) "Get-SuggestedLogsDir falls back to <Root>\runs when GameDir does not exist"
Assert-Equal ([IO.Path]::Combine($root, "runs")) (Get-RunsDir $fExist $sDefault) "Get-RunsDir uses <Root>\runs while LogsDir is unset"
$sCustom = New-WhiplashSettings
$sCustom.LogsDir = "Q:\custom\logs"
Assert-Equal "Q:\custom\logs" (Get-SuggestedLogsDir $fExist $sCustom) "Get-SuggestedLogsDir respects saved custom LogsDir"
Assert-Equal "Q:\custom\logs" (Get-RunsDir $fExist $sCustom) "Get-RunsDir uses saved custom LogsDir"

$resModes = Get-WhiplashResolutions
Assert-Equal 7 $resModes.Count "seven resolution modes are defined"
Assert-Equal "default" @($resModes.Keys)[0] "default is the first resolution mode"
$sRes = New-WhiplashSettings
Assert-Equal "default" $sRes.Resolution "Resolution defaults to 'default'"
$eDefault = Get-GameEnvironment $sRes $folders
Assert-False ($eDefault.Contains("VICTORY_OUTPUT") -or $eDefault.Contains("VICTORY_RENDER_SCALE")) "default resolution adds neither VICTORY_OUTPUT nor VICTORY_RENDER_SCALE"
$sRes.Resolution = "720p-1080p"
$e720 = Get-GameEnvironment $sRes $folders
Assert-True ($e720["VICTORY_OUTPUT"] -eq "1920x1080" -and -not $e720.Contains("VICTORY_RENDER_SCALE")) "720p-1080p sets VICTORY_OUTPUT=1920x1080 and omits VICTORY_RENDER_SCALE"
$sRes.Resolution = "1440p-native"
$e1440 = Get-GameEnvironment $sRes $folders
Assert-True ($e1440["VICTORY_OUTPUT"] -eq "2560x1440" -and $e1440["VICTORY_RENDER_SCALE"] -eq "1.0") "1440p-native sets VICTORY_OUTPUT=2560x1440 and VICTORY_RENDER_SCALE=1.0"
$sRes.Resolution = "4k-native"
$e4k = Get-GameEnvironment $sRes $folders
Assert-True ($e4k["VICTORY_OUTPUT"] -eq "3840x2160" -and $e4k["VICTORY_RENDER_SCALE"] -eq "1.0") "4k-native sets VICTORY_OUTPUT=3840x2160 and VICTORY_RENDER_SCALE=1.0"
[IO.File]::WriteAllText($path, '{ "Resolution": "1440p-native" }')
Assert-Equal "1440p-native" (Read-WhiplashSettings $path).Settings.Resolution "valid Resolution loads from settings"
[IO.File]::WriteAllText($path, '{ "Resolution": "8k-invalid" }')
Assert-Equal "default" (Read-WhiplashSettings $path).Settings.Resolution "invalid Resolution falls back to default"

# ---------------------------------------------------------------- NVIDIA builds and WHIPLASH_* aliases

Assert-True (Test-NvidiaBuildExe "C:\Whiplash\builds\nv1\whiplash-nvidia.exe") "Test-NvidiaBuildExe matches whiplash-nvidia.exe"
Assert-True (Test-NvidiaBuildExe "D:\src\target\release\WHIPLASH-NVIDIA.EXE") "Test-NvidiaBuildExe is case-insensitive"
Assert-True (Test-NvidiaBuildExe "D:\builds\whiplash-nvidia-diag.exe") "Test-NvidiaBuildExe matches whiplash-nvidia-*.exe"
Assert-False (Test-NvidiaBuildExe "C:\Whiplash\builds\amd\victory.exe") "Test-NvidiaBuildExe rejects victory.exe"
Assert-False (Test-NvidiaBuildExe "") "Test-NvidiaBuildExe rejects empty string"

$nvSet = New-WhiplashSettings
$nvSet.Exe = "Q:\builds\nv\whiplash-nvidia.exe"
Assert-Equal 'play "Q:\games\Game Files"' (Get-GameArguments $nvSet $folders) "whiplash-nvidia.exe launches with play <GameDir>"
$driveRootFolders = [ordered]@{ Root = "Q:\wl"; GameDir = "D:\"; SourceDir = ""; FidelityFxDir = ""; DataDir = "Q:\d"; CacheDir = "Q:\c" }
Assert-Equal 'play "D:\."' (Get-GameArguments $nvSet $driveRootFolders) "whiplash-nvidia.exe escapes drive root safely"
$amdSet = New-WhiplashSettings
$amdSet.Exe = "Q:\builds\amd\victory.exe"
Assert-Equal 'run "Q:\games\Game Files\game_scarlett_master.exe" --console series-x --execute' (Get-GameArguments $amdSet $folders) "victory.exe keeps run <GameExe> --console <profile> --execute"

$plainEnv = Get-GameEnvironment $amdSet $folders
Assert-Equal 0 @($plainEnv.Keys | Where-Object { $_ -clike "WHIPLASH_*" }).Count "default Get-GameEnvironment emits no WHIPLASH_* keys"
$nvEnv = Get-GameEnvironment $nvSet $folders -WhiplashAliases
Assert-Equal $folders.GameDir $nvEnv["WHIPLASH_GAME_DIR"] "WHIPLASH_GAME_DIR mirrors VICTORY_GAME_DIR"
Assert-Equal $folders.CacheDir $nvEnv["WHIPLASH_CACHE_DIR"] "WHIPLASH_CACHE_DIR mirrors VICTORY_CACHE_DIR"
Assert-Equal $folders.DataDir $nvEnv["WHIPLASH_DATA_DIR"] "WHIPLASH_DATA_DIR mirrors VICTORY_DATA_DIR"
Assert-Equal "1" $nvEnv["WHIPLASH_BVH_BUILDER"] "WHIPLASH_BVH_BUILDER mirrors VICTORY_BVH_BUILDER"
Assert-Equal "series-x" $nvEnv["WHIPLASH_CONSOLE"] "WHIPLASH_CONSOLE carries console profile"
Assert-Equal "series-x" $nvEnv["VICTORY_CONSOLE"] "VICTORY_CONSOLE carries console profile"
$vCount = @($nvEnv.Keys | Where-Object { $_ -clike "VICTORY_*" }).Count
$wCount = @($nvEnv.Keys | Where-Object { $_ -clike "WHIPLASH_*" }).Count
Assert-Equal $vCount $wCount "every VICTORY_* key has a matching WHIPLASH_* alias"

Assert-True ((Get-WhiplashVersion) -match '^\d+\.\d+\.\d+') "the launcher version is a version string"
