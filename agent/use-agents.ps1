# use-agents.ps1
#
# Convenience helper: put the shared AGENTS.md template into a project.
#
# Modes:
#   copy  (default)  Copy the template into <project>/AGENTS.md.
#                    Works for Grok and Claude Code (both load AGENTS.md verbatim).
#   ref              Add an "@<path>" import line to <project>/AGENTS.md
#                    pointing at the template. Only expanded by Claude Code;
#                    Grok loads it as literal text, so prefer "copy" for Grok.
#
# Examples:
#   .\use-agents.ps1                       # copy into current directory
#   .\use-agents.ps1 D:\Coding\sivtr       # copy into a specific project
#   .\use-agents.ps1 D:\Coding\sivtr -Force
#   .\use-agents.ps1 D:\Coding\sivtr -Mode ref
#
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Project = ".",

    [ValidateSet("copy", "ref")]
    [string]$Mode = "copy",

    [switch]$Force,

    [string]$Template = "D:\Coding\AGENTS.md"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $Template)) {
    throw "Template not found: $Template"
}
$projectDir = (Resolve-Path -LiteralPath $Project -ErrorAction Stop).Path
$templateFull = (Resolve-Path -LiteralPath $Template).Path
$dest = Join-Path $projectDir "AGENTS.md"

switch ($Mode) {
    "copy" {
        if ((Test-Path -LiteralPath $dest) -and -not $Force) {
            throw "$dest already exists. Use -Force to overwrite."
        }
        Copy-Item -LiteralPath $templateFull -Destination $dest -Force
        Write-Host "Copied -> $dest"
    }
    "ref" {
        if (-not (Test-Path -LiteralPath $dest)) {
            New-Item -ItemType File -Path $dest | Out-Null
        }
        # Relative path from the project to the template, with forward slashes
        # so the "@" import is portable (e.g. "../AGENTS.md").
        $rel = [System.IO.Path]::GetRelativePath($projectDir, $templateFull)
        $rel = $rel.Replace('\', '/')
        $line = "@$rel"

        $content = Get-Content -LiteralPath $dest -Raw -ErrorAction SilentlyContinue
        if ($null -ne $content -and $content -match '(?m)^@') {
            # Replace an existing "@" import line, keep everything else.
            $content = $content -replace '(?m)^@.*$', $line
        } else {
            $content = "$line`n" + $content
        }
        Set-Content -LiteralPath $dest -Value $content -Encoding utf8 -NoNewline
        Write-Host "Referenced $rel from $dest"
    }
}
