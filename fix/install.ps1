# America's 10 Most Wanted / Fugitive Hunter: War on Terror (PC, 2004) - Windows 10/11 fix
#
#   Install.cmd                    asks a few questions, Enter accepts the suggested value
#   Uninstall.cmd                  puts every original file back
#
# Without questions:
#   powershell -ExecutionPolicy Bypass -File fix\install.ps1 -Quiet -Game "D:\Games\America's 10 Most Wanted" -Fps 60 -Fov 1.1
#
# The script changes your own A10MW.exe. It checks every byte before writing, and keeps the
# original files in the "_win11fix" folder next to the exe.
param(
  [string]$Game,                # game folder, MAKE folder or A10MW.exe
  [int]$Width, [int]$Height,    # picture size; default: the current desktop resolution
  [int]$WindowWidth,            # picture width in windowed mode; default: two thirds of the screen
  [int]$Fps = 60,               # frame rate limit, 0 = none
  [double]$Fov = 1.1,           # 1.0 = original, 1.1 = 10% wider
  [switch]$ShowFps,             # frame rate counter in the corner
  [switch]$OriginalFightKeys,   # keep the old numpad keys for the fist fights
  [switch]$DesktopShortcuts,
  [switch]$Uninstall,
  [switch]$Quiet
)
$ErrorActionPreference = 'Stop'
$base = 0x400000
$exeSize = 2408448
$knownHash = '9B73455C9DA1D3B01323F0EA312BF8B74C94C504C40C7E6580C3D4BB447C0925'

# Address | original bytes | new bytes. Only plain replacements, the file size does not change.
$patches = @{
  # Closing the window while a video plays left the game running in the background.
  Exit = @'
56BAC0|000000000000000000000000000000000000000000|833D38006300020F85925FEEFF6A00E8DE20FDFFCC
451C13|48FEFFFF|A99E1100
'@
  # Esc skips every cutscene, also the first time. The scene still runs through its own steps, only at once.
  Skip = @'
56BAE0|00000000000000000000000000000000000000000000000000000000000000|833DF839670000750AA1C44C6800E92B47F7FFC745BC01000000E95047F7FF
56BB10|000000000000000000000000000000000000000000|81E100080000833DF8396700007405B900080000C3
4E0219|A1C44C68|E9C2B808
4DF166|75|EB
4E5CF0|81E100080000|E81B5E080090
4E5D00|81E100080000|E80B5E080090
4E6060|81E100080000|E8AB5A080090
4E6070|81E100080000|E89B5A080090
4E64D7|81E100080000|E83456080090
4E64E7|81E100080000|E82456080090
'@
  # Fist fight keys, in the live table and in the "Restore Defaults" table.
  Fight = @'
5C0E84|4800000033000000FFFFFFFF|1C2700001000000048000000
5C0EB4|4D00000053000000FFFFFFFF|1D270000120000004D000000
5C0EE4|5000000039000000FFFFFFFF|390000001E27000050000000
5C0F14|4B000000B5000000FFFFFFFF|2A000000360000004B000000
5C0F44|4C0000009D000000FFFFFFFF|2E0000001D0000004C000000
5C0F74|4700000036000000FFFFFFFF|1300000047000000FFFFFFFF
5C0FA4|3B000000FFFFFFFFFFFFFFFF|3B00000023000000FFFFFFFF
5C1694|4800000033000000FFFFFFFF|1C2700001000000048000000
5C16C4|4D00000053000000FFFFFFFF|1D270000120000004D000000
5C16F4|5000000039000000FFFFFFFF|390000001E27000050000000
5C1724|4B000000B5000000FFFFFFFF|2A000000360000004B000000
5C1754|4C0000009D000000FFFFFFFF|2E0000001D0000004C000000
5C1784|4700000036000000FFFFFFFF|1300000047000000FFFFFFFF
5C17B4|3B000000FFFFFFFFFFFFFFFF|3B00000023000000FFFFFFFF
58F3C8|50756C6C206C656674207472696767657220666F722048656C7000|50726573732048206F7220463120666F722048656C700000000000
'@
}

