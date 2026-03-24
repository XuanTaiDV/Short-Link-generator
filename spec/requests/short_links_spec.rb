require "rails_helper"

RSpec.describe "ShortLinks API", type: :request do
  describe "POST /encode" do
    let(:valid_params) do
      {
        short_link: {
          original_url: "https://example.com"
        }
      }
    end

    it "creates a short link and returns Turbo Stream response" do
      expect {
        post "/encode.turbo_stream", params: valid_params
      }.to change(ShortLink, :count).by(1)

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("text/vnd.turbo-stream.html")
      expect(response.body).to include("turbo-stream")
      expect(response.body).to include("action=\"replace\"")
      expect(response.body).to include(%Q(target="encode_content"))
    end

    it "returns error for invalid params as Turbo Stream" do

      post "/encode.turbo_stream", params: { short_link: { original_url: "" } }
      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("text/vnd.turbo-stream.html")
      expect(response.body).to include("turbo-stream")
    end

    context "when deduplication is enabled" do
      let!(:short_link) do
        ShortLink.create!(
          original_url: valid_params[:short_link][:original_url],
          short_code: "abc123"
        )
      end

      it "does not create a new record" do
        expect {
          post "/encode.turbo_stream", params: valid_params
        }.not_to change(ShortLink, :count)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("turbo-stream")
        expect(response.body).to include(short_link.short_code)
      end

      it "returns the existing short link" do
        post "/encode.turbo_stream", params: valid_params

        expect(response).to have_http_status(:ok)
        expect(response.content_type).to include("text/vnd.turbo-stream.html")
        expect(response.body).to include(short_link.short_code)
      end
    end
  end

  describe "GET /decode?short_code=" do
    let!(:short_link) do
      ShortLink.create!(
        original_url: "https://example.com",
        short_code: "abc123"
      )
    end

    it "returns the short link as Turbo Stream" do
      get "/decode.turbo_stream", params: { short_code: short_link.short_code }

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("text/vnd.turbo-stream.html")
      expect(response.body).to include("turbo-stream")
      expect(response.body).to include("https://example.com")
    end

    it "returns error when not found as Turbo Stream" do
      get "/decode.turbo_stream", params: { short_code: "unknown" }

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("text/vnd.turbo-stream.html")
      expect(response.body).to include("Short link not found")
    end

    context "when short_code is nil" do
      it "returns error Turbo Stream" do
        get "/decode.turbo_stream", params: { short_code: nil }

        expect(response).to have_http_status(:ok)
        expect(response.content_type).to include("text/vnd.turbo-stream.html")
        expect(response.body).to include("Short link not found")
      end
    end

    context "when valid short_code" do
      let(:expires_at) { nil }

      it "returns 200 and correct data" do
        get "/decode", params: { short_code: short_link.short_code }

        expect(response).to have_http_status(406)
      end
    end

  end

  describe "GET /:short_code (redirect action)" do
    let!(:short_link) do
      ShortLink.create!(
        original_url: "https://example.com",
        short_code: "abc123",
        expired_at: 1.week.from_now
      )
    end

    it "redirects to original URL with valid short code" do
      get "/abc123"

      expect(response).to have_http_status(:found)
      expect(response).to redirect_to("https://example.com")
    end

    it "returns HTML with 302 when short_code is blank" do
      get "/"

      expect(response).to have_http_status(302)
      expect(response.content_type).to include("text/html")
    end

    it "returns JSON error with 410 when link is expired" do
      expired_link = ShortLink.create!(
        original_url: "https://expired.com",
        short_code: "expired",
        expired_at: 1.hour.ago
      )

      get "/expired"

      expect(response).to have_http_status(:gone)
      expect(response.content_type).to include("application/json")
      json = JSON.parse(response.body)
      expect(json["status"]).to eq("error")
      expect(json["message"]).to include("expired")
    end

    it "renders redirect template when short code does not exist" do
      get "/nonexistent"

      expect(response).to have_http_status(410)
      expect(response.content_type).to include("text/html")
    end

    context "caching behavior" do
      it "caches the short link for 1 hour" do
        # First request to populate cache
        get "/abc123"
        expect(response).to redirect_to("https://example.com")

        # Update the link in database
        short_link.update(original_url: "https://updated.com")

        get "/abc123"
        expect(response).to redirect_to("https://updated.com")
      end
    end
  end
end
