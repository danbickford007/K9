require "test_helper"

class SniffTest < ActiveSupport::TestCase
  test "has many kibbles" do
    sniff = sniffs(:one)
    assert_respond_to sniff, :kibbles
    assert sniff.kibbles.include?(kibbles(:one))
  end

  test "kibbles_count is integer" do
    sniff = sniffs(:one)
    assert sniff.kibbles_count.is_a?(Integer)
    assert sniff.kibbles_count >= 0
  end

  test "can create sniff with no attributes" do
    assert_difference("Sniff.count") do
      Sniff.create!
    end
  end
end
