require "test_helper"

class RedirectsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @standard_link = Link.create!(original_url: "https://example.com/path", short_code: "std123")
    @complex_link  = Link.create!(original_url: "https://google.com/search?q=space brackets [v1]", short_code: "cmplx7")
  end

  test "should render checkpoint screen with correct target domain" do
    get "/#{@standard_link.short_code}"
    
    assert_response :success
    
    # Assert that the parsed domain appears in the page body text
    assert_match "example.com", response.body
  end

  test "should handle complex paths using native cleanup without throwing a 500 crash" do
    get "/#{@complex_link.short_code}"
    
    assert_response :success
    assert_match "google.com", response.body
  end

  test "should redirect to root path if short code is not found" do
    get "/missin" # 6 chars to match route's short_code constraints in routes.rb
    
    assert_redirected_to root_path
  end
end