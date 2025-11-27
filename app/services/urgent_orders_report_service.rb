class UrgentOrdersReportService
  def self.run
    start_date = Date.current
    end_date   = 1.week.from_now.to_date

    urgent_orders = ProductionOrder.where(type: "UrgentOrder").where(deadline_date: start_date..end_date)


    return if urgent_orders.empty?

    urgent_orders.group_by(&:responsible).each do |responsible, orders|
      next if responsible.nil?
      UrgentOrdersMailer.weekly_report(responsible, orders).deliver_later
    end
  end
end
