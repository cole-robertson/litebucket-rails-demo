# frozen_string_literal: true

require "rbconfig"
require "socket"

class DashboardController < InertiaController
  def index
    integrity = ActiveRecord::Base.connection.select_value("PRAGMA integrity_check")
    render inertia: {
      notes: Note.recent.limit(50).map do |n|
        {
          id: n.id,
          title: n.title,
          body: n.body,
          author: n.author,
          durable: n.durable,
          boot_id: n.boot_id,
          created_at: n.created_at&.iso8601
        }
      end,
      status: {
        boot_id: LITEBUCKET_DEMO_BOOT_ID,
        booted_at: LITEBUCKET_DEMO_BOOTED_AT,
        hostname: Socket.gethostname,
        ruby_version: RUBY_VERSION,
        platform: RbConfig::CONFIG["arch"],
        vfs_loaded: LiteBucket.loaded?,
        integrity: integrity,
        database_uri: ActiveRecord::Base.connection_db_config.database.to_s,
        notes_count: Note.count,
        users_count: User.count
      }
    }
  end
end
