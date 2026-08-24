module ApplicationHelper
  def page_title(title = nil)
    base = "Halo Status"
    title.present? ? "#{title} · #{base}" : base
  end

  def status_badge_class(status)
    case status.to_sym
    when :operational, "operational" then "badge-operational"
    when :degraded_performance, "degraded_performance" then "badge-degraded"
    when :partial_outage, "partial_outage" then "badge-partial"
    when :major_outage, "major_outage" then "badge-major"
    else "badge-neutral"
    end
  end

  def severity_color(severity)
    case severity.to_sym
    when :minor, "minor" then "text-amber-600 dark:text-amber-400"
    when :major, "major" then "text-orange-600 dark:text-orange-400"
    when :critical, "critical" then "text-red-600 dark:text-red-400"
    end
  end

  def time_ago_in_words_smart(time)
    return "just now" if time > 1.minute.ago
    time_ago_in_words(time) + " ago"
  end
end
