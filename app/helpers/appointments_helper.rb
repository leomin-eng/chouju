module AppointmentsHelper
  # 月のカレンダーに表示する日付を、1週間(日〜土)ごとにまとめて返す
  def calendar_weeks(month)
    first_day = month.beginning_of_month.beginning_of_week(:sunday)
    last_day = month.end_of_month.end_of_week(:sunday)
    (first_day..last_day).to_a.each_slice(7).to_a
  end

  def calendar_day_class(day, month)
    classes = []
    classes << "calendar-other-month" unless day.month == month.month
    classes << "calendar-today" if day == Date.current
    classes.join(" ")
  end

  def status_options
    Appointment.statuses.keys.map do |key|
      [ I18n.t("activerecord.attributes.appointment.statuses.#{key}"), key ]
    end
  end
end
