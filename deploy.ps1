# Banking App - GitHub Deployment Script
# This script will help you deploy your app to GitHub Pages

Write-Host "🏦 TD Bank Canada - Banking App Deployment" -ForegroundColor Green
Write-Host "============================================`n" -ForegroundColor Green

# Step 1: Build for web
Write-Host "Step 1: Building web version..." -ForegroundColor Yellow
flutter build web --base-href "/banking_app/"

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Web build successful!`n" -ForegroundColor Green
} else {
    Write-Host "❌ Build failed! Please fix errors and try again." -ForegroundColor Red
    exit 1
}

# Step 2: Git operations
Write-Host "Step 2: Preparing Git..." -ForegroundColor Yellow

# Check if git is initialized
if (!(Test-Path ".git")) {
    Write-Host "Initializing git repository..." -ForegroundColor Cyan
    git init
}

# Add all files
Write-Host "Adding files to git..." -ForegroundColor Cyan
git add .

# Commit
$commitMessage = Read-Host "Enter commit message (or press Enter for default)"
if ([string]::IsNullOrWhiteSpace($commitMessage)) {
    $commitMessage = "Deploy banking app - $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
}

git commit -m "$commitMessage"

# Check if remote exists
$remoteExists = git remote | Select-String "origin"
if (!$remoteExists) {
    Write-Host "`n⚠️  No remote repository found!" -ForegroundColor Yellow
    Write-Host "Please add your GitHub repository URL:" -ForegroundColor Yellow
    $repoUrl = Read-Host "Enter your GitHub repo URL (e.g., https://github.com/USERNAME/banking_app.git)"
    git remote add origin $repoUrl
}

# Step 3: Push to GitHub
Write-Host "`nStep 3: Pushing to GitHub..." -ForegroundColor Yellow
git push -u origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Pushed to GitHub successfully!`n" -ForegroundColor Green
} else {
    Write-Host "⚠️  If this is your first push, you might need to force push:" -ForegroundColor Yellow
    Write-Host "Run: git push -u origin main --force`n" -ForegroundColor Cyan
}

Write-Host "`n🎉 Deployment Complete!" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green
Write-Host "`nYour links will be:" -ForegroundColor Cyan
Write-Host "1. GitHub Repo: https://github.com/YOUR_USERNAME/banking_app" -ForegroundColor White
Write-Host "2. Live Demo: https://YOUR_USERNAME.github.io/banking_app/`n" -ForegroundColor White

Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "1. Go to GitHub repository Settings > Pages" -ForegroundColor White
Write-Host "2. Select 'gh-pages' branch as source" -ForegroundColor White
Write-Host "3. Wait 2-3 minutes for deployment" -ForegroundColor White
Write-Host "4. Visit your live demo link!`n" -ForegroundColor White

Write-Host "Press any key to exit..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
