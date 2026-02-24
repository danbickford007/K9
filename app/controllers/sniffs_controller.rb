class SniffsController < ApplicationController
  layout "dashboard"
  before_action :set_sniff, only: %i[ show edit update destroy ]

  # GET /sniffs or /sniffs.json
  def index
    @sniffs = Sniff.all.order(created_at: :desc)
  end

  # GET /sniffs/1 or /sniffs/1.json
  def show
  end

  # GET /sniffs/new
  def new
    @sniff = Sniff.new
  end

  # GET /sniffs/1/edit
  def edit
  end

  # POST /sniffs or /sniffs.json
  def create
    @sniff = Sniff.new(sniff_params)

    respond_to do |format|
      if @sniff.save
        format.html { redirect_to @sniff, notice: "Sniff was successfully created." }
        format.json { render :show, status: :created, location: @sniff }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @sniff.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /sniffs/1 or /sniffs/1.json
  def update
    respond_to do |format|
      if @sniff.update(sniff_params)
        format.html { redirect_to @sniff, notice: "Sniff was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @sniff }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @sniff.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /sniffs/1 or /sniffs/1.json
  def destroy
    @sniff.destroy!

    respond_to do |format|
      format.html { redirect_to sniffs_path, notice: "Sniff was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_sniff
      @sniff = Sniff.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    # fetch allows create with empty body (e.g. Record button sends { sniff: {} } or no sniff key).
    def sniff_params
      params.fetch(:sniff, {}).permit(:kibbles_count)
    end
end
