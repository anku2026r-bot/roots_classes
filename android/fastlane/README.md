fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## Android

### android build

```sh
[bundle exec] fastlane android build
```

Build Flutter release App Bundle (AAB)

### android internal

```sh
[bundle exec] fastlane android internal
```

Upload existing AAB to Google Play internal testing track

### android production

```sh
[bundle exec] fastlane android production
```

Upload existing AAB to Google Play production track

### android deploy_internal

```sh
[bundle exec] fastlane android deploy_internal
```

Build and deploy to internal testing track

### android deploy

```sh
[bundle exec] fastlane android deploy
```

Build and deploy to production

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
