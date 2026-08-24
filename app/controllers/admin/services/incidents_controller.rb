class Admin::Services::IncidentsController < ApplicationController
  layout "admin"
  before_action :authenticate_admin!
  before_action :set_service

  def index
    @incidents = @service.incidents.includes(:incident_updates).order(created_at: :desc)
    render template: "admin/incidents/index"
  end

  def new
    @incident = @service.incidents.new
    render template: "admin/incidents/new"
  end

  def create
    @incident = @service.incidents.new(incident_params)

    if @incident.save
      redirect_to admin_incident_path(@incident), notice: "Incident created successfully."
    else
      render template: "admin/incidents/new", status: :unprocessable_entity
    end
  end

  private

  def set_service
    @service = Service.find(params[:service_id])
  end

  def incident_params
    params.require(:incident).permit(:title, :description, :severity, :status)
  end
end
