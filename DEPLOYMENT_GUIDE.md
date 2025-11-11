# 🚀 Quick Deployment Guide

## Two Links You Need to Share with Teacher:

### 1️⃣ GitHub Repository Link
```
https://github.com/YOUR_USERNAME/banking_app
```
Replace `YOUR_USERNAME` with your actual GitHub username

### 2️⃣ Live Demo Link (GitHub Pages)
```
https://YOUR_USERNAME.github.io/banking_app/
```
This will work after deployment

---

## 📋 Step-by-Step Instructions

### Method 1: Using PowerShell Script (EASIEST)

1. Open PowerShell in this folder
2. Run:
   ```powershell
   .\deploy.ps1
   ```
3. Follow the prompts
4. Done! ✅

### Method 2: Manual Commands

1. **Build the web version:**
   ```bash
   flutter build web --base-href "/banking_app/"
   ```

2. **Push to GitHub:**
   ```bash
   git add .
   git commit -m "Deploy banking app"
   git push origin main
   ```

3. **Enable GitHub Pages:**
   - Go to your repo on GitHub
   - Settings → Pages
   - Source: `gh-pages` branch
   - Save

---

## ⚠️ Important Notes

1. **Repository must be PUBLIC** - Private repos don't work with free GitHub Pages
2. **Wait 2-3 minutes** after pushing for GitHub Actions to deploy
3. **Check GitHub Actions tab** in your repo to see deployment progress

---

## 🔍 How to Get Your Username

Your GitHub username is visible when you log in to GitHub:
- Look at the top-right corner
- Or check: `https://github.com/YOUR_USERNAME`

---

## ✅ Final Checklist

Before sharing with teacher:

- [ ] Repository is public
- [ ] Code is pushed to main branch
- [ ] GitHub Pages is enabled
- [ ] Live demo link works (test it!)
- [ ] Both links are in README.md
- [ ] README has project attribution section

---

## 🆘 Troubleshooting

**Problem:** Live link shows 404
- **Solution:** Make sure you built with `--base-href "/banking_app/"`

**Problem:** GitHub Pages not enabled
- **Solution:** Settings → Pages → Select `gh-pages` branch → Save

**Problem:** No gh-pages branch
- **Solution:** Wait for GitHub Actions to complete (check Actions tab)

**Problem:** Build fails
- **Solution:** Run `flutter doctor` and fix any issues

---

## 📝 Example Links

If your username is `ashankkaur`, your links will be:

1. **GitHub:** `https://github.com/ashankkaur/banking_app`
2. **Live Demo:** `https://ashankkaur.github.io/banking_app/`

Replace `ashankkaur` with YOUR actual username!
