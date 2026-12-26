require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Filecrypt
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.0

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Uploaded files are only ever decoded in the Hot Cell container (see hotcell/),
    # which has no network, no secrets and no access to the app's files.
    config.active_storage.variant_processor = ActiveStorage::HotCell::Client::Transformers::Image::Vips
    config.active_storage.previewers = [ ActiveStorage::HotCell::Client::Previewers::Video::FFmpeg ]

    # Nothing uses the width, height or duration, and Rails reads them during the upload
    # request, so an upload would fail whenever the cell is down.
    config.active_storage.analyzers = []

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
