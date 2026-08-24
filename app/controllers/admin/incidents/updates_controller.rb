class Admin::Incidents::UpdatesController < ApplicationController
  layout "admin"
  before_action :authenticate_admin!
  before_action :set_incident

  def create
    @update = @incident.incident_updates.new(update_params)

    if @update.save
      redirect_to admin_incident_path(@incident), notice: "Update posted successfully."
    else
      @updates = @incident.incident_updates.ordered
      render "admin/incidents/show", status: :unprocessable_entity
    end
  end

  private

  def set_incident
    @incident = Incident.find(params[:incident_id])
  end

  def update_params
    params.require(:incident_update).permit(:content)
  end
end
