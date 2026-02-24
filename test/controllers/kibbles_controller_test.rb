require "test_helper"

class KibblesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @sniff = sniffs(:one)
    @kibble = kibbles(:one)
  end

  test "should get index" do
    get sniff_kibbles_url(@sniff)
    assert_response :success
  end

  test "should get new" do
    get new_sniff_kibble_url(@sniff)
    assert_response :success
  end

  test "should create kibble" do
    assert_difference("Kibble.count") do
      post sniff_kibbles_url(@sniff), params: {
        kibble: {
          time: 1.hour.ago,
          proto: "tcp",
          local: "1.2.3.4:80",
          remote: "5.6.7.8:12345",
          state: "ESTAB",
          line: "raw line",
          key: "tcp 1.2.3.4 5.6.7.8"
        }
      }
    end
    assert_redirected_to sniff_kibble_url(@sniff, Kibble.last)
  end

  test "should create kibble as json" do
    assert_difference("Kibble.count") do
      post sniff_kibbles_url(@sniff), params: {
        kibble: {
          time: 1.hour.ago.iso8601(3),
          proto: "tcp",
          local: "1.2.3.4:80",
          remote: "5.6.7.8:12345",
          state: "ESTAB",
          line: "raw line",
          key: "tcp 1.2.3.4 5.6.7.8"
        }
      }, as: :json
    end
    assert_response :created
  end

  test "should show kibble" do
    get sniff_kibble_url(@sniff, @kibble)
    assert_response :success
  end

  test "should get edit" do
    get edit_sniff_kibble_url(@sniff, @kibble)
    assert_response :success
  end

  test "should update kibble" do
    patch sniff_kibble_url(@sniff, @kibble), params: {
      kibble: { state: "TIME-WAIT", line: @kibble.line }
    }
    assert_redirected_to sniff_kibble_url(@sniff, @kibble)
  end

  test "should destroy kibble" do
    assert_difference("Kibble.count", -1) do
      delete sniff_kibble_url(@sniff, @kibble)
    end
    assert_redirected_to sniff_kibbles_url(@sniff)
  end
end
