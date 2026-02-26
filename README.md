# okah_thmey

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


### Guide for set up project
after you clone this project from git have have to run command
1. Get the Dependencies
    use command:  flutter pub get
2. Run project
    use command: flutter run

### Guide for use github
1. Create new branch for your task1. The Golden Rule: Never Work on master
The master branch should always contain "clean," production-ready code.

Step 1: Before starting a task, pull the latest changes:
git checkout master then git pull origin master.

Step 2: Create a new branch for your specific task:
git checkout -b feature/login-screen.

2. The Collaborative Loop
Once you are on your feature branch, follow this cycle:

A. Atomic Commits
Don't wait until the end of the day to commit. Make small, logical "saves" with clear messages.

Bad: git commit -m "fixed stuff"

Good: git commit -m "added validation to email field"

B. Push to Remote
Send your branch to GitHub so your team can see it:
git push origin feature/login-screen.