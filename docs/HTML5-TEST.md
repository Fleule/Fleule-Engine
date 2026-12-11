# Fleule Engine HTML5 test build

This document describes the experimental browser target on the `html5-test` branch.

## Build

The GitHub Actions workflow `HTML5 test build` compiles the HTML5 target and publishes the output as an artifact when the build succeeds.

The equivalent local command is:

```sh
haxelib run lime build html5 -release -D officialBuild
```

## Browser limitations

A browser cannot access arbitrary folders on the player's computer. The HTML5 target therefore reads packaged assets through OpenFL and does not provide desktop mod-folder scanning.

Features that depend on native desktop services are disabled for the browser target, including Discord Rich Presence and multithreaded loading. The HTML5 build uses the browser's main thread for preloading.

Files explicitly saved through the browser file dialog are downloaded by the browser. Automatic chart backups are not written to a local `backups/` directory in this test build.

This is an experimental compatibility target, not a claim that every desktop editor or feature is already available in a browser.
