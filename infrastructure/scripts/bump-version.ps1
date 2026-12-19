param(
    [ValidateSet("auto", "major", "minor", "patch", "build")]
    [string]$Mode = "auto",
    [string]$PubspecPath = "pubspec.yaml",
    [string]$MarkerPath = ".firebase-last-bump-sha",
    [switch]$DryRun
)

$ErrorActionPreference = "Continue"

if (-not (Test-Path $PubspecPath)) {
    Write-Error "Missing $PubspecPath"
    exit 1
}

$content = Get-Content -Path $PubspecPath -Raw
$match = [regex]::Match($content, '(?m)^version:\s*(\d+)\.(\d+)\.(\d+)\+(\d+)\s*$')
if (-not $match.Success) {
    Write-Error "Could not find 'version: MAJOR.MINOR.PATCH+BUILD' in $PubspecPath"
    exit 1
}

$major = [int]$match.Groups[1].Value
$minor = [int]$match.Groups[2].Value
$patch = [int]$match.Groups[3].Value
$build = [int]$match.Groups[4].Value
$oldVersion = "$major.$minor.$patch+$build"

$headSha = (& git rev-parse HEAD 2>$null)
if ($LASTEXITCODE -eq 0 -and $headSha) { $headSha = $headSha.Trim() } else { $headSha = "" }

$effectiveMode = $Mode
if ($Mode -eq "auto") {
    $effectiveMode = "patch"
    $baseSha = ""
    if (Test-Path $MarkerPath) {
        $candidate = (Get-Content -Path $MarkerPath -Raw).Trim()
        if ($candidate) {
            & git cat-file -e "$candidate^{commit}" 2>$null
            if ($LASTEXITCODE -eq 0) { $baseSha = $candidate }
        }
    }
    if (-not $baseSha) {
        $logSha = (& git log -n 1 --format=%H -G "^version:" -- $PubspecPath 2>$null)
        if ($LASTEXITCODE -eq 0 -and $logSha) { $baseSha = $logSha.Trim() }
    }

    if ($headSha -and $baseSha -and ($headSha -ne $baseSha)) {
        $commits = (& git log "$baseSha..HEAD" --format="%s`n%b" 2>$null) -join "`n"
        if ($commits -match '(?m)(^BREAKING CHANGE:|^[a-zA-Z]+(\([^)]+\))?!:)') {
            $effectiveMode = "major"
        } elseif ($commits -match '(?m)^feat(\([^)]+\))?:') {
            $effectiveMode = "minor"
        } else {
            $effectiveMode = "patch"
        }
    }
}

switch ($effectiveMode) {
    "major" {
        $major += 1
        $minor = 0
        $patch = 0
        $build += 1
    }
    "minor" {
        $minor += 1
        $patch = 0
        $build += 1
    }
    "patch" {
        $patch += 1
        $build += 1
    }
    "build" {
        $build += 1
    }
}

$newVersion = "$major.$minor.$patch+$build"
Write-Host "=> Version bump ($Mode -> $effectiveMode): $oldVersion -> $newVersion"

if ($DryRun) {
    exit 0
}

$updated = [regex]::Replace(
    $content,
    '(?m)^version:\s*\d+\.\d+\.\d+\+\d+(\r?)$',
    "version: $newVersion`$1",
    1
)
[System.IO.File]::WriteAllText((Resolve-Path $PubspecPath).Path, $updated, [System.Text.UTF8Encoding]::new($false))

if ($headSha) {
    [System.IO.File]::WriteAllText((Join-Path (Split-Path (Resolve-Path $PubspecPath).Path) $MarkerPath), "$headSha`n", [System.Text.UTF8Encoding]::new($false))
}