function Say([string]$text, [string]$color = 'Gray') { Write-Host $text -ForegroundColor $color }
function Ask([string]$text, $default) {
  if ($Quiet) { return $default }
  $a = Read-Host "$text [$default]"
  if ([string]::IsNullOrWhiteSpace($a)) { $default } else { $a.Trim() }
}
function AskNumber([string]$text, [double]$default, [double]$min, [double]$max) {
  $inv = [Globalization.CultureInfo]::InvariantCulture
  while ($true) {
    $n = 0.0
    $ok = [double]::TryParse(([string](Ask $text $default.ToString($inv))).Replace(',', '.'), [Globalization.NumberStyles]::Float, $inv, [ref]$n)
    if ($ok -and $n -ge $min -and $n -le $max) { return $n }
    if ($Quiet) { throw "$text must be between $min and $max." }
    Say "  Please enter a number between $min and $max." Yellow
  }
}
function AskYes([string]$text, [bool]$default) {
  $a = Ask "$text (y/n)" $(if ($default) { 'y' } else { 'n' })
  "$a" -match '^[yYiI1]'
}
function Hex([string]$s) { $b = New-Object byte[] ($s.Length / 2); for ($i = 0; $i -lt $b.Length; $i++) { $b[$i] = [Convert]::ToByte($s.Substring(2 * $i, 2), 16) }; , $b }
function HashOf([string]$path) { (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash }

Add-Type @'
using System; using System.Runtime.InteropServices;
public static class Win11Fix {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short spec, driver, size, extra; public int fields, x, y, orientation, output;
    public short color, duplex, yres, tt, collate; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, hz, a, b, c, d, e, f, g, h; }
  public struct Rect { public int l, t, r, b; }
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int n, ref Mode m);
  [DllImport("user32.dll")] static extern bool AdjustWindowRectExForDpi(ref Rect r, uint style, bool menu, uint ex, uint dpi);
  [DllImport("user32.dll")] static extern bool AdjustWindowRectEx(ref Rect r, uint style, bool menu, uint ex);
  [DllImport("user32.dll")] static extern IntPtr GetDC(IntPtr w); [DllImport("user32.dll")] static extern int ReleaseDC(IntPtr w, IntPtr dc);
  [DllImport("gdi32.dll")] static extern int GetDeviceCaps(IntPtr dc, int n);
  static Mode Get(int n, out bool ok) { var m = new Mode(); m.size = (short)Marshal.SizeOf(typeof(Mode)); ok = EnumDisplaySettingsW(null, n, ref m); return m; }
  public static int[] Desktop() { bool ok; var m = Get(-1, out ok); return ok ? new[] { m.width, m.height } : new[] { 1920, 1080 }; }
  public static bool Supported(int w, int h) { for (int i = 0; ; i++) { bool ok; var m = Get(i, out ok); if (!ok) return false; if (m.width == w && m.height == h) return true; } }
  public static int[] Outer(int w, int h) {
    var dc = GetDC(IntPtr.Zero); int dpi = (int)Math.Round(GetDeviceCaps(dc, 88) * (double)GetDeviceCaps(dc, 118) / Math.Max(1, GetDeviceCaps(dc, 8))); ReleaseDC(IntPtr.Zero, dc);
    var r = new Rect { r = w, b = h };
    try { AdjustWindowRectExForDpi(ref r, 0xCF0000, false, 0, (uint)dpi); } catch (EntryPointNotFoundException) { AdjustWindowRectEx(ref r, 0xCF0000, false, 0); }
    return new[] { r.r - r.l, r.b - r.t }; }
}
'@

