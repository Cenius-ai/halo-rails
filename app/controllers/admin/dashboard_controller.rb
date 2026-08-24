class Admin::DashboardController < ApplicationController
  layout "admin"
  before_action :authenticate_admin!

  def index
    @services = Service.order(:name)
    @active_incidents = Incident.where.not(status: :resolved)
                                .includes(:service)
                                .order(severity: :desc, created_at: :desc)
    @recent_updates = IncidentUpdate.includes(incident: :service)
                                    .order(created_at: :desc)
                                    .limit(10)

    @total_services = Service.count
    @total_incidents = Incident.count
    @active_count = @active_incidents.count
    @resolved_today = Incident.where(resolved_at: Time.current.all_day).count
  end
end
