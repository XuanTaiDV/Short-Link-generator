require "test_helper"

class ShortLinksControllerTest < ActionDispatch::IntegrationTest
  test "should get redirect" do
    get short_links_redirect_url
    assert_response :success
  end

  test "should get show" do
    get short_links_show_url
    assert_response :success
  end

  test "should get create" do
    get short_links_create_url
    assert_response :success
  end
end
