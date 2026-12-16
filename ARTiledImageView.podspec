Pod::Spec.new do |s|
  s.name             = "ARTiledImageView"
  s.version          = "2.0.0"
  s.summary          = "Display, pan and deep zoom with tiled images."
  s.description      = "Display, pan and deep zoom with tiled images on iOS."
  s.homepage         = "https://github.com/dblock/ARTiledImageView"
  s.screenshots      = "https://raw.github.com/dblock/ARTiledImageView/master/Screenshots/goya1.png", "https://raw.github.com/dblock/ARTiledImageView/master/Screenshots/goya2.png"
  s.license          = "MIT"
  s.author           = { "dblock" => "dblock@dblock.org", "orta" => "orta.therox@gmail.com" }
  s.source           = { :git => "https://github.com/dblock/ARTiledImageView.git", :tag => s.version.to_s }
  s.social_media_url = 'https://twitter.com/dblockdotorg'
  s.platform         = :ios, '12.0'
  s.requires_arc     = true
  s.source_files     = 'Sources/ARTiledImageView/**/*.{h,m}'
  s.public_header_files = 'Sources/ARTiledImageView/include/ARTiledImageView/*.h'
  s.frameworks       = 'Foundation', 'UIKit', 'CoreGraphics'
  s.dependency         'SDWebImage/Core', '~> 5.0'
end
