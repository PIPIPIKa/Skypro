# Skypro Offline

[简体中文](README.md) · **English** · [Offline scope and verification](docs/OFFLINE.md)

The `offline/0.0.7` branch of `PIPIPIKa/Skypro` is based on `tu95/Skypro` v0.0.7. It keeps macOS window mirroring, virtual keyboard and mouse input, the local control interface, and the test panel. This fork removes in-app update checks, downloads, and update installation. The build and installation scripts no longer fetch the driver over the Internet.

**Virtual input still requires the Karabiner driver.** Have a local copy of the driver package ready for a full build. The repository excludes the binary.

## Build offline

Use an Apple Silicon Mac running macOS 13 or later. Have Xcode or the Command Line Tools installed with Swift, Clang, and the macOS SDK. Tests also require Python 3. Keep System Integrity Protection (SIP) enabled.

1. Check that you are on `offline/0.0.7`. Upstream release binaries lack the changes from this branch.
2. Put an existing copy of `Karabiner-DriverKit-VirtualHIDDevice-9.0.0.pkg` in `resources/` or the repository root. The build checks `resources/` first. If you already have a trusted full v0.0.7 app bundle, you can copy the package from its `Contents/Resources/` directory.
3. Run these commands from the repository root to build the app and verify the integrity of its signature.

```sh
make build
codesign --verify --deep --strict --verbose=2 Skypro.app
```

The [bundling script](scripts/bundle_driver.sh) checks the driver package's SHA-256 and Developer ID Installer team (`G43BCU2T37`). The [installation script](scripts/install_vhid.sh) verifies the package again before installing it. The default build stops if the package is missing or verification fails. Check the source and version of your local copy against the expected SHA-256 below.

```text
854caad5ccd5bbcd06614bb7421b2202f328816cc3a14cb0a7fbb80c680fcc24
```

Optionally run `make test` to rebuild and run unit tests. Run `make test-ui` in a macOS graphical session to exercise the test panel. Testing with the approved driver and permissions on a real device is a separate step.

## Install and review permissions

- The build creates `Skypro.app` in the repository and leaves system driver installation to you. The default build uses an ad hoc signature. Checking signature integrity cannot establish the publisher's identity. Review any macOS warning before proceeding.
- This branch shares the upstream app's bundle identifier and filename. If you have an existing installation, quit it and back it up before copying the new build to Applications. Check the panel for the **Offline** label. Avoid running both versions at once.
- Read the disclaimer and decide whether to grant Screen Recording and Accessibility. Installing the virtual input driver and background service requires administrator approval. Follow the system prompts to allow the driver extension, then check that the required permissions and driver are ready. Only use Skypro on devices and applications you have permission to operate.
- To remove the driver, choose **⋯ → Uninstall Kernel Driver…** in the panel before removing the app. Deleting only the app leaves system components installed.

## Privacy and updates

**Use synthetic data in the test window.** The tester writes keystrokes and the full contents of its input field to `~/Library/Logs/SkyproTester/tester_events.log` in plain text, even before you click Send. The file can persist after the tester closes. Clear the log in the test window or restart the tester to truncate the file.

Window and input status travel over local Unix sockets. Local diagnostic counters support the panel, control interface, and tests. These changes cover this repository's code. They cannot constrain macOS security checks, third-party drivers, or other software using the local interface. See [offline scope](docs/OFFLINE.md) for details.

The app will not notify you about new versions. Review upstream changes manually, especially networking code, installation scripts, and driver dependencies. Rebuild and verify the app before replacing your copy.

## Credits and license

Created by tu95. Original code copyright © 2026 tu95. Distributed as is under the [MIT License](LICENSE). Thanks to upstream contributors sangcodex, Astro0701, hnzqcxy, yishu-ziyu, and wmc837911722-del. The third-party `Karabiner-DriverKit-VirtualHIDDevice` driver by Fumihiko Takayama (pqrs-org) has its own license terms.
