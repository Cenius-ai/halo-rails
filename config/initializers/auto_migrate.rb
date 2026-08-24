# Auto-migrate and seed on first request for zero-config boots.

# Remove CheckPending at middleware config time (before the stack is frozen)
Rails.application.config.middleware.delete(ActiveRecord::Migration::CheckPending) rescue nil

class AutoMigrateMiddleware
  def initialize(app)
    @app = app
    @done = false
  end

  def call(env)
    unless @done
      @done = true
      begin
        ctx = ActiveRecord::Migration.new.migration_context
        migrated = ActiveRecord::SchemaMigration.all.pluck(:version)
        pending = ctx.migrations.reject { |m| migrated.include?(m.version) }

        if pending.any?
          Rails.logger.info "[AutoMigrate] Running #{pending.size} pending migrations..."
          ActiveRecord::Migrator.new(:up, ctx.migrations, ActiveRecord::SchemaMigration).migrate
        end

        # Seed if database is empty
        if ActiveRecord::Base.connection.table_exists?("services")
          count = ActiveRecord::Base.connection.select_value("SELECT COUNT(*) FROM services")
          if count.to_i.zero?
            Rails.logger.info "[AutoMigrate] Seeding demo data..."
            Rails.application.load_seed
          end
        end
      rescue ActiveRecord::NoDatabaseError, ActiveRecord::StatementInvalid, ActiveRecord::PendingMigrationError => e
        Rails.logger.info "[AutoMigrate] #{e.class} — retrying next request"
        @done = false
      rescue => e
        Rails.logger.warn "[AutoMigrate] #{e.class}: #{e.message}"
      end
    end

    @app.call(env)
  end
end

Rails.application.config.middleware.insert_before(0, AutoMigrateMiddleware)
