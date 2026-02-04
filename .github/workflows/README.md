# GitHub Actions Workflows for Flutter Kiosk App

This directory contains GitHub Actions workflows for the Flutter Kiosk Android application.

## Workflows

### 1. CI/CD Pipeline (`ci.yml`)
- **Triggers**: Push to main/develop branches, Pull Request to main
- **Jobs**:
  - **test**: Run unit tests, code formatting, and analysis
  - **build_android**: Build APK and App Bundle
  - **security_scan**: Scan dependencies for vulnerabilities

### 2. Build Pipeline (`build.yml`)
- **Triggers**: Push to main/develop, Pull Request to main, Release published
- **Jobs**:
  - **build**: Build APK and App Bundle, upload artifacts
  - **deploy**: Deploy to Google Play Store (on release)

### 3. Release Pipeline (`release.yml`)
- **Triggers**: Manual workflow dispatch
- **Jobs**:
  - **release**: Build and deploy to specified Google Play track

## Setup Instructions

### 1. Google Play Service Account

1. Go to [Google Play Console](https://play.google.com/console)
2. Navigate to **API access**
3. Create a new service account
4. Download the JSON key file
5. Add the JSON content to GitHub Secrets as `GOOGLE_PLAY_SERVICE_ACCOUNT_KEY`

### 2. Slack Notifications (Optional)

1. Create a Slack webhook URL
2. Add to GitHub Secrets as `SLACK_WEBHOOK_URL`

### 3. Required GitHub Secrets

- `GOOGLE_PLAY_SERVICE_ACCOUNT_KEY`: Service account JSON for Google Play Console
- `SLACK_WEBHOOK_URL` (optional): Slack webhook for notifications

## Usage

### Automatic Builds

- Push to `main` or `develop` branch triggers CI/CD pipeline
- Pull requests to `main` trigger testing and analysis
- Creating a release triggers automatic deployment to production

### Manual Deployment

1. Go to **Actions** tab in GitHub
2. Select **Release to Google Play Store** workflow
3. Click **Run workflow**
4. Choose:
   - **Track**: internal, alpha, beta, or production
   - **Status**: draft, completed, or halted
5. Click **Run workflow**

## Build Artifacts

### APK
- **Location**: `flutter_kiosk/build/app/outputs/flutter-apk/app-release.apk`
- **Retention**: 30 days
- **Download**: From Actions tab -> Workflow run -> Artifacts

### App Bundle (AAB)
- **Location**: `flutter_kiosk/build/app/outputs/bundle/release/app-release.aab`
- **Retention**: 30 days
- **Download**: From Actions tab -> Workflow run -> Artifacts

## Troubleshooting

### Build Failures

1. Check Flutter version compatibility
2. Verify dependencies in `pubspec.yaml`
3. Check Android configuration in `android/app/build.gradle`

### Deployment Issues

1. Verify Google Play Service Account permissions
2. Check package name matches Google Play Console
3. Ensure service account has required API access

### Cache Issues

1. Clear cache by adding `cache: false` to Flutter setup
2. Or manually clear from Actions -> Caches

## Best Practices

1. **Version Management**: Update version in `pubspec.yaml` before release
2. **Testing**: Ensure all tests pass before merging to main
3. **Security**: Regularly update dependencies and scan for vulnerabilities
4. **Monitoring**: Set up Slack notifications for deployment status

## Flutter Configuration

- **Flutter Version**: 3.19.0 (stable)
- **Target Platform**: Android ARM64
- **Java Version**: 17 (Temurin)
- **Android API**: 35 (target)

## File Structure

```
.github/workflows/
├── ci.yml              # CI/CD pipeline
├── build.yml           # Build and deploy pipeline
├── release.yml         # Manual release pipeline
└── README.md           # This file