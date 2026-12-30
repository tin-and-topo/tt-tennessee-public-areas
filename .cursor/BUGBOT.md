# Bugbot review rules

Review this repository only for real bugs, security issues, and broken builds.

- Flag incorrect behavior, failing setup or CI, leaked secrets, and unsafe handling of credentials or spatial writes.
- Skip style nitpicks, wording preferences, and speculative edge cases in local development scripts.
- Treat `scripts/setup.sh`, the dev container, Cursor environment, and CI as the supported setup path.
