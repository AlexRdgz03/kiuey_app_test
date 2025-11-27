class UrgentOrdersReportJob < ApplicationJob
  queue_as :default

  def perform(*args)
    UrgentOrdersReportService.run
  end
end
