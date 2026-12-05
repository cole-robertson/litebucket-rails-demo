# frozen_string_literal: true

class Note < ApplicationRecord
  validates :title, presence: true, length: {maximum: 200}

  scope :recent, -> { order(id: :desc) }
end
