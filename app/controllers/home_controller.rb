# frozen_string_literal: true

require "rbconfig"

class HomeController < InertiaController
  skip_before_action :authenticate
  before_action :perform_authentication

  def index
    render inertia: {
      stats: {
        boot_id: LITEBUCKET_DEMO_BOOT_ID,
        vfs_loaded: LiteBucket.loaded?,
        ruby_version: RUBY_VERSION,
        platform: RbConfig::CONFIG["arch"],
        notes_count: Note.count,
        users_count: User.count
      }
    }
  end
end
