---
name: splash-maintenance
description: >
  Use when developing, fixing, reviewing, or testing Splash itself: framework
  CTRL libraries, shape wrappers, input replay, guided macro recorder,
  tc_quide.pnl, visual checkpoints, framework-owned tests, or public API
  compatibility. Not for writing product tests that only consume Splash.
---

# Maintain Splash

## Scope

This skill is for framework maintainers. Consumer test authoring belongs to
`splash-test-authoring`, available separately in the usage skill package.
Do not load framework implementation guidance merely because a product test
imports a Splash class.

## Repository Release And DevOps Workflow

Before preparing or merging a Splash PR, read
[`DevOpsPlan.md`](../../../../DevOpsPlan.md). Use a Conventional Commit PR title;
the merge title determines the Direct-`main` release bump. `breaking` raises
a release to major, `enhancement` raises it to minor, and Dependabot SemVer
labels are respected. `docs`, `ci`, `test`, `chore`, `style`, `build`, and
`refactor` titles do not create releases by themselves.

## Workflow

1. Start from the failing framework behavior or requested public API change.
   Inspect the owning implementation and a neighboring framework test.
2. Keep reusable behavior in Splash, not in a product-specific test suite.
   Product selectors, fixtures, macros, and assertions remain with the consumer.
3. Preserve public CTRL APIs and existing recording/stop contracts unless a
   breaking change is explicitly requested. Keep supported execution modes
   and WinCC OA versions in mind.
4. Follow the repository's CTRL documentation, localization, formatting, and
   test conventions. Use the `winccoa-control-script` and `winccoa-qa` skills
   for language and quality checks. For formatting, use the
   `winccoa-ctl-code-style` skill from `wincc-oa-helper-tools`; run its check
   after formatting.
5. Do not use `DebugN`, `DebugTN`, or other `Debug*` calls for production
   logging. Use `OaLogger` instead: `info()` for normal status and `warning()`
   for failures. Keep only intentional debugger breakpoints and explicit
   no-publish sentinel calls.
6. Validate the changed behavior with focused framework tests. Execute GUI
   tests through WCCOAui; a CTRL-only checker cannot establish UI correctness.
   A zero process exit code without an OaTest summary is not a passing result.
7. Update the public documentation and the affected consumer skill when a
   supported workflow changes. Keep implementation details out of consumer
   guidance unless they are needed to use or diagnose the public API.
8. When reporting local validation in a PR, include the exact WinCC OA version
   and build, test runs/suites, passed/failed/aborted counts, and execution mode.
   Do not report only the controller exit code.

## Keep-Artifacts Maintenance

`-dbg splash.keepArtifacts` is an opt-in run mode. It must preserve normal
behavior when disabled and must never overwrite committed VP or capture
references automatically.

- `OaGuiTestScreenCapture.setArtifactMode()` creates and selects the run artifact
  directory; `getArtifactRunId()` supplies the shared run ID.
- `OaGuiTestScreenCapture.writeManifest()` writes only in keep-artifacts mode.
- `SplashVp.setArtifactMode()` and `SplashVpPanel.getMetaRelPath()` route VP
  writes to the same run ID under `data/splash/artifacts/<run-id>/vps/`.
- `OaGuiTest.beforeTc()` creates the run ID once and synchronizes capture and
  VP artifact mode for every test case.
- Failure capture metadata and the manifest must not expose unresolved shape or
  panel objects; record serializable IDs, paths and values only.

Add OaTest coverage for normal paths, keep-artifacts paths, manifest metadata,
run-ID reuse, shape-VP layout and panel-VP layout. UI screenshots still require
an integration run through WCCOAui; CTRL-only tests cannot prove image capture.

## Focused Maintainer Skills

- [Guide panel and stop handshake](../tc-quide-panel/SKILL.md): panel ownership,
  configuration compatibility, recorder integration, and guide contract tests.
- [GUI shape-wrapper tests](../winccoa-gui-shape-tests/SKILL.md): isolated panels,
  dynamic shapes, wrapper validation, and framework test lifecycle.

## Ownership

- Framework implementation: `src/Splash/scripts/libs`.
- Shape wrappers: `src/Splash/scripts/libs/classes/splash/shapes`.
- Framework panels: `src/Splash/panels`.
- Framework tests: `tests/WinCC_OA_Test/TestSuites`.
- Published framework documentation: `src/Splash/docs`.
- Authored AI skills: `.apm/skills`; do not edit deployed copies as sources.

---

<!-- markdownlint-disable-next-line MD033 -->
<center>Made with ❤️ for and by the WinCC OA community</center>
