# Deploying Flutter Web to Netlify

This guide explains how to deploy a Flutter web application to Netlify with automatic builds from GitHub.

---

## Prerequisites

- Flutter project with web support enabled
- GitHub repository for your project
- Netlify account (free tier works)

---

## Step 1: Add Netlify Configuration Files

### 1.1 Create `netlify.toml` in project root

```toml
[build]
  publish = "build/web"
  command = "chmod +x ./scripts/netlify-build.sh && ./scripts/netlify-build.sh"

[[redirects]]
  from = "/*"
  to = "/index.html"
  status = 200
```

**Explanation:**
- `publish`: Directory containing the built web files
- `command`: Script to install Flutter and build the app
- `redirects`: Required for single-page applications (SPA) - routes all requests to index.html

### 1.2 Create `scripts/netlify-build.sh`

```bash
#!/bin/bash
set -e

# Match this version to your local Flutter version
# Run `flutter --version` locally to check
FLUTTER_VERSION="3.35.5"
echo "Installing Flutter $FLUTTER_VERSION..."

# Download Flutter SDK
curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" | tar -xJf -
export PATH="$PATH:$(pwd)/flutter/bin"

# Disable analytics
flutter config --no-analytics

# Verify Flutter installation
flutter --version

# Build Flutter web
echo "Building Flutter web..."
flutter build web --release --base-href /

echo "Build completed successfully!"
```

**Important:** The `FLUTTER_VERSION` must match or be compatible with your project's Dart SDK requirement in `pubspec.yaml`.

### 1.3 Create `web/_redirects` (backup for SPA routing)

```
/*    /index.html   200
```

This is a fallback in case `netlify.toml` redirects don't work.

---

## Step 2: Check Flutter/Dart Version Compatibility

Your `pubspec.yaml` specifies the required Dart SDK:

```yaml
environment:
  sdk: ^3.9.2
```

To find the correct Flutter version:

1. Check your local Flutter version: `flutter --version`
2. Note the Dart version included
3. Use that Flutter version in the build script

| Dart SDK | Flutter Version |
|----------|-----------------|
| 3.9.2    | 3.35.5          |
| 3.6.1    | 3.27.3          |
| 3.5.x    | 3.24.x          |

---

## Step 3: Connect to Netlify

### Option A: Via Netlify Dashboard (Recommended)

1. Go to [app.netlify.com](https://app.netlify.com)
2. Click **"Add new site"** → **"Import an existing project"**
3. Select **GitHub** and authorize Netlify
4. Choose your repository
5. Netlify will auto-detect `netlify.toml` settings
6. Click **"Deploy site"**

### Option B: Via Netlify CLI

```bash
# Install Netlify CLI
npm install -g netlify-cli

# Login to Netlify
netlify login

# Initialize site (from project root)
netlify init

# Deploy manually (useful for testing)
flutter build web --release --base-href /
netlify deploy --prod --dir=build/web
```

---

## Step 4: Configure Build Settings (if needed)

If Netlify doesn't pick up the settings from `netlify.toml`, configure manually:

| Setting | Value |
|---------|-------|
| **Build command** | `chmod +x ./scripts/netlify-build.sh && ./scripts/netlify-build.sh` |
| **Publish directory** | `build/web` |
| **Base directory** | (leave empty) |

---

## Step 5: Environment Variables (Optional)

If your app uses environment variables (e.g., Supabase keys):

1. Go to **Site settings** → **Environment variables**
2. Add your variables:
   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`

Then modify `netlify-build.sh` to use them:

```bash
# Add before flutter build
flutter build web --release --base-href / \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
```

---

## Troubleshooting

### Build fails: "SDK version X.X.X required"

**Problem:** Flutter version in build script doesn't include the required Dart SDK.

**Solution:** Update `FLUTTER_VERSION` in `netlify-build.sh` to match your local version.

### 404 errors on page refresh

**Problem:** SPA routing not configured.

**Solution:** Ensure both `netlify.toml` redirects and `web/_redirects` file exist.

### Assets not loading / blank page

**Problem:** Base href not set correctly.

**Solution:** Ensure build command includes `--base-href /`:
```bash
flutter build web --release --base-href /
```

### Build timeout

**Problem:** Netlify free tier has 15-minute build limit.

**Solution:**
- Upgrade Netlify plan, or
- Build locally and deploy with `netlify deploy --prod --dir=build/web`

---

## File Structure Summary

```
your-flutter-project/
├── netlify.toml              # Netlify configuration
├── scripts/
│   └── netlify-build.sh      # Build script (installs Flutter)
├── web/
│   ├── _redirects            # SPA routing fallback
│   ├── index.html
│   └── ...
├── pubspec.yaml
└── lib/
    └── ...
```

---

## Quick Checklist

- [ ] `netlify.toml` exists in project root
- [ ] `scripts/netlify-build.sh` exists and has correct Flutter version
- [ ] `web/_redirects` exists with `/*    /index.html   200`
- [ ] Flutter version matches Dart SDK requirement
- [ ] All files committed and pushed to GitHub
- [ ] Netlify site connected to GitHub repository

---

## Useful Commands

```bash
# Check local Flutter/Dart version
flutter --version

# Build locally to test
flutter build web --release --base-href /

# Preview build locally
cd build/web && python3 -m http.server 8000

# Deploy via CLI (without GitHub integration)
netlify deploy --prod --dir=build/web
```

---

**Last Updated:** January 2026
