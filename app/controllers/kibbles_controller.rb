class KibblesController < ApplicationController
  layout "dashboard"
  before_action :set_sniff
  before_action :set_kibble, only: %i[ show edit update destroy ]

  # GET /kibbles or /kibbles.json
  def index
    @kibbles = Kibble.all.order(created_at: :desc)
  end

  # GET /kibbles/1 or /kibbles/1.json
  def show
  end

  # GET /kibbles/new
  def new
    @kibble = Kibble.new
  end

  # GET /kibbles/1/edit
  def edit
  end

  # POST /kibbles or /kibbles.json
  def create
    @kibble = @sniff.kibbles.build(kibble_params)

    respond_to do |format|
      if @kibble.save
        format.html { redirect_to [@sniff, @kibble], notice: "Kibble was successfully created." }
        format.json { render :show, status: :created, location: [@sniff, @kibble] }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @kibble.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /kibbles/1 or /kibbles/1.json
  def update
    respond_to do |format|
      if @kibble.update(kibble_params)
        format.html { redirect_to [@sniff, @kibble], notice: "Kibble was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: [@sniff, @kibble] }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @kibble.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /kibbles/1 or /kibbles/1.json
  def destroy
    @kibble.destroy!

    respond_to do |format|
      format.html { redirect_to sniff_kibbles_path(@sniff), notice: "Kibble was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    def set_sniff
      @sniff = Sniff.find params[:sniff_id]
    end

    # Use callbacks to share common setup or constraints between actions.
    def set_kibble
      @kibble = Kibble.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    # fetch allows JSON requests where "kibble" may be nested under string keys.
    def kibble_params
      params.fetch(:kibble, {}).permit(:time, :key, :proto, :local, :remote, :state, :line, :sniff_id)
    end
end
