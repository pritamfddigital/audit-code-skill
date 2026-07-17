# audit-code skill installer — Windows PowerShell
#
# Usage:
#   irm https://raw.githubusercontent.com/pritamfddigital/audit-code-skill/main/install.ps1 | iex
#   .\install.ps1                # auto-detect installed agents
#   .\install.ps1 -Claude       # Claude Code only
#   .\install.ps1 -Codex        # Codex CLI only
#   .\install.ps1 -Agents       # generic ~\.agents\skills location
#   .\install.ps1 -All          # all of the above
[CmdletBinding()]
param(
    [switch]$Claude,
    [switch]$Codex,
    [switch]$Agents,
    [switch]$All
)

$ErrorActionPreference = 'Stop'

$SkillName  = 'audit-code'
$SkillFiles = @('SKILL.md', 'checklists.md', 'report-template.md')
$RawBase    = if ($env:AUDIT_CODE_RAW_BASE) { $env:AUDIT_CODE_RAW_BASE }
              else { 'https://raw.githubusercontent.com/pritamfddigital/audit-code-skill/main' }

function Write-Log([string]$Message) { Write-Host "[audit-code] $Message" -ForegroundColor Green }

# --- resolve which agents to install for -------------------------------------
if ($All) { $Claude = $true; $Codex = $true; $Agents = $true }
$explicit = $Claude -or $Codex -or $Agents

if (-not $explicit) {
    if (Test-Path (Join-Path $HOME '.claude')) { $Claude = $true }
    if (Test-Path (Join-Path $HOME '.codex'))  { $Codex  = $true }
    if (Test-Path (Join-Path $HOME '.agents')) { $Agents = $true }
    if (-not ($Claude -or $Codex -or $Agents)) {
        Write-Log 'No agent directories found - defaulting to Claude Code (~\.claude\skills).'
        $Claude = $true
    }
}

$targets = @()
if ($Claude) { $targets += Join-Path $HOME ".claude\skills\$SkillName" }
if ($Codex)  { $targets += Join-Path $HOME ".codex\skills\$SkillName" }
if ($Agents) { $targets += Join-Path $HOME ".agents\skills\$SkillName" }

# --- get the skill files (local repo copy, else download) ---------------------
$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { $null }
$srcDir = $null
$tempDir = $null

if ($scriptDir -and (Test-Path (Join-Path $scriptDir "skills\$SkillName\SKILL.md"))) {
    $srcDir = Join-Path $scriptDir "skills\$SkillName"
    Write-Log "Installing from local checkout: $srcDir"
} else {
    $tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("audit-code-" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
    $srcDir = $tempDir
    Write-Log "Downloading skill files from $RawBase ..."
    foreach ($f in $SkillFiles) {
        Invoke-WebRequest -Uri "$RawBase/skills/$SkillName/$f" -OutFile (Join-Path $srcDir $f) -UseBasicParsing
    }
}

foreach ($f in $SkillFiles) {
    $p = Join-Path $srcDir $f
    if (-not (Test-Path $p) -or (Get-Item $p).Length -eq 0) {
        throw "Missing or empty skill file: $f - aborting."
    }
}

# --- install ------------------------------------------------------------------
foreach ($target in $targets) {
    New-Item -ItemType Directory -Path $target -Force | Out-Null
    foreach ($f in $SkillFiles) {
        Copy-Item (Join-Path $srcDir $f) (Join-Path $target $f) -Force
    }
    Write-Log "Installed -> $target"
}

if ($tempDir) { Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue }

Write-Log 'Done. Invoke with /audit-code (Claude Code) or $audit-code (Codex CLI).'
