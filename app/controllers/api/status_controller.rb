# frozen_string_literal: true

require "rbconfig"
require "socket"

module Api
  class StatusController < BaseController
    rate_limit to: 10,
      within: 1.minute,
      only: %i[flush doctor],
      with: -> { render json: {error: "Rate limit exceeded (10 requests/minute)."}, status: :too_many_requests }

    def show
      t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      conn = ActiveRecord::Base.connection
      integrity = conn.select_value("PRAGMA integrity_check")
      journal_mode = conn.select_value("PRAGMA journal_mode")
      db_uri = ActiveRecord::Base.connection_db_config.database.to_s
      notes_count = Note.count
      users_count = User.count
      sessions_count = Session.count
      latest = Note.recent.limit(10).map { |n| serialize_note(n) }
      read_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0) * 1000.0).round(2)

      local_sqlite_files = Dir.glob(Rails.root.join("storage", "*.sqlite3*")).size

      render json: {
        ok: integrity == "ok",
        boot_id: LITEBUCKET_DEMO_BOOT_ID,
        booted_at: LITEBUCKET_DEMO_BOOTED_AT,
        hostname: Socket.gethostname,
        pid: Process.pid,
        ruby_version: RUBY_VERSION,
        yjit_enabled: defined?(RubyVM::YJIT) ? RubyVM::YJIT.enabled? : false,
        platform: RbConfig::CONFIG["arch"],
        rails_env: Rails.env,
        read_ms: read_ms,
        litebucket: {
          gem_version: LiteBucket::VERSION,
          loaded: LiteBucket.loaded?,
          loaded_path: LiteBucket.loaded_path,
          draining: LiteBucket.draining?,
          database_uri: db_uri,
          integrity_check: integrity,
          journal_mode: journal_mode,
          local_sqlite_files: local_sqlite_files
        },
        counts: {
          notes: notes_count,
          users: users_count,
          sessions: sessions_count
        },
        latest_notes: latest
      }
    end

    def doctor
      report = LiteBucket.doctor
      render json: report, status: (report["ok"] ? :ok : :service_unavailable)
    end

    def flush
      t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      LiteBucket.flush!
      elapsed_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0) * 1000.0).round(2)
      render json: {flushed: true, boot_id: LITEBUCKET_DEMO_BOOT_ID, elapsed_ms: elapsed_ms}
    end

    def metrics
      render plain: LiteBucket.prometheus_metrics, content_type: "text/plain; version=0.0.4; charset=utf-8"
    end

    private

    def serialize_note(note)
      {
        id: note.id,
        title: note.title,
        body: note.body,
        author: note.author,
        durable: note.durable,
        boot_id: note.boot_id,
        created_at: note.created_at&.iso8601
      }
    end
  end
end
