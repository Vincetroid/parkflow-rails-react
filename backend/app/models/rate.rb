# Política de precios de un garage. Un garage puede tener varias tarifas
# históricas; solo las `active` se usan para cobrar.
class Rate < ApplicationRecord
  belongs_to :garage

  validates :name, presence: true
  validates :hourly_cents, numericality: { only_integer: true, greater_than: 0 }
  validates :daily_max_cents, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  scope :active, -> { where(active: true) }
end
