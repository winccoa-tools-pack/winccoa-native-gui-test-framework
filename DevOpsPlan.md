# DevOps and Release Plan

Splash uses a Direct-`main` release workflow. It does not use `develop`, release
branches, hotfix branches, or release PRs.

## Pull Request Titles

Every pull request title must use a Conventional Commit header:

```text
<type>(<scope>)!: <subject>
```

The scope is optional. The `!` is optional and marks a breaking change.

| Prefix | Release effect |
| --- | --- |
| `feat(...)` | Minor bump; in `0.x` it becomes patch |
| `fix(...)` | Patch bump |
| `perf(...)` | Patch bump |
| `revert(...)` | Patch bump |
| `feat(...)!`, `fix(...)!`, or `BREAKING CHANGE:` | Major bump; in `0.x` it becomes minor |
| `docs`, `style`, `test`, `build`, `ci`, `chore`, `refactor` | No release by itself |

Examples:

```text
feat(splash): add semantic click helpers
fix(shape): preserve right-button modifier state
perf(recorder): reduce pointer event duplicates
feat(api)!: replace the legacy player constructor
chore(deps): refresh GitHub Actions dependencies
```

The PR title is checked before merge and must remain valid if the repository
uses squash merging. Dependabot PR titles are handled through Dependabot
metadata and SemVer labels.

## Dependabot

Dependabot pull requests use these labels when version-update metadata is
available:

| Label | Release effect |
| --- | --- |
| `version-update:semver-major` | Major bump; `0.x` becomes minor |
| `version-update:semver-minor` | Minor bump; `0.x` becomes patch |
| `version-update:semver-patch` | Patch bump |
| `dependencies` | No independent bump without a SemVer label |

Repository-specific PR labels can raise the bump:

| Label | Release effect |
| --- | --- |
| `breaking` | Major bump |
| `enhancement` | Minor bump |

The strongest signal between the PR title, associated commit, and labels wins.

## Release Version

Versions use plain stable SemVer tags:

```text
vMAJOR.MINOR.PATCH
```

The package starts at `0.1.0` after the first release-worthy change.
Only the changes since the latest stable release tag are evaluated.
Multiple commits in one merge do not create multiple releases.

No merge-worthy change is a release-worthy change when the strongest Conventional
Commit or Dependabot signal is one of `docs`, `style`, `test`, `build`, `ci`,
`chore`, or `refactor`.

## Release Trigger

The `Package` workflow runs after successful `CI` and `Docs` runs on `main`, or
through manual dispatch. It resolves one version for the source commit and exits
without publishing when:

- CI or Docs failed;
- no release-worthy change exists since the latest stable tag; or
- the resolved release already exists.

A rerun never overwrites an existing tag or release asset.

## Release Assets

Each stable release contains:

- `splash-MAJOR.MINOR.PATCH.zip`;
- `SHA256SUMS.txt`;
- `package-manifest.json`.

The package manifest records the package name, format, version, source commit,
and supported WinCC OA 3.21/3.22 versions. Runtime `log/` directories are excluded.

## Recovery

If building or publication fails, repair the workflow or package script and
rerun the original source commit. Do not delete or replace a successful release
unless it is withdrawn intentionally. A failed attempt must not leave a partial
release with assets that differ from the source commit.

---

<!-- markdownlint-disable-next-line MD033 -->
<center>Made with ❤️ for and by the WinCC OA community</center>