function Find-Game([string]$start) {
  $places = @()
  if ($start) { $places = @($start, (Join-Path $start 'MAKE')) }
  else { $up = $PSScriptRoot; for ($i = 0; $i -lt 3 -and $up; $i++) { $places += $up; $places += (Join-Path $up 'MAKE'); $up = Split-Path $up -Parent } }
  foreach ($p in $places) {
    if ((Test-Path -LiteralPath $p -PathType Leaf) -and (Split-Path $p -Leaf) -eq 'A10MW.exe') { return (Split-Path (Convert-Path -LiteralPath $p) -Parent) }
    if (Test-Path -LiteralPath (Join-Path $p 'A10MW.exe')) { return (Convert-Path -LiteralPath $p) }
  }
  if ($start) { throw "A10MW.exe was not found in: $start" }
  if ($Quiet) { throw 'A10MW.exe was not found. Use -Game "folder".' }
  Say 'Please select A10MW.exe in the window that opens (it is in the MAKE folder of the game).' Yellow
  Add-Type -AssemblyName System.Windows.Forms
  $d = New-Object Windows.Forms.OpenFileDialog
  $d.Title = "Select A10MW.exe"; $d.Filter = 'A10MW.exe|A10MW.exe'
  if ($d.ShowDialog() -ne 'OK') { throw 'Cancelled, nothing was changed.' }
  Split-Path $d.FileName -Parent
}

function Restore-Originals([string]$dir) {
  $store = Join-Path $dir '_win11fix'; $list = Join-Path $store 'installed.txt'
  if (-not (Test-Path -LiteralPath $list)) { return $false }
  foreach ($name in [IO.File]::ReadAllLines($list)) {
    if (-not $name -or $name -match '[\\/:]') { continue }
    $old = Join-Path $store $name; $now = Join-Path $dir $name
    if (Test-Path -LiteralPath $old) { Copy-Item -LiteralPath $old -Destination $now -Force }
    elseif (Test-Path -LiteralPath $now) { Remove-Item -LiteralPath $now -Force }
  }
  $true
}

