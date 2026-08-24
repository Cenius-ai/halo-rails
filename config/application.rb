require_relative "boot"
require "rails/all"

Bundler.require(*Rails.groups)

module Halo
  class Application < Rails::Application
    config.load_defaults 7.1

    # Autoload paths
    config.autoload_lib(ignore: %w[assets tasks])

    # Time zone
    config.time_zone = "UTC"

    # Generators
    config.generators do |g|
      g.assets false
      g.helper false
      g.test_framework :test_unit, fixture: false
    end

    # Secret key base fallback for dev — generated fresh on install in production
    config.secret_key_base = ENV.fetch("SECRET_KEY_BASE") do
      "cenius-dev-04a8f1e9c7b3d256a4f8c09e17b2d348e1f6a9c0b42d37e58f1c6a9d03b27e41a8f5c06b1d93e47a028f3c5d96b14e"
    end

    # Accept all hosts
    config.hosts.clear

    # Never force SSL (plain HTTP for preview)
    config.force_ssl = false

    # Disable pending-migration page-load error — we auto-migrate on boot
    config.active_record.migration_error = false
  end
end
