# Expensive Tracker

A cross-platform personal expense management application
developed for Web, Android and iOS.

## Project Overview

Expensive Tracker helps users manage their daily expenses,
monitor monthly budgets, analyze spending patterns and
gain insights into their financial habits.

## Features

- User registration and authentication
- Password management
- Add, edit and delete expenses
- Expense categorization
- Search and filter transactions
- Monthly budget management
- Spending analytics and visualizations
- Smart financial insights
- Expense predictions
- Profile management
- Responsive user interface
- Android splash screen
- Native iOS application

## Technology Stack

| Platform | Technologies |
|----------|-------------|
| Backend | Python, Flask, SQLite |
| Web | HTML, CSS, JavaScript, Chart.js |
| Android | Kotlin, Jetpack Compose, WebView |
| iOS | Swift, SwiftUI |
| Version Control | Git, GitHub |

## Project Architecture

- Backend: Flask-based web application with SQLite storage.
- Android: Kotlin application displaying the Flask web
  application through a WebView.
- iOS: Native SwiftUI application with its own expense
  management implementation.

## Repository Structure

    Expensive-Tracker/
    ├── backend/
    ├── android/
    ├── ios/
    ├── .gitignore
    └── README.md

## Development Tools

- Visual Studio Code
- Android Studio
- Xcode
- Git and GitHub

## Requirements

- Python 3
- Flask
- Android Studio and Android SDK
- Xcode and macOS for iOS development

## Development Status

This project is under active development, with ongoing
improvements to functionality, user experience and security.

The Android application requires access to a running Flask
server. Local server configuration may need to be updated
before running the application on another device.

## Future Enhancements

- Cloud deployment
- Cross-platform data synchronization
- Advanced financial analytics
- Enhanced security
- Automated testing
- Improved performance

## Developer

**Sadha Shiva**

Computer Science and Design Graduate

GitHub: https://github.com/sadha999


## Getting Started

### Backend Setup

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
export FLASK_SECRET_KEY="$(python -c 'import secrets; print(secrets.token_hex(32))')"
python app.py
```

### Android Setup

1. Open the android folder in Android Studio.
2. Allow Gradle synchronization to complete.
3. Start the Flask backend.
4. Configure the server URL in MainActivity.kt.
5. Run the application on an emulator or Android device.

### iOS Setup

1. Open the Expense Tracker.xcodeproj file in Xcode.
2. Select an iPhone simulator.
3. Build and run the application.

## Security and Privacy

- Flask secret keys are configured through environment variables.
- Personal expense databases are excluded from version control.
- Local configuration and generated build files are excluded.
- This application is a development project and is not
  intended for production use without further security testing.

