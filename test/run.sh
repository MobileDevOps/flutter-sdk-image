#!/bin/bash
# Runs inside the image: checks the tools and builds a new Flutter sample app.
set -euo pipefail

uname -m
java -version
flutter --version
flutter doctor --verbose || true

cd "$HOME/app"
flutter create --org net.mobiledevops --project-name sample sample
cd sample
flutter build apk --debug "$@"
flutter build apk --release "$@"
test -s build/app/outputs/flutter-apk/app-debug.apk
test -s build/app/outputs/flutter-apk/app-release.apk
echo "Sample app built successfully"
