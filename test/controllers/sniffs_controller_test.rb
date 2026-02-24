require "test_helper"

class SniffsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @sniff = sniffs(:one)
  end

  test "should get index" do
    get sniffs_url
    assert_response :success
  end

  test "should get new" do
    get new_sniff_url
    assert_response :success
  end

  test "should create sniff" do
    assert_difference("Sniff.count") do
      post sniffs_url, params: { sniff: { kibbles_count: @sniff.kibbles_count } }
    end

    assert_redirected_to sniff_url(Sniff.last)
  end

  test "should show sniff" do
    get sniff_url(@sniff)
    assert_response :success
  end

  test "should get edit" do
    get edit_sniff_url(@sniff)
    assert_response :success
  end

  test "should update sniff" do
    patch sniff_url(@sniff), params: { sniff: { kibbles_count: @sniff.kibbles_count } }
    assert_redirected_to sniff_url(@sniff)
  end

  test "should destroy sniff" do
    assert_difference("Sniff.count", -1) do
      delete sniff_url(@sniff)
    end

    assert_redirected_to sniffs_url
  end
end
