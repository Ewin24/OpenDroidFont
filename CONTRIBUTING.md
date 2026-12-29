# Contributing

Contributions are welcome in Spanish or English: code, translations, documentation and, above all, reports from real phones.

## Test a phone

This is what the project needs most now. Follow "Run the phase 0 test" in the [README](README.md) and open an issue with the report from the app. Read it before posting: it contains the phone model and system versions, but no accounts or serial numbers.

## Change the code

1. For a large change, open an issue first to agree on the approach.
2. Create a branch and keep each commit to one purpose, with its tests.
3. Run `flutter test` and `flutter analyze`. Both must pass.
4. Write commits as `<gitmoji> <type>(<scope>): <subject>`, for example `🐛 fix(fonts): reject empty name tables`.
5. Open a pull request that says what changed and which phone you tested it on, if any.

Changes that bypass the authorization of Xiaomi or any other manufacturer are not accepted. Neither are commercial fonts, nor fonts without a clear open license.

## License of contributions

Under section 5 of the [Apache License 2.0](LICENSE), contributions you submit are licensed under that same license unless you state otherwise. You keep your copyright.
