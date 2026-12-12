module HealthRecordsHelper
  def display_value(value, unit = nil)
    return "-" if value.nil?

    "#{number_with_precision(value, precision: 1, strip_insignificant_zeros: true)}#{unit}"
  end

  def display_recorded_at(time)
    l(time, format: "%Y/%m/%d %H:%M")
  end
end
