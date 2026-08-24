class Admin::IncidentsController < ApplicationController
  layout "admin"
  before_action :authenticate_admin!
  before_action :set_incident, only: [:show, :edit, :update, :destroy]

  def show
    @updates = @incident.incident_updates.ordered
    @update = @incident.incident_updates.new
  end

  def edit
  end

  def update
    if @incident.update(incident_params)
      redirect_to admin_incident_path(@incident), notice: "Incident updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    service = @incident.service
    @incident.destroy
    redirect_to admin_service_incidents_path(service), notice: "Incident deleted successfully."
  end

  private

  def set_incident
    @incident = Incident.find(params[:id])
  end

  def incident_params
    params.require(:incident).permit(:title, :description, :severity, :status)
  end
end
