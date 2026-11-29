# Convert-it

Native iPhone conversion + calculator app (Swift/SwiftUI), with a shared math package.

## ConvertCore (domain math)

Pure Swift package under [`ConvertCore/`](ConvertCore/) — unit conversion, exact fractions, resistor color codes, Ohm’s law. No UI.

```bash
cd ConvertCore
swift test
```

See [`ConvertCore/README.md`](ConvertCore/README.md) for the module layout.

## iOS app

The SwiftUI shell lives separately (Xcode project). Open that project on a Mac once available; link the local `ConvertCore` package.
