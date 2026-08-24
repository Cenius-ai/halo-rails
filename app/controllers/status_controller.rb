class StatusController < ApplicationController
  # Public status page — all services with active incidents
  def index
    @services = Service.order(:name).includes(:incidents)
    @active_incidents = Incident.where.not(status: :resolved)
                                .includes(:service)
                                .order(severity: :desc, created_at: :desc)
  end

  # Service detail page with uptime chart
  def show
    @service = Service.find_by!(slug: params[:slug])
    @uptime_data = @service.uptime_data(days: 90)
    @past_incidents = @service.incidents
                              .includes(:incident_updates)
                              .order(created_at: :desc)
                              .limit(15)
  end
end
