require "test_helper"

class KibblesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @kibble = kibbles(:one)
  end

  test "should get index" do
    get kibbles_url
    assert_response :success
  end

  test "should get new" do
    get new_kibble_url
    assert_response :success
  end

  test "should create kibble" do
    assert_difference("Kibble.count") do
      post kibbles_url, params: { kibble: { line: @kibble.line, local: @kibble.local, proto: @kibble.proto, remote: @kibble.remote, sniff_id: @kibble.sniff_id, state: @kibble.state, time: @kibble.time } }
    end

    assert_redirected_to kibble_url(Kibble.last)
  end

  test "should show kibble" do
    get kibble_url(@kibble)
    assert_response :success
  end

  test "should get edit" do
    get edit_kibble_url(@kibble)
    assert_response :success
  end

  test "should update kibble" do
    patch kibble_url(@kibble), params: { kibble: { line: @kibble.line, local: @kibble.local, proto: @kibble.proto, remote: @kibble.remote, sniff_id: @kibble.sniff_id, state: @kibble.state, time: @kibble.time } }
    assert_redirected_to kibble_url(@kibble)
  end

  test "should destroy kibble" do
    assert_difference("Kibble.count", -1) do
      delete kibble_url(@kibble)
    end

    assert_redirected_to kibbles_url
  end
end