try {
  Say "America's 10 Most Wanted Fix (Windows 10/11)" Cyan
  $dir = Find-Game $Game
  $exe = Join-Path $dir 'A10MW.exe'
  $store = Join-Path $dir '_win11fix'
  Say "Game: $dir"
  if (@(Get-Process A10MW -ErrorAction SilentlyContinue).Count) { throw 'The game is running. Close it first.' }
  $probe = Join-Path $dir '_win11fix.tmp'
  try { [IO.File]::WriteAllText($probe, ''); Remove-Item -LiteralPath $probe -Force }
  catch { throw 'This folder is write protected. Right-click the .cmd file and choose "Run as administrator", or move the game out of "Program Files".' }

  if ($Uninstall) {
    if (-not (Restore-Originals $dir)) { throw 'The fix is not installed here.' }
    foreach ($name in @([IO.File]::ReadAllLines((Join-Path $store 'installed.txt')) + 'installed.txt')) {
      $f = Join-Path $store $name; if ($name -and $name -notmatch '[\\/:]' -and (Test-Path -LiteralPath $f)) { Remove-Item -LiteralPath $f -Force }
    }
    if (-not @(Get-ChildItem -LiteralPath $store -Force).Count) { Remove-Item -LiteralPath $store -Force }
    Say 'Done. The original files are back.' Green
    exit 0
  }

  # --- check the exe before asking anything: the untouched one is either in place or in our backup
  $saved = Join-Path $store 'A10MW.exe'
  $source = if (Test-Path -LiteralPath $saved) { $saved } else { $exe }
  $b = [IO.File]::ReadAllBytes($source)
  if ([Text.Encoding]::ASCII.GetString($b, 0, 1024) -match 'stxt') {
    throw "This is the disc version of A10MW.exe with SafeDisc copy protection. Windows 10 and 11 cannot run it, and it cannot be patched. The fix needs a version without copy protection ($exeSize bytes)."
  }
  if ($b.Length -ne $exeSize) { throw "Unknown A10MW.exe: $($b.Length) bytes instead of $exeSize." }
  $all = foreach ($group in 'Exit', 'Skip', 'Fight') {
    foreach ($line in ($patches[$group] -split "`r?`n" | Where-Object { $_ })) {
      $p = $line.Split('|'); [pscustomobject]@{ Group = $group; At = [Convert]::ToInt32($p[0], 16) - $base; Old = (Hex $p[1]); New = (Hex $p[2]) }
    }
  }
  if (@($all).Count -ne 27) { throw 'Broken patch table.' }
  function Add-Number([int]$at, [byte[]]$old, [byte[]]$new) { [pscustomobject]@{ Group = 'Number'; At = $at - $base; Old = $old; New = $new } }
  function Test-Bytes($p, [byte[]]$want) { for ($i = 0; $i -lt $want.Length; $i++) { if ($b[$p.At + $i] -ne $want[$i]) { return $false } }; $true }
  $numbers = @(  # replaced below by the chosen values
    (Add-Number 0x444EDC (Hex '68010000') $null), (Add-Number 0x444EE1 (Hex 'E0010000') $null), (Add-Number 0x444EFF (Hex '58020000') $null),
    (Add-Number 0x401465 (Hex '0000403F') $null), (Add-Number 0x4016DF (Hex '0000403F') $null), (Add-Number 0x5E1640 (Hex '0000803F') $null))
  foreach ($p in @($all) + $numbers) {
    if ($p.Old.Length -ne $(if ($p.New) { $p.New.Length } else { 4 })) { throw 'Broken patch table.' }
    if (-not (Test-Bytes $p $p.Old)) { throw ('This A10MW.exe has already been changed by something else (at {0:X6}). Put the original exe back and try again.' -f ($p.At + $base)) }
  }
  if ((HashOf $source) -ne $knownHash) { Say 'Note: this exe differs a little from the tested one, but every place to be changed is fine.' Yellow }

  # --- questions
  $desk = [Win11Fix]::Desktop()
  if (-not $Width -or -not $Height) {
    $Width = $desk[0]; $Height = $desk[1]
    while (-not $Quiet) {
      $r = Ask 'Resolution' "$($Width)x$($Height)"
      if ($r -match '^\s*(\d{3,5})\s*[xX*]\s*(\d{3,5})\s*$') { $Width = [int]$Matches[1]; $Height = [int]$Matches[2]; break }
      Say '  Please enter it like this: 1920x1080' Yellow
    }
  }
  if ($Width -lt 640 -or $Height -lt 480 -or $Width -gt 16384 -or $Height -gt 16384) { throw "Bad resolution: $($Width)x$($Height)" }
  if (-not [Win11Fix]::Supported($Width, $Height)) { Say "Warning: your display does not list $($Width)x$($Height). Full screen may not start with it." Yellow }
  $Fps = [int](AskNumber 'Frame rate limit (0 = none)' $Fps 0 1000)
  $asi = Test-Path -LiteralPath (Join-Path $dir 'Americas10MostWantedFOVFix.asi')
  if ($asi) { Say 'FOV Fix (.asi) found: it stays in charge of the field of view.' Yellow; $Fov = 1.0 }
  else { $Fov = AskNumber 'Field of view (1 = original, 1.1 = 10% wider)' $Fov 0.5 2 }
  if (-not $Quiet) {
    $ShowFps = AskYes 'Show the frame rate in the corner?' ([bool]$ShowFps)
    $OriginalFightKeys = -not (AskYes 'New fist fight keys (mouse, Q, E, Space)?' (-not $OriginalFightKeys))
    $DesktopShortcuts = AskYes 'Shortcuts on the desktop?' $true
  }
  if (-not $WindowWidth) { $WindowWidth = [int]([math]::Min($Width, $desk[0] * 2 / 3) / 16) * 16 }
  $outer = [Win11Fix]::Outer($WindowWidth, [int][math]::Round($WindowWidth * $Height / $Width))
  $numbers[0].New = [BitConverter]::GetBytes([int]$outer[1])
  $numbers[1].New = [BitConverter]::GetBytes([int]$outer[0])
  $numbers[2].New = [BitConverter]::GetBytes([int][math]::Max(0, [math]::Floor(($desk[0] - $outer[0]) / 2)))
  $numbers[3].New = [BitConverter]::GetBytes([single]($Height / $Width))
  $numbers[4].New = $numbers[3].New
  $numbers[5].New = [BitConverter]::GetBytes([single]$Fov)

  # --- back up. A later run starts from these files again, so settings can be changed any time.
  $files = 'A10MW.exe', 'A10MW.exe.manifest', 'Config.dat', 'd3d8.dll', 'd3d9.dll', 'dxvk.conf'
  $list = Join-Path $store 'installed.txt'
  if (-not (Test-Path -LiteralPath $list)) {
    [void][IO.Directory]::CreateDirectory($store)
    foreach ($name in $files) { $f = Join-Path $dir $name; if (Test-Path -LiteralPath $f) { Copy-Item -LiteralPath $f -Destination (Join-Path $store $name) -Force } }
    if ((HashOf $saved) -ne (HashOf $exe)) { throw 'The backup could not be written.' }
    [IO.File]::WriteAllLines($list, [string[]]$files)
  }

  # --- write
  foreach ($p in @($all) + $numbers) { if (-not ($OriginalFightKeys -and $p.Group -eq 'Fight')) { [Array]::Copy([byte[]]$p.New, 0, $b, $p.At, $p.New.Length) } }
  [IO.File]::WriteAllBytes($exe, $b)

  $cfg = Join-Path $dir 'Config.dat'
  $c = if (Test-Path -LiteralPath $cfg) { [IO.File]::ReadAllBytes($cfg) } else { New-Object byte[] 0 }
  if ($c.Length -ne 40 -or [BitConverter]::ToInt32($c, 0) -ne 4) {
    $c = New-Object byte[] 40
    [BitConverter]::GetBytes([int]4).CopyTo($c, 0); [BitConverter]::GetBytes([int]2605).CopyTo($c, 20); [Text.Encoding]::ASCII.GetBytes('Player').CopyTo($c, 28)
  }
  [BitConverter]::GetBytes([int]$Width).CopyTo($c, 8); [BitConverter]::GetBytes([int]$Height).CopyTo($c, 12)
  [IO.File]::WriteAllBytes($cfg, $c)

  foreach ($name in 'd3d8.dll', 'd3d9.dll', 'A10MW.exe.manifest') {
    $to = Join-Path $dir $name
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $to -Force
    Unblock-File -LiteralPath $to
  }
  $conf = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'dxvk.conf')).Replace('maxFrameRate = 60', "maxFrameRate = $Fps")
  if ($ShowFps) { $conf = $conf.Replace('# dxvk.hud = fps', 'dxvk.hud = fps') }
  [IO.File]::WriteAllText((Join-Path $dir 'dxvk.conf'), $conf)

  $shell = New-Object -ComObject WScript.Shell
  if ($DesktopShortcuts) {
    foreach ($s in @('A10MW - full screen', ''), @('A10MW - window', 'w')) {
      try {
        $l = $shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) "$($s[0]).lnk"))
        $l.TargetPath = $exe; $l.Arguments = $s[1]; $l.WorkingDirectory = $dir; $l.Save()
      } catch { Say "The shortcut could not be made: $($s[0])" Yellow }
    }
  }
  Say ''
  Say "Done: $($Width)x$($Height), $(if ($Fps) { "$Fps FPS" } else { 'no FPS limit' }), field of view $($Fov.ToString([Globalization.CultureInfo]::InvariantCulture)), window $($WindowWidth) wide." Green
  Say 'Full screen: start A10MW.exe. Window: start it with the letter w, for example:  A10MW.exe w'
  Say 'Run Install.cmd again to change the settings, Uninstall.cmd to undo everything.'
  exit 0
}
catch {
  Say ''
  Say "Error: $($_.Exception.Message)" Red
  exit 1
}
