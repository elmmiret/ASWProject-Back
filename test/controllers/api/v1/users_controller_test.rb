require "test_helper"

module Api
  module V1
    class UsersControllerTest < ActionDispatch::IntegrationTest
      fixtures :users

      setup do
        @user = users(:one)
        @api_key = @user.api_key
      end

      test "should update user bio" do
        new_bio = "Updated bio for test"
        put "/api/v1/users/me", 
            params: { user: { bio: new_bio } }, 
            headers: { "X-Api-Key" => @api_key }
        
        assert_response :success
        @user.reload
        assert_equal new_bio, @user.bio
      end

      test "should not update user email" do
        original_email = @user.email
        new_email = "hacked@example.com"
        
        put "/api/v1/users/me", 
            params: { user: { email: new_email } }, 
            headers: { "X-Api-Key" => @api_key }
        
        assert_response :success
        @user.reload
        assert_equal original_email, @user.email
      end
    end
  end
end
