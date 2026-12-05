# frozen_string_literal: true

class Note < ApplicationRecord
  validates :title, presence: true, length: {maximum: 120}
  validates :body, length: {maximum: 1000}, allow_blank: true

  scope :recent, -> { order(id: :desc) }
end
