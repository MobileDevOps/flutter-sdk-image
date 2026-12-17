![Flutter SDK Docker Image: build Flutter apps for Android in any CI or on your own machine](docs/images/social-preview.png)

# Docker image for Flutter SDK

[![Build](https://github.com/MobileDevOps/flutter-sdk-image/actions/workflows/staging.yaml/badge.svg)](https://github.com/MobileDevOps/flutter-sdk-image/actions/workflows/staging.yaml)
[![Docker image version](https://img.shields.io/docker/v/mobiledevops/flutter-sdk-image?sort=semver&label=version)](https://hub.docker.com/r/mobiledevops/flutter-sdk-image/tags)
[![Docker pulls](https://img.shields.io/docker/pulls/mobiledevops/flutter-sdk-image)](https://hub.docker.com/r/mobiledevops/flutter-sdk-image)
[![License: MIT](https://img.shields.io/github/license/MobileDevOps/flutter-sdk-image)](LICENSE)

Docker image with the Flutter SDK, the Android SDK, OpenJDK and Gradle, ready to build Flutter apps for Android on your machine or in your CI pipeline.

## Quick start

Run this in the root folder of your Flutter project:

```sh
docker run --rm -v "$PWD:/home/mobiledevops/app" \
  mobiledevops/flutter-sdk-image:3.50.3 \
  flutter build apk
```

The build output is in your project folder, for example in `build/app/outputs/flutter-apk`. The container runs as `root`, so on a Linux host the created files belong to `root`.

## What's inside

| Component | Version |
|---|---|
| Flutter | 3.50.3 (stable channel) |
| Dart | 3.14.3 |
| Android NDK | 28.2.13676358 |
| Android SDK Build Tools | 37.0.0, 36.1.0, 36.0.0 |
| Base image | [mobiledevops/android-sdk-image:37.0.0](https://github.com/MobileDevOps/android-sdk-image) |

The base image adds Ubuntu 26.04 LTS, OpenJDK 25 (default) and 21, Gradle 9.9.4 and the Android SDK platforms 37.2, 37.0, 36.1 and 36. Its [README](https://github.com/MobileDevOps/android-sdk-image#whats-inside) lists all components.

The image builds Android apps only: Flutter's web and Linux desktop targets are turned off, and Flutter analytics are disabled.

### Tags

[Image tags](https://hub.docker.com/r/mobiledevops/flutter-sdk-image/tags) follow the included [Flutter version](https://docs.flutter.dev/release/archive). `latest` points to the most recent release. Use a fixed version in your CI, so that a new release doesn't change your build.

## Use it in your CI

### GitHub Actions

```yaml
# .github/workflows/build.yaml
name: Build

on: push

jobs:
  build:
    runs-on: ubuntu-latest
    container: mobiledevops/flutter-sdk-image:3.50.3
    steps:
      - uses: actions/checkout@v7
      - run: flutter build apk
```

[Running jobs in a container](https://docs.github.com/en/actions/how-tos/write-workflows/choose-where-workflows-run/run-jobs-in-a-container)

### GitLab CI/CD

```yaml
# .gitlab-ci.yml
image: mobiledevops/flutter-sdk-image:3.50.3

stages:
  - build

release_build:
  stage: build
  script:
    - flutter build apk
```

[Docker executor](https://docs.gitlab.com/runner/executors/docker/) · [Example project](https://gitlab.com/mobiledevops/flutter-ci-demo)

### CircleCI

```yaml
# .circleci/config.yml
version: 2.1

jobs:
  build:
    docker:
      - image: mobiledevops/flutter-sdk-image:3.50.3
    steps:
      - checkout
      - run:
          name: Flutter build
          command: flutter build apk

workflows:
  build:
    jobs:
      - build
```

[Docker execution environment](https://circleci.com/docs/guides/execution-managed/using-docker/) · [Example project](https://github.com/mobiledevops/flutter-ci-demo)

### Travis CI

Travis CI can't run a job directly in a Docker image, so start the container yourself:

```yaml
# .travis.yml
services:
  - docker

script:
  - docker run --rm -v "$PWD:/home/mobiledevops/app" mobiledevops/flutter-sdk-image:3.50.3 flutter build apk
```

[Docker on Travis CI](https://docs.travis-ci.com/user/docker/) · [Example project](https://github.com/mobiledevops/flutter-ci-demo)

## Choose the Java version

The Gradle version in your `android/gradle/wrapper/gradle-wrapper.properties` determines the Java version you need:

| Gradle wrapper | Java | What to do |
|---|---|---|
| 9.1 or newer | 25 | Nothing, this is the default |
| 8.5 to 9.0 | 21 | Set `JAVA_HOME=/usr/lib/jvm/jdk-21` |

For example, with `docker run`:

```sh
docker run --rm -e JAVA_HOME=/usr/lib/jvm/jdk-21 \
  -v "$PWD:/home/mobiledevops/app" \
  mobiledevops/flutter-sdk-image:3.50.3 \
  flutter build apk
```

## Add more SDK packages

The image contains the NDK and Build Tools versions that new Flutter apps use. The SDK licenses are already accepted, so the Android Gradle Plugin downloads other versions your app needs during the build.

To avoid the download in every build, create your own image:

```dockerfile
FROM mobiledevops/flutter-sdk-image:3.50.3

RUN sdkmanager "ndk;29.0.14206865" "platforms;android-35"
```

`sdkmanager --list` shows all available packages.

## Run it on arm64

The image is available for `linux/amd64` and `linux/arm64`. Docker selects the right one for your machine.

Google publishes some Linux tools only for x86_64: the `gen_snapshot` of Flutter, which compiles the Dart code of profile and release builds, and the Android SDK tools `aidl`, `zipalign` and `adb`. The arm64 image contains these tools and their libraries, but your host has to emulate x86_64:

- **Docker Desktop:** works by default.
- **Linux on arm64:** install the emulation once with

  ```sh
  docker run --privileged --rm tonistiigi/binfmt --install amd64
  ```

## Development

| Command | Description |
|---|---|
| `make build` | Builds the image for your machine |
| `make test` | Builds the image and uses it to create and build a [sample app](test/run.sh) |
| `make run` | Opens a shell in the image |
| `make social-preview` | Renders the [image](docs/images/social-preview.html) at the top of this page with Google Chrome |

Every pull request builds and tests the image on amd64 and arm64. Pushing a Git tag publishes the image to Docker Hub.

Contributions are welcome. Please read the [contributing guide](.github/CONTRIBUTING.md) and the [code of conduct](.github/CODE_OF_CONDUCT.md) first.

## License

[MIT](LICENSE)
