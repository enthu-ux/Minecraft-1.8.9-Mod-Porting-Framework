# tools/check-docs.ps1
# Framework documentation checks (read-only):
#   1. internal-link checker       - framework-qualified references exist
#   2. verification-label checker  - obsolete labels in live docs (staging/ is frozen and skipped)
#   3. duplicate knowledge-ID checker - duplicate IDs across staging/extractions
# Usage (Windows PowerShell):  powershell -NoProfile -ExecutionPolicy Bypass -File tools/check-docs.ps1
# Exit 0 = clean, 1 = issues found.

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$fail = 0
$md = Get-ChildItem $root -Recurse -File -Filter *.md

# ---- 1. internal-link checker (framework-qualified paths only) ---------------
# Bare `docs/<SOURCE_DOC>` inside mod files refers to the ORIGINAL mod's docs and is
# intentionally not checked (see mods/README.md "Path note").
function Is-FrameworkPath($rel) {
  if ($rel -like 'docs/core/*')      { return $true }
  if ($rel -like 'docs/reference/*') { return $true }
  if ($rel -like 'docs/subsystems/*'){ return $true }
  if ($rel -eq 'docs/KNOWN_LIMITATIONS.md' -or $rel -eq 'docs/REJECTED_APPROACHES.md' -or $rel -eq 'docs/GLOSSARY.md') { return $true }
  if ($rel -like 'templates/*')      { return $true }
  if ($rel -like 'staging/*')        { return $true }
  if ($rel -eq 'mods/README.md' -or $rel -eq 'mods/_TEMPLATE.md') { return $true }
  if ($rel -like 'mods/*/*')         { return $true }   # mods/<dir>/<file>
  return $false
}
$missing = @()
foreach ($f in ($md | Where-Object { $_.FullName -notmatch '\\staging\\' })) {
  $text = [System.IO.File]::ReadAllText($f.FullName)
  foreach ($m in [regex]::Matches($text, '(docs|mods|templates|staging)/[A-Za-z0-9_./-]+\.md')) {
    $rel = $m.Value
    if ($rel -match '<' -or $rel -match '\.\.') { continue }
    if (-not (Is-FrameworkPath $rel)) { continue }
    if (-not (Test-Path (Join-Path $root $rel))) {
      $missing += ("{0}: {1}" -f $f.FullName.Substring($root.Length + 1), $rel)
    }
  }
}
$missing = $missing | Sort-Object -Unique
Write-Output ("[links] missing framework references: {0}" -f $missing.Count)
$missing | Select-Object -First 40 | ForEach-Object { "   MISSING $_" }
if ($missing.Count -gt 0) { $fail = 1 }

# ---- 2. verification-label checker (case-sensitive) --------------------------
$live = $md | Where-Object { $_.FullName -notmatch '\\staging\\' -and $_.Name -ne 'CHANGELOG.md' }
$obsolete = @()
foreach ($f in $live) {
  $rel = $f.FullName.Substring($root.Length + 1)
  $n = 0
  Get-Content $f.FullName -Encoding UTF8 | ForEach-Object {
    $n++; $line = $_
    # whitelist the migration documentation itself
    if ($line -match 'Historical' -or $line -match '^\|\s*`(VERIFIED|RUNTIME_VERIFIED|PARTIAL)`') { return }
    # obsolete labels used as OUR labels (backticked / header form); source quotes are preserved
    if ($line -clike '*RUNTIME_VERIFIED*')      { $obsolete += ("{0}:{1}: RUNTIME_VERIFIED" -f $rel, $n) }
    if ($line -clike '*`VERIFIED`*')            { $obsolete += ("{0}:{1}: bare VERIFIED" -f $rel, $n) }
    if ($line -clike '*`PARTIAL`*')             { $obsolete += ("{0}:{1}: bare PARTIAL" -f $rel, $n) }
    if ($line -clike '*USER_ATTESTED / PARTIAL /*') { $obsolete += ("{0}:{1}: header PARTIAL" -f $rel, $n) }
  }
}
$obsolete = $obsolete | Sort-Object -Unique
Write-Output ("[labels] obsolete label occurrences: {0}" -f $obsolete.Count)
$obsolete | Select-Object -First 40 | ForEach-Object { "   OBSOLETE $_" }
if ($obsolete.Count -gt 0) { $fail = 1 }

# ---- 3. duplicate knowledge-ID checker ---------------------------------------
$ids = @{}
foreach ($f in (Get-ChildItem (Join-Path $root 'staging/extractions') -File -Filter *.md)) {
  foreach ($m in [regex]::Matches([System.IO.File]::ReadAllText($f.FullName), '(?m)^#\s+([A-Z]+-\d+)')) {
    $id = $m.Groups[1].Value
    if (-not $ids.ContainsKey($id)) { $ids[$id] = @() }
    $ids[$id] += $f.Name
  }
}
$dupes = @($ids.GetEnumerator() | Where-Object { $_.Value.Count -gt 1 } | ForEach-Object { "   DUP {0} in {1}" -f $_.Key, ($_.Value -join ', ') })
Write-Output ("[ids] duplicate knowledge IDs: {0}" -f $dupes.Count)
$dupes | ForEach-Object { $_ }
if ($dupes.Count -gt 0) { $fail = 1 }

Write-Output ("-- checks {0}" -f $(if ($fail -eq 0) { 'PASSED' } else { 'FAILED' }))
exit $fail
