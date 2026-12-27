## 2.0.1 (Next)

* [#30](https://github.com/dblock/ARTiledImageView/pull/30): Report code coverage to Coveralls from the test workflow - [@dblock](https://github.com/dblock).
* [#33](https://github.com/dblock/ARTiledImageView/pull/33): Release with swift-package-release 0.2.0 - [@dblock](https://github.com/dblock).
* [#34](https://github.com/dblock/ARTiledImageView/pull/34): Improve test coverage of the scroll view gestures and zoom, tile drawing and downloading, and the web tile cache - [@dblock](https://github.com/dblock).
* [#35](https://github.com/dblock/ARTiledImageView/pull/35): Retry snapshot tests for a few seconds, instead of failing when a slow runner snapshots a view before its tiles have drawn - [@dblock](https://github.com/dblock).
* [#36](https://github.com/dblock/ARTiledImageView/pull/36): Pin GitHub Actions to commit SHAs, and have Dependabot update them, except swift-package-release - [@dblock](https://github.com/dblock).

## 2.0.0 (2026/12/16)

* [#21](https://github.com/dblock/ARTiledImageView/pull/21): Upgrade to SDWebImage 5, requires iOS 9 or newer - [@lexuanquynh](https://github.com/lexuanquynh).
* [#21](https://github.com/dblock/ARTiledImageView/pull/21): Pass the tiled image view, not a possibly released one, to `didDownloadTiledImage` - [@lexuanquynh](https://github.com/lexuanquynh).
* [#20](https://github.com/dblock/ARTiledImageView/pull/20), [#19](https://github.com/dblock/ARTiledImageView/issues/19): Read the tile size and bounds without touching UIKit from the tiled layer's background drawing threads - [@orta](https://github.com/orta).
* [#22](https://github.com/dblock/ARTiledImageView/pull/22): Replace Travis CI with GitHub Actions - [@dblock](https://github.com/dblock).
* [#25](https://github.com/dblock/ARTiledImageView/pull/25): Require iOS 12 or newer, the oldest iOS that current Xcode builds for - [@dblock](https://github.com/dblock).
* [#26](https://github.com/dblock/ARTiledImageView/pull/26): Replace CocoaPods with Swift Package Manager, add `Package.swift`, and move the tests to XCTest and iOSSnapshotTestCase - [@dblock](https://github.com/dblock).
* [#27](https://github.com/dblock/ARTiledImageView/pull/27): Default the tile size of the bundled data sources to 512 and don't draw with a zero tile size, [#4](https://github.com/dblock/ARTiledImageView/issues/4) - [@dblock](https://github.com/dblock).
* [#28](https://github.com/dblock/ARTiledImageView/pull/28): Show a border and the rect of a tile in the Xcode Quick Look preview of an `ARTile`, [#3](https://github.com/dblock/ARTiledImageView/issues/3) - [@dblock](https://github.com/dblock).
* [#29](https://github.com/dblock/ARTiledImageView/pull/29): Release with [swift-package-release](https://github.com/dblock/swift-package-release), and point the podspec at this repository - [@dblock](https://github.com/dblock).

## 1.2.2 (05/11/2014)

* Use code from PSTCenteredScrollView for centering when scrolling out - (@orta)[http://github.com/orta]

## 1.2.1 (13/08/2014)

* Added initializer to `ARTiledImageView` to specify a minimum size for the image - [@ashfurrow](http://github.com/AshFurrow).


## 1.2.0 (15/07/2014)

* [#5](https://github.com/dblock/ARTiledImageView/issues/5): Improved centering behavior when zooming out - [@orta](https://github.com/orta).
* [#5](https://github.com/dblock/ARTiledImageView/issues/5): Fixed zoom animations behavior with a backing image view - [@orta](https://github.com/orta).
* [#5](https://github.com/dblock/ARTiledImageView/issues/5): Exposed the double tap gesture on ARTiledImageScrollView - [@orta](https://github.com/orta).
* [#7](https://github.com/dblock/ARTiledImageView/issues/7): Fixed `[ARTiledImageScrollView setMaxMinZoomScalesForCurrentBounds]` to work with `contentMode` - [@orta](https://github.com/orta).

## 1.1.1 (5/29/2014)

* [#2](https://github.com/dblock/ARTiledImageView/issues/2): Fixed crash in `[ARTiledImageView downloadAndRedrawTilesWithURLs:]`, (ARTiledImageView.m:154) - [@dblock](https://github.com/dblock).

## 1.1.0 (5/1/2014)

* Added `ARTiledImageScrollView.backgroundImage` - [@dblock](https://github.com/dblock).
* Exposed `ARTile`, drawing now goes through `ARTile#drawInRect` - [@dblock](https://github.com/dblock).

## 1.0.0 (3/15/2014)

* Initial public release - [@dblock](https://github.com/dblock).
