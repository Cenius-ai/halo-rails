class IncidentsController < ApplicationController
  # Public incident detail page with timeline
  def show
    @incident = Incident.includes(:service, :incident_updates).find(params[:id])
  end
end
