require "test_helper"

class KibbleTest < ActiveSupport::TestCase
  test "belongs to sniff" do
    kibble = kibbles(:one)
    assert_respond_to kibble, :sniff
    assert_equal sniffs(:one), kibble.sniff
  end

  test "can create with sniff and attributes" do
    sniff = sniffs(:one)
    assert_difference("Kibble.count") do
      Kibble.create!(
        sniff: sniff,
        proto: "tcp",
        local: "0.0.0.0:80",
        remote: "1.2.3.4:12345",
        state: "ESTAB",
        line: "raw",
        key: "tcp 0.0.0.0 1.2.3.4"
      )
    end
  end

  test "increments sniff kibbles_count on create" do
    sniff = sniffs(:one)
    before = sniff.kibbles_count
    Kibble.create!(sniff: sniff, proto: "tcp", local: "-", remote: "-", state: "-")
    sniff.reload
    assert_equal before + 1, sniff.kibbles_count
  end

  test "decrements sniff kibbles_count on destroy" do
    kibble = kibbles(:one)
    sniff = kibble.sniff
    before = sniff.kibbles_count
    kibble.destroy!
    sniff.reload
    assert_equal before - 1, sniff.kibbles_count
  end
end
