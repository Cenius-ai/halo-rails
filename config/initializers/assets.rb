Rails.application.config.assets.paths << Rails.root.join("vendor/javascript")
Rails.application.config.assets.precompile += %w[ Chart.bundle.js chartkick.js ]
