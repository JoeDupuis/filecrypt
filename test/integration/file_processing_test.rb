require "test_helper"

# Runs against a real Hot Cell container or process. CI starts one from hotcell/, and
# locally `HOTCELL_ROOT=tmp/hotcell-sockets bin/rails test` uses the one bin/dev started.
class FileProcessingTest < ActionDispatch::IntegrationTest
  setup { login :one }

  test "uploading works while the cell is down" do
    root, HotCell.root = HotCell.root, Dir.mktmpdir

    assert_equal 14405, upload_file("photo.png", "image/png").file.download.bytesize
  ensure
    HotCell.root = root
  end

  test "an image gets a thumbnail" do
    needs_cell
    upload = upload_file("photo.png", "image/png")

    assert_equal [ 200, 150 ], dimensions_of(thumbnail_of(upload))
  end

  test "a video gets a thumbnail" do
    needs_cell
    upload = upload_file("clip.mp4", "video/mp4")

    assert_equal [ 200, 150 ], dimensions_of(thumbnail_of(upload))
  end

  test "a file that only claims to be an image is refused by the cell" do
    needs_cell
    file = Rack::Test::UploadedFile.new(StringIO.new("\x89PNG\r\n\x1A\n not an image".b), "image/png", original_filename: "fake.png")
    post uploads_url, params: { upload: { file: file } }
    upload = Upload.last

    assert_raises(HotCell::PermanentFailure) { upload.file.representation(resize_to_limit: [ 200, 200 ]).processed }
  end

  private
    def needs_cell
      skip "HOTCELL_ROOT isn't set, so there is no cell to call" unless HotCell.root
    end

    def upload_file(name, type)
      post uploads_url, params: { upload: { file: fixture_file_upload(name, type) } }
      assert_response :redirect
      Upload.last
    end

    def thumbnail_of(upload)
      get uploads_url
      assert_response :success

      src = css_select("#upload_#{upload.id} img").first["src"]
      get src
      follow_redirect! while response.redirect?
      assert_response :success
      response.body
    end

    def dimensions_of(image)
      case image
      when /\A\x89PNG/n then image[16, 8].unpack("N2")
      when /\A\xFF\xD8/n then jpeg_dimensions(image)
      else flunk "not a PNG or JPEG: #{image[0, 16].inspect}"
      end
    end

    # The size is in the start-of-frame segment (markers C0 to C2).
    def jpeg_dimensions(image)
      image[/\xFF[\xC0-\xC2].{3}(.{4})/mn, 1].unpack("n2").reverse
    end
end
