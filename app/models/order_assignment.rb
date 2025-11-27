class OrderAssignment < ApplicationRecord
  belongs_to :user
  belongs_to :production_order
end
