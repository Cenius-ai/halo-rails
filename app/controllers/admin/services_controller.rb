class Admin::ServicesController < ApplicationController
  layout "admin"
  before_action :authenticate_admin!
  before_action :set_service, only: [:edit, :update, :destroy]

  def index
    @services = Service.order(:name).includes(:incidents)
  end

  def new
    @service = Service.new
  end

  def create
    @service = Service.new(service_params)

    if @service.save
      @service.service_status_changes.create!(status: :operational, changed_at: Time.current)
      redirect_to admin_services_path, notice: "Service created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @service.update(service_params)
      redirect_to admin_services_path, notice: "Service updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @service.destroy
    redirect_to admin_services_path, notice: "Service deleted successfully."
  end

  private

  def set_service
    @service = Service.find(params[:id])
  end

  def service_params
    params.require(:service).permit(:name, :description, :current_status)
  end
end
