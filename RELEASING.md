# Releasing

Releases are made by [swift-package-release](https://github.com/dblock/swift-package-release) from a GitHub workflow. Nothing here authorizes releasing: a release needs the maintainer's explicit go-ahead each time.

## What a Release Is

Swift Package Manager resolves a version from a Git tag, so a release is a tag and a GitHub Release. The [Swift Package Index](https://swiftpackageindex.com) lists the package once and then finds new tags by itself. CocoaPods trunk is read-only, so nothing is pushed there, and `ARTiledImageView.podspec` only keeps its version in step for projects that point CocoaPods at this repository.

## Releasing

1. Check that `master` is green, and that `CHANGELOG.md` lists everything that changed, under a heading that names the version, such as `## 2.0.0 (Next)`. Use a new major version for a breaking change.
2. Run the `Release` workflow on `master` from the Actions tab, or with `gh workflow run release.yml`. Give `bump` as `major`, `minor`, `patch`, or an exact version only to override the heading.
3. The workflow dates the changelog section, sets the version in `ARTiledImageView.podspec` and the `from:` version in the README, commits "Release X.Y.Z", tags it, pushes the branch and the tag together, creates the GitHub Release with the changelog entries as its notes, and starts the next patch version.
4. Check that the tag and the GitHub Release exist, that `master` ends with the "Preparing next development iteration" commit, and that a package that depends on the tag resolves it.

The workflow pushes straight to `master`. The branch ruleset forbids force pushes and deletion and has no pull request requirement for this reason. Ordinary development still goes through pull requests.

To upgrade swift-package-release, change the commit and version comment of the `uses:` line and the `spr-ref` input in `.github/workflows/release.yml` together. Dependabot updates the other actions, but it ignores this one because it cannot change `spr-ref`.

To check a release without changing anything, build `spr` from a [release of swift-package-release](https://github.com/dblock/swift-package-release/releases) and run `spr release --dry-run` from a clean checkout of `master` at the tip of `origin`.

## Swift Package Index

The release ends by checking this package on the Swift Package Index, which needs nothing once the package is listed. The first time, the workflow's token cannot open the listing request on the index's repository, so the job log warns and prints a link that opens the index's form with this package filled in. Submit it once, or run `spr index` on a machine where `gh` is signed in, then check that the index's automated check replied. The package must be public, with a `Package.swift` at the root and a version tag.

## Recovery

`spr` never moves or deletes a tag. If a release stops after the push, read the last line it printed, check what exists on the remote, and finish only the missing steps by hand, such as `gh release create <tag> --verify-tag --notes-file <notes>`, or adding the next `## <version> (Next)` heading and version.
