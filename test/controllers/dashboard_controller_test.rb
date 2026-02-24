require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "should get home" do
    get root_url
    assert_response :success
  end

  test "should get dashboard home path" do
    get "/dashboard/home"
    assert_response :success
  end

  test "should get sniff" do
    get dashboard_sniff_url
    assert_response :success
  end
end
