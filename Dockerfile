FROM mobiledevops/android-sdk-image:37.0.0

LABEL maintainer="messeb"

ENV FLUTTER_VERSION="3.50.3"
ENV FLUTTER_HOME="/home/mobiledevops/.flutter-sdk"
ENV PATH="$PATH:$FLUTTER_HOME/bin"

# Clone the Flutter SDK. Unlike the release archive, which contains an x86_64 Dart SDK,
# the clone downloads the Dart SDK for the architecture of the image (amd64 or arm64).
# The local branch stable tracks origin/stable, so that Flutter reports the stable channel.
RUN git -c advice.detachedHead=false clone --quiet --depth 1 --branch ${FLUTTER_VERSION} https://github.com/flutter/flutter.git $FLUTTER_HOME \
    && cd $FLUTTER_HOME \
    && git switch --quiet --create stable \
    && git update-ref refs/remotes/origin/stable HEAD \
    && git config remote.origin.fetch "+refs/heads/stable:refs/remotes/origin/stable" \
    && git config branch.stable.remote origin \
    && git config branch.stable.merge refs/heads/stable

# Git safe.directory for the SDK, so that other users can run it (git 2.35+ ownership checks)
RUN git config --global --add safe.directory $FLUTTER_HOME

# The image builds Android apps only
RUN flutter config --no-analytics --no-cli-animations --no-enable-web --no-enable-linux-desktop \
    && flutter precache --android \
    && flutter --version

# Install the NDK version of the Flutter Gradle plugin and the default Build Tools of the
# Android Gradle Plugin of new Flutter apps, so that builds don't download them.
RUN NDK_VERSION="$(sed -n 's/.*val ndkVersion: String = "\(.*\)".*/\1/p' $FLUTTER_HOME/packages/flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt)" \
    && test -n "$NDK_VERSION" \
    && sdkmanager "ndk;$NDK_VERSION" "build-tools;36.0.0" > /dev/null

# Flutter publishes gen_snapshot, which compiles the Dart code of Android profile and
# release builds, only for x86_64 Linux hosts. Install the x86_64 binaries in the paths
# of the arm64 host. The base image contains the x86_64 runtime libraries, so that the
# host can run them via emulation (Rosetta or QEMU).
RUN if [ "$(dpkg --print-architecture)" = "arm64" ]; then \
    ENGINE="$(cat $FLUTTER_HOME/bin/cache/engine.stamp)" \
    && for target in android-arm android-arm64 android-x64; do \
    for mode in profile release; do \
    dir="$FLUTTER_HOME/bin/cache/artifacts/engine/$target-$mode" \
    && curl -fsSL "https://storage.googleapis.com/flutter_infra_release/flutter/$ENGINE/$target-$mode/linux-x64.zip" > /tmp/gen_snapshot.zip \
    && mkdir -p "$dir/linux-arm64" \
    && unzip -qo /tmp/gen_snapshot.zip -d "$dir/linux-arm64" \
    && rm /tmp/gen_snapshot.zip \
    || exit 1; \
    done; \
    done; \
    fi
