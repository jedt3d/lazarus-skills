# compile_project.ps1
# PowerShell build automation script for Free Pascal / Lazarus

$ErrorActionPreference = "Stop"

Write-Host "Lazarus CI/CD Build Automation Script" -ForegroundColor Cyan
Write-Host "-------------------------------------"

# Find lazbuild.exe in common installation paths
$lazbuildPaths = @(
    "C:/lazarus/lazbuild.exe",
    "C:/Program Files/Lazarus/lazbuild.exe",
    "C:/Users/$env:USERNAME/AppData/Local/Lazarus/lazbuild.exe"
)

$lazbuild = $null
foreach ($path in $lazbuildPaths) {
    if (Test-Path $path) {
        $lazbuild = $path
        break
    }
}

if (-not $lazbuild) {
    Write-Error "lazbuild.exe not found on typical paths. Please make sure Lazarus is installed."
}

Write-Host "Using compiler builder: $lazbuild" -ForegroundColor Green

# Simple program to compile for validation
$sampleSource = @"
program testci;
begin
  WriteLn('CI compile success!');
end.
"@

# Create a scratch source file
$scratchDir = Join-Path $PSScriptRoot "scratch"
New-Item -ItemType Directory -Force -Path $scratchDir | Out-Null
$sourcePath = Join-Path $scratchDir "testci.lpr"
Set-Content -Path $sourcePath -Value $sampleSource

Write-Host "Compiling test program $sourcePath..."
# Run compiler command
& $lazbuild --build-mode=Default $sourcePath

if ($LASTEXITCODE -eq 0) {
    Write-Host "BUILD SUCCESS!" -ForegroundColor Green
} else {
    Write-Error "BUILD FAILED with exit code $LASTEXITCODE"
}
