class UrgentOrdersMailer < ApplicationMailer

  def weekly_report(responsible, orders)
    @responsible = responsible
    @orders      = orders

    mail(
      to: 'arodriguezg@uach.mx',
      subject: 'Urgent production orders due in the next 7 days'
    )
  end

end
