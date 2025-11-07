require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  fixtures :users

  setup do
    @user = users(:one)
  end
  test "should get profile" do
    sign_in @user
    get users_profile_url
    assert_response :success
  end
end
