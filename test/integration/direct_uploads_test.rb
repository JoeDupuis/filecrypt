require "test_helper"

class DirectUploadsTest < ActionDispatch::IntegrationTest
  test "active storage direct uploads are closed" do
    assert_no_difference -> { ActiveStorage::Blob.count } do
      post "/rails/active_storage/direct_uploads", as: :json, params: {
        blob: { filename: "a.txt", byte_size: 2, checksum: OpenSSL::Digest::MD5.base64digest("hi"), content_type: "text/plain" }
      }
    end
    assert_response :not_found
  end

  test "uploading through the form still works" do
    login users(:one)
    file = Rack::Test::UploadedFile.new(StringIO.new("hi"), "text/plain", original_filename: "a.txt")

    assert_difference -> { users(:one).uploads.count } do
      post uploads_url, params: { upload: { file: file } }
    end
    assert_redirected_to upload_url(Upload.last)
  end
end
