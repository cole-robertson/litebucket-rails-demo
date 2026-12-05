# frozen_string_literal: true

require "securerandom"

LITEBUCKET_DEMO_BOOT_ID = SecureRandom.hex(6)
LITEBUCKET_DEMO_BOOTED_AT = Time.now.utc.iso8601
