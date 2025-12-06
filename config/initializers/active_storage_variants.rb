# Force load image_processing and mini_magick so Active Storage can generate variants without lazy-load race issues.
require 'image_processing'
require 'mini_magick'

Rails.logger.info "[ActiveStorage] image_processing #{ImageProcessing::VERSION} / MiniMagick loaded" if defined?(ImageProcessing)

