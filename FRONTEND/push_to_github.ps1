<#
Simple PowerShell helper to initialize, commit, set remote and push to GitHub.
Place this script inside your project folder and run it from PowerShell.
It checks that Git is installed and then runs safe PowerShell commands (no bash || usage).
You will be prompted by Git for credentials (or Git Credential Manager GUI will appear).
#>

# Ensure running from the project folder (script location) if double-clicked
if ($PSScriptRoot) {
    Set-Location $PSScriptRoot
}

Write-Host "Running push_to_github.ps1 in: $(Get-Location)" -ForegroundColor Cyan

# Check git
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "Git not found on PATH. Please install Git for Windows: https://git-scm.com/download/win" -ForegroundColor Red
    Write-Host "After installing, re-open PowerShell and re-run this script." -ForegroundColor Yellow
    exit 1
}

# Optional identity setup
$setIdentity = Read-Host "Do you want to set global Git name/email now? (y/N)"
if ($setIdentity -match '^[Yy]') {
    $name = Read-Host "Enter your name (e.g. Your Name)"
    $email = Read-Host "Enter your email (e.g. you@example.com)"
    if ($name) { git config --global user.name "$name" }
    if ($email) { git config --global user.email "$email" }
    Write-Host "Identity set." -ForegroundColor Green
}

# Initialize if needed
if (-not (Test-Path .git)) {
    git init
    Write-Host ".git created" -ForegroundColor Green
} else {
    Write-Host ".git already exists" -ForegroundColor Yellow
}

# Stage all files
git add -A

# Commit if there are staged changes
if (-not (git diff --cached --quiet)) {
    git commit -m "Initial commit"
    Write-Host "Committed changes." -ForegroundColor Green
} else {
    Write-Host "No changes to commit." -ForegroundColor Yellow
}

# Ensure branch main
git branch -M main

# Set remote
$remote = "https://github.com/Hirudhanya/cosmetic-websit.git"
$hasOrigin = $false
try {
    $existing = git remote get-url origin 2>$null
    if ($existing) { $hasOrigin = $true }
} catch {
    $hasOrigin = $false
}

if ($hasOrigin) {
    git remote set-url origin $remote
    Write-Host "Updated origin remote to $remote" -ForegroundColor Green
} else {
    git remote add origin $remote
    Write-Host "Added origin remote $remote" -ForegroundColor Green
}

Write-Host "About to push to origin/main. You will be prompted for credentials if required." -ForegroundColor Cyan
Write-Host "If you use HTTPS, use your GitHub username and a Personal Access Token (PAT) as password." -ForegroundColor Yellow

# Push (this will prompt for credentials or show Git Credential Manager UI)
$pushResult = git push -u origin main
if ($LASTEXITCODE -eq 0) {
    Write-Host "Push succeeded." -ForegroundColor Green
} else {
    Write-Host "Push finished with exit code $LASTEXITCODE. See output above for details." -ForegroundColor Red
}

Write-Host "Done. If push failed, copy the above output and paste it in the terminal for help." -ForegroundColor Cyan
