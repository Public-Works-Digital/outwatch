class Admin::MunicipalitiesController < Admin::BaseController
  before_action :require_site_admin!
  before_action :set_municipality, only: [ :show, :edit, :update, :destroy ]

  def index
    @municipalities = Municipality.all.order(:name)
  end

  def show
    @users = @municipality.users.includes(:municipality)
    @admins = @municipality.admins
    @pending_invitations = @municipality.invitations.pending
  end

  def new
    @municipality = Municipality.new
  end

  def create
    @municipality = Municipality.new(municipality_params)

    if @municipality.save
      redirect_to admin_municipality_path(@municipality), notice: "Municipality was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @municipality.update(municipality_params)
      redirect_to admin_municipality_path(@municipality), notice: "Municipality was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @municipality.users.empty?
      @municipality.destroy
      redirect_to admin_municipalities_path, notice: "Municipality was successfully deleted."
    else
      redirect_to admin_municipality_path(@municipality), alert: "Cannot delete municipality with existing users."
    end
  end

  private

  def set_municipality
    @municipality = Municipality.find_by!(slug: params[:id])
  end

  def municipality_params
    params.require(:municipality).permit(:name, :slug, :active, settings: {})
  end
end
