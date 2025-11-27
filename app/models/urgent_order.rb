class UrgentOrder < ProductionOrder
  validates :deadline_date, presence: true
end
