require "application_system_test_case"

class KibblesTest < ApplicationSystemTestCase
  setup do
    @kibble = kibbles(:one)
  end

  test "visiting the index" do
    visit kibbles_url
    assert_selector "h1", text: "Kibbles"
  end

  test "should create kibble" do
    visit kibbles_url
    click_on "New kibble"

    fill_in "Line", with: @kibble.line
    fill_in "Local", with: @kibble.local
    fill_in "Proto", with: @kibble.proto
    fill_in "Remote", with: @kibble.remote
    fill_in "Sniff", with: @kibble.sniff_id
    fill_in "State", with: @kibble.state
    fill_in "Time", with: @kibble.time
    click_on "Create Kibble"

    assert_text "Kibble was successfully created"
    click_on "Back"
  end

  test "should update Kibble" do
    visit kibble_url(@kibble)
    click_on "Edit this kibble", match: :first

    fill_in "Line", with: @kibble.line
    fill_in "Local", with: @kibble.local
    fill_in "Proto", with: @kibble.proto
    fill_in "Remote", with: @kibble.remote
    fill_in "Sniff", with: @kibble.sniff_id
    fill_in "State", with: @kibble.state
    fill_in "Time", with: @kibble.time.to_s
    click_on "Update Kibble"

    assert_text "Kibble was successfully updated"
    click_on "Back"
  end

  test "should destroy Kibble" do
    visit kibble_url(@kibble)
    click_on "Destroy this kibble", match: :first

    assert_text "Kibble was successfully destroyed"
  end
end
